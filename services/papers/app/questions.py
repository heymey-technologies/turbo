"""Question extraction from official papers (r21 bolt D, extended in r22).

Input is an official PDF the crawler already downloaded from an exam body's own site. Output is DRAFT questions: the
question number, the stem, options A to E, the answer from the matching official key when there is one, a confidence
score, and a cropped picture when the question has a figure. Nothing here is shown to learners: every draft waits in
Desk until a person approves it.

Text comes from the PDF text layer (pdfplumber words, ordered by app.layout so two-column pages read correctly) or, for
scanned pages, from app.ocr lines passed in by the caller. Pages are rendered with pypdfium2 one at a time. Both
libraries are permissively licensed.

What it handles: options written (A) (B), A. B., A) B) or (1) (2), on separate lines or all on one line; question
numbers written 1. 1) Q1. Question 1; papers whose numbering restarts for each section; Tamil or Hindi text beside the
English (kept as an alternative text, never mixed into the English); running headers and page numbers.
"""

from __future__ import annotations

import io
import re
from dataclasses import dataclass, field

import pdfplumber
import pypdfium2 as pdfium

from .keyparse import KeyParse, merge_sections, parse_key_detail, parse_key_readings
from .layout import dominant_script, split_script, words_to_lines

MAX_IMAGE_WIDTH = 1000
WEBP_QUALITY = 70
RENDER_SCALE = 2.0
FIGURE_GAP_POINTS = 60.0
LETTERS = "ABCDE"
REVIEW_BELOW = 0.7

_Q_START = re.compile(r"^\s*(?:Q\.?\s*|Question\s*)?(\d{1,3})\s*[.):](?:\s+|(?=[^\W\d_]))(\S.*)$", re.I)
_OPT_MARK_ALPHA = re.compile(r"(?:^|(?<=\s))(?:\(([A-Ea-e])\)|([A-Ea-e])[.)])(?=\s|$|[^\s])")
_OPT_MARK_DIGIT = re.compile(r"(?:^|(?<=\s))\(([1-5])\)")
_PAGE_NO = re.compile(r"^\s*(?:page\s*)?[-–]?\s*\d{1,3}\s*(?:of\s*\d{1,3})?\s*[-–]?\s*$", re.I)


@dataclass
class ParsedQuestion:
    number: int
    stem: str
    options: dict[str, str]
    page: int
    top: float
    bottom: float
    page_height: float
    section: int = 0
    seq: int = 0
    has_figure: bool = False
    figure_webp: bytes | None = field(default=None, repr=False)
    answer: str | None = None
    alt_stem: str = ""
    alt_options: dict[str, str] = field(default_factory=dict)
    alt_script: str = ""
    flags: list[str] = field(default_factory=list)
    confidence: float = 0.0
    ocr_conf: float | None = None
    gaps: list[tuple[float, float]] = field(default_factory=list, repr=False)

    @property
    def valid(self) -> bool:
        return len(self.stem) >= 8 and len(self.options) >= 2

    @property
    def needs_review(self) -> bool:
        return self.confidence < REVIEW_BELOW or bool(set(self.flags) & {"few_options", "short_stem", "empty_option", "garbled"})


@dataclass
class PaperParse:
    questions: list[ParsedQuestion]
    expected: int
    confidence: float
    pages: int
    ocr_pages: int = 0
    flags: list[str] = field(default_factory=list)
    sections: int = 1


# ---------------------------------------------------------------- lines

def lines_from_pdf(pdf, override: dict[int, list[dict]] | None = None, max_pages: int | None = None) -> list[dict]:
    """Reading-order lines for every page. `override` holds OCR lines for scanned pages (0-based page index)."""
    out: list[dict] = []
    for pno, page in enumerate(pdf.pages):
        if max_pages is not None and pno >= max_pages:
            break
        if override and pno in override:
            out.extend(override[pno])
            continue
        words = page.extract_words(x_tolerance=1.5, y_tolerance=2, keep_blank_chars=False)
        out.extend(words_to_lines(words, float(page.width), float(page.height), pno))
        page.flush_cache()
    return out


