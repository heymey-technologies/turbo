"""Auto-check: sorts draft questions into a one-click batch and a manual queue (r24).

A draft passes only when every check below holds. Passing sets `reviewState = 'auto_checked'` on its PaperDraftMeta
row; it does NOT approve or publish it. A person still approves the batch in Desk (CLAUDE.md section 6: only verified
items reach learners). A draft that fails any check stays `manual`, with the failed checks listed as reasons so the
reviewer knows what to look at first.

Checks:
  answer_from_official_key  the answer came from an official key file (never guessed), and is one of the options
  option_count              4 or 5 options, none empty
  no_ocr_damage             no garbled text, replacement characters or odd-symbol soup in the stem or options
  figure_present            when the stem mentions a figure, diagram or graph, a cropped picture is attached
  not_duplicate             not a copy of a question stored earlier
  confidence                parse confidence at or above AUTO_CHECK_MIN
  clean_flags               none of the parser's warning flags (few options, number gap, figure guess, ...)
  paper_key_clear           the paper's key match was not ambiguous
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field

AUTO_CHECK_MIN = 0.85
BLOCKING_FLAGS = frozenset(
    {"few_options", "short_stem", "empty_option", "garbled", "number_gap", "figure_guess", "low_confidence", "descriptive", "ocr_low"}
)
BLOCKING_FILE_FLAGS = frozenset({"ambiguous_key", "no_key", "low_confidence"})

FIGURE_WORDS = re.compile(
    r"\b(figure|fig\.|diagram|graph|chart|picture|image|venn|shown\s+(?:below|above|in\s+the)|given\s+(?:figure|diagram|graph))\b"
    r"|படம்|வரைபடம்",
    re.I,
)
# Letters of any script (plus Devanagari and Tamil vowel signs, which \w misses), digits, spaces and ordinary punctuation. Anything else in bulk is OCR noise.
_ODD = re.compile(r"[^\w\sऀ-ॿ஀-௿.,;:!?'\"()\[\]{}%/+\-=*<>&@#₹$°^|~`‘’“”–—…×÷√π≤≥≠∠△°]", re.UNICODE)


# Accented letters and the guillemet. Maths signs (\u00d7 \u00f7 \u00b0 \u00b2 \u00b1) share this block and must not count.
_LEGACY = re.compile("[\u00bb\u00c0-\u00d6\u00d8-\u00f6\u00f8-\u00ff]")


def looks_garbled(text: str) -> bool:
    """True when OCR has clearly failed: replacement characters, or more than 12% odd symbols in a non-trivial text."""
    if "�" in text or any("\ue000" <= c <= "\uf8ff" for c in text):
        return True
    t = text.strip()
    if len(t) < 12:
        return False
    if len(_ODD.findall(t)) / len(t) > 0.12:
        return True
    # Pre-Unicode Indian fonts extract as accented Latin letters (for example "Y»Ýlùç"). They count as word
    # characters above, so they are counted on their own.
    return looks_legacy_font(t)


def looks_legacy_font(text: str) -> bool:
    """True when the PDF uses a pre-Unicode Indian font: no reviewer can repair that text, so it is not queued."""
    t = text.strip()
    if any("" <= c <= "" for c in t):
        return True
    return len(t) >= 12 and len(_LEGACY.findall(t)) / len(t) > 0.08


def mentions_figure(stem: str) -> bool:
    return bool(FIGURE_WORDS.search(stem))


@dataclass
class Verdict:
    passed: bool
    reasons: list[str] = field(default_factory=list)

    @property
    def state(self) -> str:
        return "auto_checked" if self.passed else "manual"


def check(
    *,
    stem: str,
    options: list[dict],
    correct: str | None,
    answer_key_source: str | None,
    image_urls: list[str] | None,
    confidence: float,
    flags: list[str] | None,
    duplicate: bool,
    file_flags: list[str] | None = None,
    kind: str = "single_choice",
) -> Verdict:
    """Every check that fails becomes a reason. No reasons means auto-checked."""
    reasons: list[str] = []
    if kind == "descriptive":
        return Verdict(False, ["descriptive_needs_person"])
    ids = {str(o.get("id")) for o in options}
    if not correct or not answer_key_source or correct not in ids:
        reasons.append("answer_from_official_key")
    if not 4 <= len(options) <= 5 or any(not str(o.get("text") or "").strip() for o in options):
        reasons.append("option_count")
    if looks_garbled(stem) or any(looks_garbled(str(o.get("text") or "")) for o in options):
        reasons.append("no_ocr_damage")
    if mentions_figure(stem) and not (image_urls or []):
        reasons.append("figure_present")
    if duplicate:
        reasons.append("not_duplicate")
    if confidence < AUTO_CHECK_MIN:
        reasons.append("confidence")
    if BLOCKING_FLAGS & set(flags or []):
        reasons.append("clean_flags")
    if BLOCKING_FILE_FLAGS & set(file_flags or []):
        reasons.append("paper_key_clear")
    return Verdict(not reasons, reasons)
