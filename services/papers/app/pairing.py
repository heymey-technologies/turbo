"""Choosing the official answer key for a question paper (see KEY_PARSING.md).

Pure functions over file records (dicts with title, sourceUrl, paperKey, year, kind, language) so they can be tested
without a database. The rule: a key is paired only when it clearly fits and no other key could fit as well.
"""

from __future__ import annotations

import re
from collections.abc import Callable
from urllib.parse import unquote

KEY_NOISE = re.compile(r"\b(key|keys|answer|answers|final|tentative|provisional|fak|qp|question|questions|paper|papers|pdf|withkey|withoutkey|ans|official|revised|corrected|of|the|for|and|in|to)\b")
LANG_WORDS = {"english", "tamil", "hindi", "eng", "tam", "hin", "bilingual", "telugu", "kannada", "malayalam", "marathi", "bengali"}
_ROMAN = {"i": "1", "ii": "2", "iii": "3", "iv": "4", "v": "5"}
_SERIES = re.compile(r"(?:series|set|code|version|booklet)[\s\-_:]*([a-d])(?![a-z])")
_PAPER = re.compile(r"paper[\s\-_:]*(iii|ii|iv|i|v|[1-5])(?![a-z0-9])")
_SHIFT = re.compile(r"shift[\s\-_:]*(iii|ii|i|[1-4])(?![a-z0-9])")
_DATE = re.compile(r"(\d{1,2})[\-./_ ](\d{1,2})[\-./_ ](20\d{2})")
_FN = re.compile(r"\b(forenoon|morning|fn)\b")
_AN = re.compile(r"\b(afternoon|evening|an)\b")


def _text(f: dict) -> str:
    url = unquote(str(f.get("sourceUrl") or "")).rsplit("/", 1)[-1].rsplit(".", 1)[0]
    return f"{f.get('title') or ''} {url}".lower()


def signature(f: dict) -> dict:
    """What the file says about itself: series, paper number, shift, date and the subject words that remain."""
    t = _text(f)
    series = _SERIES.search(t)
    paper = _PAPER.search(t)
    shift = _SHIFT.search(t)
    date = _DATE.search(t)
    session = "fn" if _FN.search(t) else "an" if _AN.search(t) else None
    words = re.sub(r"[^a-z0-9]+", " ", KEY_NOISE.sub(" ", re.sub(r"[^a-z0-9]+", " ", t)))
    toks = {w for w in words.split() if len(w) > 1 and w not in LANG_WORDS}
    return {
        "series": series.group(1) if series else None,
        "paper": _ROMAN.get(paper.group(1), paper.group(1)) if paper else None,
        "shift": _ROMAN.get(shift.group(1), shift.group(1)) if shift else session,
        "date": f"{date.group(3)}-{int(date.group(2)):02d}-{int(date.group(1)):02d}" if date else None,
        "tokens": toks,
    }


def _jaccard(a: set[str], b: set[str]) -> float:
    return len(a & b) / len(a | b) if a and b else 0.0


def conflicts(p: dict, k: dict) -> list[str]:
    """Attributes both files state and that differ: such a key cannot belong to this paper."""
    return [a for a in ("series", "paper", "shift", "date") if p[a] and k[a] and p[a] != k[a]]


def agreements(p: dict, k: dict) -> int:
    return sum(1 for a in ("series", "paper", "shift", "date") if p[a] and p[a] == k[a])


def score(p: dict, k: dict) -> float:
    return round(min(1.0, _jaccard(p["tokens"], k["tokens"]) + 0.2 * agreements(p, k)), 3)


def paper_groups(papers: list[dict]) -> int:
    """How many different papers there are, counting a Tamil and an English copy of the same paper once."""
    seen = set()
    for f in papers:
        s = signature(f)
        seen.add((frozenset(s["tokens"]), s["series"], s["paper"], s["shift"], s["date"]))
    return len(seen)


def _consistent(a: list[dict[int, str]], b: list[dict[int, str]]) -> bool:
    if len(a) != len(b):
        return False
    return all(all(sb.get(n, x) == x for n, x in sa.items()) for sa, sb in zip(a, b))


def choose_key(
    paper: dict,
    keys: list[dict],
    papers: list[dict],
    entries_of: Callable[[dict], list[dict[int, str]]],
) -> tuple[dict | None, str]:
    """(key file, why) or (None, "no_key" | "ambiguous_key").

    `keys` are the key files of the same exam whose year is the paper's year or unknown; `papers` the question papers of
    the same exam and year. Why is a comma list: only_pair | name_match | equivalent_keys, plus year_unconfirmed when the
    key had no year of its own.
    """
    ps = signature(paper)
    cands = []
    for k in keys:
        if not entries_of(k):
            continue
        ks = signature(k)
        if conflicts(ps, ks):
            continue
        unknown_year = bool(paper.get("year")) and not k.get("year")
        sc = score(ps, ks)
        if unknown_year and sc < 0.5:
            continue  # a key with no year needs a strong name match to be considered at all
        cands.append((sc, k["kind"] == "final_key", k, unknown_year))
    if not cands:
        return None, "no_key"
    cands.sort(key=lambda t: (-t[0], not t[1]))
    extra = ",year_unconfirmed" if cands[0][3] else ""
    best = cands[0]
    fits = best[0] >= 0.4 or agreements(ps, signature(best[2])) >= 1
    if len(cands) == 1:
        if paper_groups(papers) <= 1:
            return best[2], "only_pair" + extra
        return (best[2], "name_match" + extra) if fits else (None, "ambiguous_key")
    top = [c for c in cands if best[0] - c[0] < 0.15]
    finals = [c for c in top if c[1]]
    if len(top) == 1 or (len(finals) == 1 and finals[0] is best):
        return (best[2], "name_match" + extra) if fits else (None, "ambiguous_key")
    entries = [entries_of(c[2]) for c in top]
    if all(_consistent(entries[0], e) or _consistent(e, entries[0]) for e in entries[1:]):
        pick = max(top, key=lambda c: (sum(len(s) for s in entries_of(c[2])), c[1]))
        return pick[2], "equivalent_keys" + extra
    return None, "ambiguous_key"