def strip_running_lines(lines: list[dict]) -> list[dict]:
    """Drop page numbers and headers or footers that repeat on several pages, so they do not leak into questions."""
    seen: dict[str, set[int]] = {}

    def edge(ln: dict) -> bool:
        return ln["top"] < 0.08 * ln["h"] or ln["bottom"] > 0.92 * ln["h"]

    for ln in lines:
        if edge(ln):
            seen.setdefault(re.sub(r"\d+", "#", ln["text"].strip().lower()), set()).add(ln["page"])
    drop = {k for k, pages in seen.items() if len(pages) >= 3}
    out = []
    for ln in lines:
        if edge(ln) and (_PAGE_NO.match(ln["text"]) or re.sub(r"\d+", "#", ln["text"].strip().lower()) in drop):
            continue
        out.append(ln)
    return out


# ---------------------------------------------------------------- parsing

def detect_style(lines: list[dict]) -> str:
    alpha = sum(1 for ln in lines if re.match(r"^\s*\(?[A-Ea-e][.)]", ln["text"]))
    digit = sum(1 for ln in lines if re.match(r"^\s*\([1-5]\)", ln["text"]))
    return "digit" if digit >= 3 and digit > alpha else "alpha"


def split_options(text: str, expected: str, style: str) -> tuple[str, list[tuple[str, str]]]:
    """Cut one line at option markers that arrive in order (A, B, C ...). Returns (text before the first, [(letter, text)])."""
    rx = _OPT_MARK_DIGIT if style == "digit" else _OPT_MARK_ALPHA
    hits: list[tuple[int, int, str]] = []
    nxt = expected
    for m in rx.finditer(text):
        raw = next(g for g in m.groups() if g)
        letter = LETTERS[int(raw) - 1] if raw.isdigit() else raw.upper()
        if letter == nxt:
            hits.append((m.start(), m.end(), letter))
            if nxt == LETTERS[-1]:
                break
            nxt = LETTERS[LETTERS.index(nxt) + 1]
    if not hits:
        return text, []
    prefix = text[: hits[0][0]].strip()
    segs = []
    for i, (_s, e, letter) in enumerate(hits):
        end = hits[i + 1][0] if i + 1 < len(hits) else len(text)
        segs.append((letter, text[e:end].strip()))
    return prefix, segs


def _append(base: str, extra: str) -> str:
    return f"{base} {extra.strip()}".strip()


def _add_stem(q: ParsedQuestion, text: str) -> None:
    latin, other, code = split_script(text)
    if other:
        q.alt_stem = _append(q.alt_stem, other)
        q.alt_script = code
        if "bilingual" not in q.flags:
            q.flags.append("bilingual")
    q.stem = _append(q.stem, latin if other else text)


def _add_option(q: ParsedQuestion, letter: str, text: str) -> None:
    latin, other, code = split_script(text)
    if other:
        q.alt_options[letter] = _append(q.alt_options.get(letter, ""), other)
        q.alt_script = code
        if "bilingual" not in q.flags:
            q.flags.append("bilingual")
    q.options[letter] = _append(q.options.get(letter, ""), latin if other else text)


def _complete(q: ParsedQuestion | None) -> bool:
    return q is None or len(q.options) >= 2


