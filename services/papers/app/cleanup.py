"""Cleanup of parsed questions: cheap deterministic pre-filter, then a tiny batched model call for borderline items only.

  1. clean_stem/clean_option (textclean) always run.
  2. prefilter(): garbage is rejected, clearly good items are kept, and only borderline items reach the model.
  3. process(): one strict-JSON call per batch of items; verdicts are cached by content hash, so nothing is judged twice.
  4. content_key(): normalised-text hash (lower case, no punctuation, spaces or numbering; options sorted) for dedupe.

The model may only keep/reject and tidy formatting. Its text is accepted only when it stays close to the cleaned
original, so it cannot rewrite a question.
"""

from __future__ import annotations

import hashlib
import json
import re
import unicodedata
from dataclasses import dataclass
from typing import Protocol

from .autocheck import looks_garbled, looks_legacy_font
from .llm import LlmUnavailable, OpenRouterClient
from .textclean import clean_option, clean_stem

BATCH = 8
STEM_CAP, OPT_CAP = 400, 80
MIN_STEM = 12
DRIFT_MIN = 0.8
_LEAD_NUM = re.compile(r"^\s*(?:q(?:uestion)?\.?\s*)?\(?\d{1,3}[.)]\s+", re.I)
_BLANK_LINE = re.compile(r"_{3,}")
_ODDITY = re.compile(
    r"[^\w\sऀ-ॿ஀-௿.,;:!?'\"()\[\]{}%/+\-=<>&@#$₹°^|~‘’“”–—…×÷√π≤≥≠]"
)

SYSTEM = (
    "You clean exam questions extracted from PDFs. Return JSON "
    '{"r":[{"i":n,"k":1,"s":"stem","o":["opt",...]}]}, one entry per item. k=0 if it is not a complete, usable '
    "exam question (fragment, header, instructions, garbage). Otherwise k=1 with stem and options tidied: remove "
    "stray # * ** _ and backslashes, page headers and footers, numbering residue; fix broken line breaks. Do not "
    "reword or translate; keep maths, Tamil and Hindi exactly. Same option count and order. JSON only."
)


def content_key(stem: str, options: list[str] | dict[str, str]) -> str:
    """Same question, same key: ignores case, punctuation, spacing, question numbers and option order."""
    texts = list(options.values()) if isinstance(options, dict) else list(options)

    def norm(t: str) -> str:
        return "".join(c for c in _LEAD_NUM.sub("", t.lower()) if unicodedata.category(c)[0] in "LNM")

    body = norm(stem) + "|" + "|".join(sorted(norm(o) for o in texts))
    return hashlib.sha256(body.encode("utf8")).hexdigest()


@dataclass
class Item:
    stem: str
    options: list[dict]  # [{"id": "A", "text": "..."}]
    kind: str = "single_choice"


@dataclass
class Outcome:
    decision: str  # keep | reject
    stem: str
    options: list[dict]
    reason: str = ""


@dataclass
class Pre:
    decision: str  # keep | reject | borderline
    reason: str
    stem: str
    options: list[dict]


def prefilter(item: Item) -> Pre:
    stem = clean_stem(item.stem)
    opts = [{**o, "text": clean_option(str(o.get("text") or ""), str(o.get("id") or ""))} for o in item.options]
    texts = [o["text"] for o in opts]
    whole = stem + " " + " ".join(texts)

    def done(decision: str, reason: str) -> Pre:
        return Pre(decision, reason, stem, opts)

    if item.kind == "descriptive":
        return done("keep", "descriptive")
    if len(stem) < 3:
        return done("reject", "empty_stem")
    if looks_garbled(whole) or looks_legacy_font(whole):
        return done("reject", "garbled")
    if len(opts) >= 2 and len({t.lower() for t in texts}) == 1:
        return done("reject", "identical_options")
    if len(opts) < 2 or any(not t for t in texts):
        return done("borderline", "options")
    ends_ok = bool(re.search(r"[?:.)।]\s*$", stem) or _BLANK_LINE.search(stem))
    borderline = (
        len(stem) < MIN_STEM
        or not 4 <= len(opts) <= 5
        or len({t.lower() for t in texts}) < len(texts)
        or not ends_ok
        or len(_ODDITY.findall(whole)) / max(len(whole), 1) > 0.04
    )
    return done("borderline", "borderline") if borderline else done("keep", "clean")


def _words(t: str) -> set[str]:
    return set(re.findall(r"\w+", t.lower()))


def _close(a: str, b: str) -> bool:
    wa, wb = _words(a), _words(b)
    if not wa or not wb:
        return False
    return len(wa & wb) / len(wa | wb) >= DRIFT_MIN


