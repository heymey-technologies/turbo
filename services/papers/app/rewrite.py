"""Safe model clean-up of pending paper drafts: OCR garble, grammar and layout, never meaning.

Rules this module enforces in code, not by trusting the model:
  * only drafts with status `pending` and kind `single_choice` are touched; the correct option and every option id are
    never sent for change and never written (this module has no code path that writes `correctOptionId`);
  * the original text is stored in `PaperDraftCleanup` before the draft is changed, so `undo` restores it exactly;
  * legacy-font garbled Tamil is never sent to a model: the draft is flagged `legacy_font` for staff instead;
  * text that contains an e-mail address or phone number is skipped (nothing personal reaches a model);
  * model output is accepted per item only when `validate` passes: same option count and ids, same numbers, same
    negation / quantifier markers, same script, and text still close to the original. Otherwise the original stays;
  * one row per draft in `PaperDraftCleanup` makes a run idempotent; a run is chunked by a draft limit and a time budget,
    and it stops quietly when the model is unavailable or the token budget (AI_DAILY_TOKEN_BUDGET) is spent.
Models and the budget come from `llm.OpenRouterClient` (AI_MODEL_PRIMARY, AI_MODEL_FALLBACKS, AI_DAILY_TOKEN_BUDGET).
"""

from __future__ import annotations

import json
import re
import time
from dataclasses import dataclass, field
from difflib import SequenceMatcher
from typing import Any, Protocol

from .autocheck import looks_legacy_font
from .llm import LlmUnavailable, OpenRouterClient, redact

BATCH = 6
MAX_TOKENS = 1600
SIMILARITY_MIN = 0.72
MAX_GROWTH = 1.5
_NUM = re.compile(r"\d+(?:[.,]\d+)*")
_TAMIL = re.compile(r"[஀-௿]")
_DEVANAGARI = re.compile(r"[ऀ-ॿ]")
# Words and phrases that flip or restrict meaning. Counted, so adding or dropping one is a rejection.
_MARKERS = (
    "not", "no", "never", "none", "neither", "nor", "except", "only", "all", "both", "always", "cannot", "incorrect",
    "false", "true", "correct", "wrong", "least", "most", "except", "unless", "without",
    "அல்ல", "இல்லை", "தவிர", "அனைத்தும்", "எல்லாம்", "மட்டும்", "இரண்டும்",
    "नहीं", "केवल", "सभी", "दोनों", "छोड़कर",
)
_MARKER_RE = re.compile(r"(?<![\w])(" + "|".join(re.escape(m) for m in sorted(set(_MARKERS), key=len, reverse=True)) + r")(?![\w])", re.I)

SYSTEM = (
    "You repair text of exam questions that was extracted from a PDF by OCR. Return JSON "
    '{"r":[{"i":n,"s":"stem","o":["option",...]}]}, one entry per item, same order. Fix only: broken or merged words, '
    "stray symbols, wrong line breaks, spacing, capitalisation and obvious grammar slips. Never change a number, a unit, "
    "a name, a date, a negation (not, except, no), or a word such as all, only, both, none. Never reword, translate, "
    "answer, add or remove an option, or reorder options. If unsure, return the text unchanged. JSON only."
)


class Store(Protocol):
    def cleanup_candidates(self, limit: int, exam: str | None) -> list[dict]: ...
    def cleanup_record(self, row: dict) -> bool: ...
    def cleanup_flag_staff(self, draft_id: str, flag: str) -> None: ...


@dataclass
class Report:
    seen: int = 0
    applied: int = 0
    unchanged: int = 0
    rejected_output: int = 0
    flagged_legacy_font: int = 0
    skipped_personal: int = 0
    skipped_other: int = 0
    calls: int = 0
    stopped: str = ""  # "", not_configured, budget_exhausted, all_models_failed, time, limit
    reasons: dict[str, int] = field(default_factory=dict)


def _numbers(t: str) -> list[str]:
    return sorted(_NUM.findall(t))


def _markers(t: str) -> list[str]:
    return sorted(m.lower() for m in _MARKER_RE.findall(t))


def _script(t: str) -> tuple[bool, bool]:
    return bool(_TAMIL.search(t)), bool(_DEVANAGARI.search(t))


def _norm(t: str) -> str:
    return re.sub(r"\s+", " ", t).strip()


def check_field(old: str, new: str) -> str:
    """'' when `new` is an acceptable repair of `old`, else the reason it is not."""
    if not isinstance(new, str) or not _norm(new):
        return "empty"
    if _numbers(old) != _numbers(new):
        return "numbers_changed"
    if _markers(old) != _markers(new):
        return "marker_changed"
    if _script(old) != _script(new):
        return "script_changed"
    if len(new) > max(len(old) * MAX_GROWTH, len(old) + 20):
        return "too_long"
    if SequenceMatcher(None, _norm(old), _norm(new)).ratio() < SIMILARITY_MIN:
        return "meaning_drift"
    return ""