def parse_lines(lines: list[dict], style: str | None = None, keep_invalid: bool = False) -> list[ParsedQuestion]:
    """Group text lines into questions.

    A line starts a question only when its number is the next one (or one or two ahead, flagged), or is 1 again after
    at least five questions (a new section), and the previous question already has two options. Stray numbers, years
    and numbered statements inside a stem are therefore kept as text.
    """
    style = style or detect_style(lines)
    qs: list[ParsedQuestion] = []
    cur: ParsedQuestion | None = None
    opt: str | None = None
    section = 0
    prev_bottom = 0.0
    prev_page = -1
    for ln in lines:
        text = ln["text"]
        m = _Q_START.match(text)
        if m:
            n = int(m.group(1))
            last = qs[-1].number if qs and qs[-1].section == section else 0
            stem_open = cur is not None and len(cur.options) < 2 and (":" in cur.stem or cur.stem.rstrip().endswith(("-", "–")))
            gap = n > last + 1 and n <= last + 3 and last > 0
            starts_section = n == 1 and last >= 5 and _complete(cur)
            if not stem_open and (n == last + 1 or (gap and _complete(cur)) or starts_section):
                if starts_section:
                    section += 1
                cur = ParsedQuestion(n, "", {}, ln["page"], ln["top"], ln["bottom"], ln["h"], section=section, seq=len(qs) + 1)
                if "conf" in ln:
                    cur.ocr_conf = ln["conf"]
                if gap:
                    cur.flags.append("number_gap")
                _add_stem(cur, m.group(2).strip())
                qs.append(cur)
                opt = None
                prev_bottom, prev_page = ln["bottom"], ln["page"]
                continue
        if cur is None:
            continue
        if "conf" in ln:
            cur.ocr_conf = ln["conf"] if cur.ocr_conf is None else (cur.ocr_conf + ln["conf"]) / 2
        expected = LETTERS[len(cur.options)] if len(cur.options) < len(LETTERS) else None
        prefix, segs = split_options(text, expected, style) if expected else (text, [])
        if segs:
            if prefix:
                if opt:
                    _add_option(cur, opt, prefix)
                else:
                    _add_stem(cur, prefix)
            for letter, t in segs:
                cur.options[letter] = ""
                _add_option(cur, letter, t)
                opt = letter
        elif opt:
            _add_option(cur, opt, text)
        else:
            _add_stem(cur, text)
        if ln["page"] == cur.page:
            cur.bottom = max(cur.bottom, ln["bottom"])
            if prev_page == ln["page"] and ln["top"] - prev_bottom > FIGURE_GAP_POINTS:
                cur.gaps.append((prev_bottom, ln["top"]))
        prev_bottom, prev_page = ln["bottom"], ln["page"]
    for q in qs:
        _finish(q)
    return qs if keep_invalid else [q for q in qs if q.valid]


def _finish(q: ParsedQuestion) -> None:
    """Use the other-script text when there is no English, then score the question."""
    if len(q.stem) < 8 and q.alt_stem:
        q.stem, q.alt_stem = q.alt_stem, ""
        q.options = {k: q.alt_options.get(k, v) or v for k, v in q.options.items()} or dict(q.alt_options)
        for k, v in q.alt_options.items():
            q.options.setdefault(k, v)
        q.alt_options = {}
        q.flags.append("non_english_only")
    n = len(q.options)
    if n < 4:
        q.flags.append("few_options")
    if len(q.stem) < 15:
        q.flags.append("short_stem")
    if any(not v.strip() for v in q.options.values()):
        q.flags.append("empty_option")
    body = q.stem + "".join(q.options.values())
    junk = sum(1 for ch in body if not (ch.isalnum() or ch.isspace() or ch in ".,;:()-'\"/%&?+=<>–—’"))
    if body and junk / len(body) > 0.25:
        q.flags.append("garbled")
    q.confidence = score(q)


def score(q: ParsedQuestion) -> float:
    s = 0.4 if len(q.options) in (4, 5) else 0.2 if len(q.options) == 3 else 0.1
    s += 0.2 if len(q.stem) >= 20 else 0.1 if len(q.stem) >= 8 else 0.0
    s += 0.0 if "number_gap" in q.flags else 0.15
    s += 0.0 if "empty_option" in q.flags else 0.15
    s += 0.0 if "garbled" in q.flags else 0.1
    if q.ocr_conf is not None:
        s *= 0.6 + 0.4 * min(1.0, q.ocr_conf / 90.0)
    return round(min(1.0, s), 3)


