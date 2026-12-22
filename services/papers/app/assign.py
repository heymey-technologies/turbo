"""Exam suggestions for papers the crawler could not place (r23): TNPSC rows that fell to tnpsc-other and TN TRB rows
that fell to trb-tn-other. The post name in the notification ("Combined Technical Services Examination", "Post Graduate
Assistant") decides. A suggestion is only a suggestion: Ops confirms it in Desk (Papers, Assign), alone or in bulk.
"""

from __future__ import annotations

import re

# (pattern on the title and listing row, exam code, confidence). First match wins, so specific names come first.
RULES: tuple[tuple[str, str, float], ...] = (
    (r"group[\s-]*(iv|4)\b|ccse[\s-]*(iv|4)\b|\bvao\b|village administrative", "tnpsc-group-4", 0.9),
    (r"group[\s-]*(ii|2)\s*-?\s*a\b|group[\s-]*2a\b", "tnpsc-group-2a", 0.9),
    (r"group[\s-]*(ii|2)\b|ccse[\s-]*(ii|2)\b|combined civil services[\s-]*(examination)?[\s-]*(ii|2)\b", "tnpsc-group-2", 0.9),
    (r"group[\s-]*(iii|3)\b|ccse[\s-]*(iii|3)\b", "tnpsc-group-3", 0.85),
    (r"group[\s-]*(v|5)\s*-?\s*a\b", "tnpsc-group-5a", 0.85),
    (r"group[\s-]*(vi|6)\b", "tnpsc-group-6", 0.85),
    (r"group[\s-]*(vii|7)\b", "tnpsc-group-7", 0.8),
    (r"group[\s-]*(viii|8)\b", "tnpsc-group-8", 0.8),
    (r"group[\s-]*(i|1)\b|ccse[\s-]*(i|1)\b|combined civil services[\s-]*(examination)?[\s-]*(i|1)\b", "tnpsc-group-1", 0.9),
    (r"combined technical services|ctse|ctsc", "tnpsc-ctse", 0.8),
    (r"combined engineering services|ces\b", "tnpsc-ces", 0.75),
    (r"assistant public prosecutor|\bapp\b", "tnpsc-app", 0.75),
    (r"civil judge|judicial", "tnpsc-civil-judge", 0.75),
    (r"tn\s*tet|teachers?\s+eligibility|\btet\b", "tn-tet", 0.9),
    (r"post\s*graduate|\bpg\s*assistant|p\.g\.", "tn-trb-pg", 0.85),
    (r"polytechnic|lecturer", "tn-trb-poly", 0.8),
    (r"graduate\s+assistant|b\.?t\.?\s*assistant|\bbt\b", "tn-trb-bt", 0.85),
    (r"assistant\s+professor", "trb-ap", 0.8),
    (r"block resource|\bbrte\b", "trb-brte", 0.8),
    (r"secondary grade|\bsgt\b", "trb-sgt", 0.8),
)

UNPLACED = ("tnpsc-other", "trb-tn-other")


def suggest(text: str) -> tuple[str, float] | None:
    """The exam a title or row most likely belongs to, with a confidence, or None."""
    t = re.sub(r"\bgr\b\.?", "group", (text or "").lower())
    for rx, code, conf in RULES:
        if re.search(rx, t):
            return code, conf
    return None


def suggestions(rows: list[dict]) -> list[dict]:
    """For Desk: each unplaced row (url, title, linkText, examCode) with a suggested exam, or none."""
    out = []
    for r in rows:
        hit = suggest(f"{r.get('title', '')} {r.get('linkText', '')}")
        out.append({**r, "suggested": hit[0] if hit else None, "confidence": hit[1] if hit else None})
    return out