class Cache(Protocol):
    def get_verdicts(self, keys: list[str]) -> dict[str, dict]: ...
    def put_verdicts(self, rows: dict[str, dict], model: str) -> None: ...


class MemoryCache:
    def __init__(self) -> None:
        self.rows: dict[str, dict] = {}

    def get_verdicts(self, keys: list[str]) -> dict[str, dict]:
        return {k: self.rows[k] for k in keys if k in self.rows}

    def put_verdicts(self, rows: dict[str, dict], model: str) -> None:
        self.rows.update(rows)


@dataclass
class Stats:
    seen: int = 0
    rejected_cheap: int = 0
    kept_cheap: int = 0
    sent: int = 0
    cache_hits: int = 0
    model_rejects: int = 0
    calls: int = 0
    unavailable: str = ""


def _apply(pre: Pre, verdict: dict) -> Outcome:
    if not verdict.get("keep", True):
        return Outcome("reject", pre.stem, pre.options, "ai_rejected")
    stem = verdict.get("stem") or pre.stem
    if not _close(stem, pre.stem):
        stem = pre.stem
    new = verdict.get("opts") or {}
    opts = []
    for o in pre.options:
        cand = new.get(o["text"])
        opts.append({**o, "text": cand if isinstance(cand, str) and _close(cand, o["text"]) else o["text"]})
    return Outcome("keep", stem, opts, "ai_tidied")


def _parse(text: str, n: int) -> dict[int, dict]:
    """Strict: anything that is not the expected shape is ignored, and those items stay unjudged."""
    try:
        rows = json.loads(text)["r"]
    except (ValueError, KeyError, TypeError):
        return {}
    out: dict[int, dict] = {}
    if not isinstance(rows, list):
        return out
    for r in rows:
        if not isinstance(r, dict) or not isinstance(r.get("i"), int) or not 0 <= r["i"] < n or r.get("k") not in (0, 1):
            continue
        s = r.get("s")
        out[r["i"]] = {"keep": r["k"] == 1, "stem": s if isinstance(s, str) else None, "o": r.get("o")}
    return out


def process(items: list[Item], client: OpenRouterClient | None = None, cache: Cache | None = None) -> tuple[list[Outcome], Stats]:
    """One Outcome per item, in order. With no usable model, borderline items are kept for a person to review."""
    st = Stats(seen=len(items))
    pres = [prefilter(i) for i in items]
    out: list[Outcome | None] = [None] * len(items)
    pending: dict[str, list[int]] = {}
    for n, p in enumerate(pres):
        if p.decision == "reject":
            out[n] = Outcome("reject", p.stem, p.options, p.reason)
            st.rejected_cheap += 1
        elif p.decision == "keep":
            out[n] = Outcome("keep", p.stem, p.options, p.reason)
            st.kept_cheap += 1
        else:
            pending.setdefault(content_key(p.stem, [o["text"] for o in p.options]), []).append(n)
    cache = cache if cache is not None else MemoryCache()
    cached = cache.get_verdicts(list(pending))
    for key in [k for k in pending if k in cached]:
        for n in pending[key]:
            out[n] = _apply(pres[n], cached[key])
        st.cache_hits += len(pending[key])
        del pending[key]
    keys = list(pending)
    for b in range(0, len(keys), BATCH):
        chunk = keys[b : b + BATCH]
        first = [pres[pending[k][0]] for k in chunk]
        verdicts: dict[int, dict] = {}
        if client is not None and client.configured and not st.unavailable:
            payload = [{"i": j, "s": p.stem[:STEM_CAP], "o": [o["text"][:OPT_CAP] for o in p.options]} for j, p in enumerate(first)]
            try:
                res = client.complete(SYSTEM, json.dumps({"items": payload}, ensure_ascii=False, separators=(",", ":")))
                st.calls += 1
                st.sent += len(chunk)
                for j, v in _parse(res.text, len(chunk)).items():
                    o_new = v["o"]
                    opts_map = (
                        dict(zip((o["text"] for o in first[j].options), o_new, strict=True))
                        if isinstance(o_new, list) and len(o_new) == len(first[j].options)
                        else {}
                    )
                    verdicts[j] = {"keep": v["keep"], "stem": v["stem"], "opts": opts_map}
                if verdicts:
                    cache.put_verdicts({chunk[j]: v for j, v in verdicts.items()}, res.model)
            except LlmUnavailable as e:
                st.unavailable = e.reason
        for j, k in enumerate(chunk):
            for n in pending[k]:
                if j in verdicts:
                    out[n] = _apply(pres[n], verdicts[j])
                    st.model_rejects += 1 if out[n].decision == "reject" else 0  # type: ignore[union-attr]
                else:
                    out[n] = Outcome("keep", pres[n].stem, pres[n].options, "borderline_unjudged")
    return [o for o in out if o is not None], st