def paper_confidence(all_qs: list[ParsedQuestion], valid: list[ParsedQuestion]) -> tuple[int, float]:
    """(how many questions the numbering says there are, a 0-1 score for the whole paper)."""
    top: dict[int, int] = {}
    for q in all_qs:
        top[q.section] = max(top.get(q.section, 0), q.number)
    expected = sum(top.values())
    if not valid or not expected:
        return expected, 0.0
    coverage = min(1.0, len(valid) / expected)
    return expected, round(coverage * sum(q.confidence for q in valid) / len(valid), 3)


# ---------------------------------------------------------------- answer keys

def parse_key(text: str) -> dict[int, str]:
    """{question number: letter} from an official answer key's text. A number the key gives two answers for is left out."""
    return merge_sections(parse_key_detail(text).sections)[0]


def parse_key_sections(text: str) -> list[dict[int, str]]:
    """One {number: letter} per section (see keyparse.py for the layouts read and how sections are told apart)."""
    return parse_key_detail(text).sections


def key_text_tables(pdf_bytes: bytes, max_pages: int = 60) -> str:
    """The same key read as ruled tables, one row per line (a second reading for keys whose text comes out column by column)."""
    rows: list[str] = []
    with pdfplumber.open(io.BytesIO(pdf_bytes)) as pdf:
        for i, p in enumerate(pdf.pages):
            if i >= max_pages:
                break
            try:
                for table in p.extract_tables():
                    rows.extend(" ".join((c or "").replace("\n", " ").strip() for c in row if c and c.strip()) for row in table)
            except Exception:  # a page pdfplumber cannot lay out as a table is simply not read this way
                pass
            p.flush_cache()
    return "\n".join(rows)


def key_text(pdf_bytes: bytes, max_pages: int = 60) -> str:
    with pdfplumber.open(io.BytesIO(pdf_bytes)) as pdf:
        parts = []
        for i, p in enumerate(pdf.pages):
            if i >= max_pages:
                break
            parts.append(p.extract_text() or "")
            p.flush_cache()
        return "\n".join(parts)


def read_key(pdf_bytes: bytes, ocr_lines: dict[int, list[dict]] | None = None, max_pages: int = 60) -> KeyParse:
    """A key PDF read from its text layer and from OCR text. The readings are parsed separately and compared, never mixed."""
    try:
        text = key_text(pdf_bytes, max_pages)
    except Exception:  # a damaged PDF has no text layer to read; OCR text may still exist
        text = ""
    ocr = lines_text([ln for ls in (ocr_lines or {}).values() for ln in ls])
    readings = list(dict.fromkeys(r for r in (text + "\n" + ocr, text, ocr) if r.strip()))
    kp = parse_key_readings(readings)
    if not kp.readable:
        try:
            tables = key_text_tables(pdf_bytes, max_pages)
        except Exception:
            tables = ""
        if tables.strip():
            alt = parse_key_readings([tables])
            if alt.readable:
                alt.flags.append("key_from_tables")
                return alt
    return kp


def lines_text(lines: list[dict]) -> str:
    return "\n".join(ln["text"] for ln in lines)


def apply_key(questions: list[ParsedQuestion], sections: list[dict[int, str]]) -> int:
    """Set `answer` from the key. Matches by (section, number) when the paper and key have the same number of sections,
    by number alone when the paper has one section, and never guesses otherwise. Returns how many answers were set."""
    paper_sections = {q.section for q in questions}
    if not sections or not questions:
        return 0
    if len(sections) == len(paper_sections):
        pick = lambda q: sections[q.section].get(q.number)  # noqa: E731
    elif len(paper_sections) == 1:
        merged, _ = merge_sections(sections)
        pick = lambda q: merged.get(q.number)  # noqa: E731
    else:
        return 0
    done = 0
    for q in questions:
        a = pick(q)
        if a and a in q.options:
            q.answer = a
            done += 1
    return done


# ---------------------------------------------------------------- figures and the paper as a whole

