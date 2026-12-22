"""Reading order for a page of words: lines, columns and scripts (r22).

Both the PDF text layer and OCR give us words with a position. This module turns them into lines in the order a person
reads them: top to bottom, and for a two-column page the whole left column before the right one. Lines that run across
both columns (a heading, an instruction) split the page into bands, and each band is read left then right.
All coordinates are PDF points with the origin at the top-left, so OCR output must be scaled to points first.
"""

from __future__ import annotations

from typing import TypedDict


class Word(TypedDict, total=False):
    text: str
    x0: float
    x1: float
    top: float
    bottom: float
    conf: float  # 0-100, OCR only


MIN_GUTTER = 10.0


def script_of(ch: str) -> str:
    """"latin", "ta" (Tamil), "hi" (Devanagari) or "" for digits, punctuation and anything else."""
    o = ord(ch)
    if 0x0B80 <= o <= 0x0BFF:
        return "ta"
    if 0x0900 <= o <= 0x097F:
        return "hi"
    if ch.isalpha() and o < 0x250:
        return "latin"
    return ""


def dominant_script(text: str) -> str:
    counts: dict[str, int] = {}
    for ch in text:
        s = script_of(ch)
        if s:
            counts[s] = counts.get(s, 0) + 1
    return max(counts, key=lambda k: counts[k]) if counts else ""


def split_script(text: str) -> tuple[str, str, str]:
    """(latin text, other-script text, the other script's code). Tokens of digits and symbols follow the line's script."""
    dom = dominant_script(text)
    latin: list[str] = []
    other: list[str] = []
    other_code = ""
    for tok in text.split():
        s = dominant_script(tok) or dom
        if s in ("ta", "hi"):
            other.append(tok)
            other_code = s
        else:
            latin.append(tok)
    return " ".join(latin), " ".join(other), other_code


def find_gutter(words: list[Word], page_width: float) -> float | None:
    """x of the gap between two text columns, or None for a single column.

    Counts, for each x in the middle of the page, how many text rows have a word there. A gutter is a stretch at least
    MIN_GUTTER wide that almost no row crosses (a few full-width headings may). Both sides must hold real text.
    """
    if len(words) < 24:
        return None
    rows = _cluster(words, 3.0)
    if len(rows) < 4:
        return None
    lo, hi = int(page_width * 0.3), int(page_width * 0.7)
    hits = [0] * (int(page_width) + 2)
    for row in rows:
        covered: set[int] = set()
        for w in row:
            covered.update(range(max(0, int(w["x0"])), min(len(hits), int(w["x1"]) + 1)))
        for x in covered:
            hits[x] += 1
    limit = max(1, int(0.12 * len(rows)))
    best: tuple[int, int] | None = None
    x = lo
    while x <= hi:
        if hits[x] > limit:
            x += 1
            continue
        start = x
        while x <= hi and hits[x] <= limit:
            x += 1
        if best is None or x - start > best[1] - best[0]:
            best = (start, x)
    if best is None or best[1] - best[0] < MIN_GUTTER:
        return None
    mid = (best[0] + best[1]) / 2
    body = [w for w in words if w["x1"] - w["x0"] < 0.4 * page_width]
    left = sum(1 for w in body if (w["x0"] + w["x1"]) / 2 < mid)
    if min(left, len(body) - left) < 0.2 * len(body):
        return None
    return mid


def _cluster(words: list[Word], tol: float) -> list[list[Word]]:
    rows: list[list[Word]] = []
    for w in sorted(words, key=lambda w: ((w["top"] + w["bottom"]) / 2, w["x0"])):
        mid = (w["top"] + w["bottom"]) / 2
        for row in rows:
            rmid = sum((r["top"] + r["bottom"]) / 2 for r in row) / len(row)
            if abs(mid - rmid) <= tol:
                row.append(w)
                break
        else:
            rows.append([w])
    rows.sort(key=lambda r: min(w["top"] for w in r))
    return rows


def _line(row: list[Word], page: int, height: float, col: int) -> dict:
    row = sorted(row, key=lambda w: w["x0"])
    out = {
        "text": " ".join(w["text"] for w in row).strip(),
        "top": min(w["top"] for w in row),
        "bottom": max(w["bottom"] for w in row),
        "x0": row[0]["x0"],
        "x1": max(w["x1"] for w in row),
        "page": page,
        "h": height,
        "col": col,
    }
    confs = [w["conf"] for w in row if "conf" in w]
    if confs:
        out["conf"] = sum(confs) / len(confs)
    return out


def words_to_lines(words: list[Word], page_width: float, page_height: float, page: int, y_tol: float = 3.0) -> list[dict]:
    """Lines in reading order for one page. Empty words are dropped."""
    words = [w for w in words if w["text"].strip()]
    if not words:
        return []
    gutter = find_gutter(words, page_width)
    if gutter is None:
        return [ln for ln in (_line(r, page, page_height, 0) for r in _cluster(words, y_tol)) if ln["text"]]
    spanning: list[Word] = []
    for row in _cluster(words, y_tol):
        row.sort(key=lambda w: w["x0"])
        crosses = any(w["x0"] < gutter - 2 and w["x1"] > gutter + 2 for w in row)
        both = any((w["x0"] + w["x1"]) / 2 < gutter for w in row) and any((w["x0"] + w["x1"]) / 2 >= gutter for w in row)
        gap_at_gutter = any(a["x1"] < gutter < b["x0"] and b["x0"] - a["x1"] >= 0.7 * MIN_GUTTER for a, b in zip(row, row[1:]))
        if crosses or (both and not gap_at_gutter):
            spanning.extend(row)
    span_rows = _cluster(spanning, y_tol)
    span_lines = [_line(r, page, page_height, 0) for r in span_rows]
    span_ids = {id(w) for w in spanning}
    rest = [w for w in words if id(w) not in span_ids]
    left = [w for w in rest if (w["x0"] + w["x1"]) / 2 < gutter]
    right = [w for w in rest if (w["x0"] + w["x1"]) / 2 >= gutter]
    cuts = [ln["top"] for ln in span_lines] + [float("inf")]
    out: list[dict] = []
    band_start = -1.0
    for cut, span in zip(cuts, span_lines + [None]):
        for col, side in ((1, left), (2, right)):
            band = [w for w in side if band_start <= w["top"] < cut]
            out.extend(_line(r, page, page_height, col) for r in _cluster(band, y_tol))
        if span is not None:
            out.append(span)
            band_start = span["bottom"] - 0.5
    return [ln for ln in out if ln["text"]]