def validate(stem: str, options: list[dict], new_stem: Any, new_texts: Any) -> tuple[str, list[dict]]:
    """(reason, options). reason is '' when the whole item is acceptable; options carry the original ids."""
    if not isinstance(new_texts, list) or len(new_texts) != len(options):
        return "option_count", options
    why = check_field(stem, new_stem)
    if why:
        return f"stem_{why}", options
    out = []
    for o, t in zip(options, new_texts, strict=True):
        why = check_field(str(o.get("text") or ""), t)
        if why:
            return f"option_{why}", options
        out.append({**o, "text": _norm(t)})
    old = [str(o.get("text") or "").strip().lower() for o in options]
    new = [o["text"].strip().lower() for o in out]
    if len(set(new)) != len(set(old)):
        return "options_merged", options
    return "", out


def _parse(text: str, n: int) -> dict[int, dict]:
    try:
        rows = json.loads(text)["r"]
    except (ValueError, KeyError, TypeError):
        return {}
    out: dict[int, dict] = {}
    if isinstance(rows, list):
        for r in rows:
            if isinstance(r, dict) and isinstance(r.get("i"), int) and 0 <= r["i"] < n and r["i"] not in out:
                out[r["i"]] = r
    return out


def _all_text(d: dict) -> str:
    return " ".join([str(d["stem"]), *(str(o.get("text") or "") for o in d["options"])])


def run(
    store: Store,
    client: OpenRouterClient,
    limit: int = 60,
    seconds: float = 240,
    exam: str | None = None,
    dry_run: bool = False,
    clock: Any = time.monotonic,
) -> Report:
    """One bounded pass. Safe to repeat: handled drafts get a PaperDraftCleanup row and are never selected again."""
    rep = Report()
    deadline = clock() + seconds
    todo: list[dict] = []
    for d in store.cleanup_candidates(limit, exam):
        rep.seen += 1
        opts = list(d["options"] or [])
        text = _all_text({"stem": d["stem"], "options": opts})
        flags = list(d.get("flags") or [])
        if d.get("status") != "pending" or (d.get("kind") or "single_choice") != "single_choice":
            rep.skipped_other += 1
        elif "legacy_font" in flags or looks_legacy_font(text):
            rep.flagged_legacy_font += 1
            if not dry_run:
                store.cleanup_flag_staff(str(d["id"]), "legacy_font")
                store.cleanup_record(_row(d, "flagged_legacy_font", "", d["stem"], opts))
        elif redact(text) != text:
            rep.skipped_personal += 1
            if not dry_run:
                store.cleanup_record(_row(d, "skipped_personal", "", d["stem"], opts))
        elif len(opts) < 2 or not str(d["stem"]).strip():
            rep.skipped_other += 1
        else:
            todo.append({**d, "options": opts})
    for b in range(0, len(todo), BATCH):
        if clock() >= deadline:
            rep.stopped = "time"
            break
        chunk = todo[b : b + BATCH]
        payload = [{"i": j, "s": d["stem"], "o": [str(o.get("text") or "") for o in d["options"]]} for j, d in enumerate(chunk)]
        if dry_run:
            continue
        try:
            res = client.complete(SYSTEM, json.dumps({"items": payload}, ensure_ascii=False, separators=(",", ":")), max_tokens=MAX_TOKENS)
        except LlmUnavailable as e:
            rep.stopped = e.reason
            break
        rep.calls += 1
        got = _parse(res.text, len(chunk))
        for j, d in enumerate(chunk):
            r = got.get(j)
            if r is None:
                continue  # the model skipped it; no row, so a later run tries again
            why, new_opts = validate(d["stem"], d["options"], r.get("s"), r.get("o"))
            if why:
                rep.rejected_output += 1
                rep.reasons[why] = rep.reasons.get(why, 0) + 1
                store.cleanup_record(_row(d, "rejected_output", res.model, d["stem"], d["options"], why))
            elif _norm(r["s"]) == _norm(d["stem"]) and new_opts == d["options"]:
                rep.unchanged += 1
                store.cleanup_record(_row(d, "unchanged", res.model, d["stem"], d["options"]))
            else:
                rep.applied += 1
                store.cleanup_record(_row(d, "applied", res.model, _norm(r["s"]), new_opts))
    return rep


def _row(d: dict, status: str, model: str, stem: str, options: list[dict], note: str = "") -> dict:
    return {
        "draft_id": str(d["id"]), "status": status, "model": model, "note": note,
        "original_stem": d["stem"], "original_options": list(d["options"] or []),
        "new_stem": stem, "new_options": options,
    }