def _to_webp(img) -> bytes:
    if img.width > MAX_IMAGE_WIDTH:
        img = img.resize((MAX_IMAGE_WIDTH, round(img.height * MAX_IMAGE_WIDTH / img.width)))
    buf = io.BytesIO()
    img.convert("RGB").save(buf, "WEBP", quality=WEBP_QUALITY)
    return buf.getvalue()


def extract_paper(
    pdf_bytes: bytes,
    key: dict[int, str] | None = None,
    max_questions: int = 300,
    ocr_lines: dict[int, list[dict]] | None = None,
    max_pages: int | None = None,
    crop_figures: bool = True,
) -> PaperParse:
    """Draft questions from a question paper, with figure crops (WebP, about 70 quality, at most 1000 px wide)."""
    with pdfplumber.open(io.BytesIO(pdf_bytes)) as pdf:
        n_pages = len(pdf.pages)
        lines = strip_running_lines(lines_from_pdf(pdf, ocr_lines, max_pages))
        all_qs = parse_lines(lines, keep_invalid=True)
        qs = [q for q in all_qs if q.valid][:max_questions]
        images: dict[int, list[dict]] = {}
        for i, p in enumerate(pdf.pages):
            if max_pages is not None and i >= max_pages:
                break
            images[i] = [
                {k: im[k] for k in ("x0", "x1", "top", "bottom")}
                for im in p.images
                if im["bottom"] - im["top"] > 20 and im["x1"] - im["x0"] > 20
            ]
            p.flush_cache()  # pdfplumber keeps every parsed page object otherwise: hundreds of MB on a long paper
    expected, conf = paper_confidence(all_qs, qs)
    flags: list[str] = []
    if ocr_lines:
        flags.append("ocr")
        for q in qs:
            if q.page in ocr_lines and "ocr" not in q.flags:
                q.flags.append("ocr")
    if not qs:
        return PaperParse([], expected, 0.0, n_pages, len(ocr_lines or {}), flags + ["no_questions"], 1)
    if key:
        apply_key(qs, [key])
    render = pdfium.PdfDocument(pdf_bytes)
    cache: tuple[int, object] | None = None
    try:
        for i, q in enumerate(qs):
            nxt = next((n for n in qs[i + 1 :] if n.page == q.page), None)
            region_end = nxt.top if nxt else q.page_height
            figs = [im for im in images.get(q.page, []) if q.top - 2 <= im["top"] < region_end]
            if figs:
                top = max(0.0, min(q.top, *(im["top"] for im in figs)) - 4)
                bottom = min(q.page_height, max(q.bottom, *(im["bottom"] for im in figs)) + 4)
            elif ocr_lines and q.page in ocr_lines and q.gaps:
                g = max(q.gaps, key=lambda gg: gg[1] - gg[0])
                top, bottom = max(0.0, q.top - 4), min(q.page_height, max(q.bottom, g[1]) + 4)
                q.flags.append("figure_guess")
            else:
                continue
            q.has_figure = True
            if not crop_figures:
                continue
            if cache is None or cache[0] != q.page:
                if cache is not None:
                    cache[1].close()  # type: ignore[attr-defined]
                cache = (q.page, render[q.page].render(scale=RENDER_SCALE).to_pil())
            page_img = cache[1]
            box = (0, int(top * RENDER_SCALE), page_img.width, int(bottom * RENDER_SCALE))  # type: ignore[attr-defined]
            q.figure_webp = _to_webp(page_img.crop(box))  # type: ignore[attr-defined]
    finally:
        if cache is not None:
            cache[1].close()  # type: ignore[attr-defined]
        render.close()
    sections = max(q.section for q in qs) + 1
    if len({dominant_script(q.stem) for q in qs}) > 1:
        flags.append("mixed_scripts")
    return PaperParse(qs, expected, conf, n_pages, len(ocr_lines or {}), flags, sections)


def extract(pdf_bytes: bytes, key: dict[int, str] | None = None, max_questions: int = 300) -> list[ParsedQuestion]:
    """Draft questions from a text-layer question paper (r21 interface)."""
    return extract_paper(pdf_bytes, key, max_questions).questions
