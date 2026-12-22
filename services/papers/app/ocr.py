"""OCR for scanned papers (r22). Tesseract only: open source and light enough for a small Render instance.

A scanned PDF has no text layer, so each page is rendered to an image (one page at a time, so memory stays flat) and read
with Tesseract. Languages come from PAPERS_OCR_LANGS (default English, Tamil and Hindi; the matching `tesseract-ocr-*`
language packs must be installed, see the Dockerfile). If Tesseract is not installed, scanned papers are reported as
"ocr_unavailable" and left for Ops; nothing crashes. PaddleOCR and EasyOCR were considered and left out: both need
hundreds of MB of models and PyTorch or Paddle, which does not fit a 512 MB instance.
"""

from __future__ import annotations

import os
import shutil
from dataclasses import dataclass
from typing import Any

import pypdfium2 as pdfium

from .layout import words_to_lines

DEFAULT_LANGS = "eng+tam+hin"
MIN_CHARS_PER_PAGE = 15


def configured_langs() -> str:
    return os.environ.get("PAPERS_OCR_LANGS", DEFAULT_LANGS)


def dpi() -> int:
    """First-pass resolution. 150 dpi keeps a rendered A4 page near 2 MB in greyscale, well inside 512 MB."""
    return max(100, min(400, int(os.environ.get("PAPERS_OCR_DPI", "150"))))


def retry_dpi() -> int:
    """Second pass, only for pages whose first-pass confidence was low."""
    return max(dpi(), min(400, int(os.environ.get("PAPERS_OCR_RETRY_DPI", "300"))))


def low_conf() -> float:
    """Mean Tesseract word confidence (0..100) under which a page is read again at retry_dpi()."""
    return float(os.environ.get("PAPERS_OCR_LOW_CONF", "60"))


def available() -> bool:
    if shutil.which("tesseract") is None:
        return False
    try:
        import pytesseract  # noqa: F401
    except ImportError:
        return False
    return True


def usable_langs(requested: str | None = None) -> str:
    """The requested languages that are really installed, as a Tesseract `a+b` string. Falls back to English."""
    import pytesseract

    want = [x for x in (requested or configured_langs()).split("+") if x]
    have = set(pytesseract.get_languages(config=""))
    use = [x for x in want if x in have]
    return "+".join(use) if use else "eng"


def page_count(pdf_bytes: bytes) -> int:
    doc = pdfium.PdfDocument(pdf_bytes)
    try:
        return len(doc)
    finally:
        doc.close()


def has_text_layer(pdf_bytes: bytes, sample: int = 6) -> bool:
    """True when most sampled pages carry real text. Evenly spaced pages are sampled so a cover page does not decide."""
    doc = pdfium.PdfDocument(pdf_bytes)
    try:
        n = len(doc)
        if n == 0:
            return False
        step = max(1, n // sample)
        idx = list(range(0, n, step))[:sample]
        good = 0
        for i in idx:
            page = doc[i]
            tp = page.get_textpage()
            text = tp.get_text_range() or ""
            tp.close()
            page.close()
            if sum(ch.isalnum() for ch in text) >= MIN_CHARS_PER_PAGE:
                good += 1
        return good * 2 >= len(idx)
    finally:
        doc.close()


@dataclass
class OcrPage:
    page: int
    lines: list[dict]
    mean_conf: float
    dpi: int = 0


def _read_page(doc, pno: int, lang: str, at_dpi: int) -> OcrPage:
    """One page: render, read, free the image before the next page. Peak memory is one rendered page."""
    import pytesseract

    scale = at_dpi / 72.0
    page = doc[pno]
    width_pt, height_pt = page.get_size()
    bitmap = page.render(scale=scale)
    img = bitmap.to_pil().convert("L")
    bitmap.close()
    page.close()
    data = pytesseract.image_to_data(img, lang=lang, config="--psm 3", output_type=pytesseract.Output.DICT)
    img.close()
    words: list[Any] = []
    for i, text in enumerate(data["text"]):
        conf = float(data["conf"][i])
        if not text.strip() or conf < 0:
            continue
        x, y, w, h = (data[k][i] for k in ("left", "top", "width", "height"))
        words.append({"text": text, "x0": x / scale, "x1": (x + w) / scale, "top": y / scale, "bottom": (y + h) / scale, "conf": conf})
    del data
    lines = words_to_lines(words, width_pt, height_pt, pno)
    mean = sum(w["conf"] for w in words) / len(words) if words else 0.0
    return OcrPage(pno, lines, mean, at_dpi)


def ocr_pages(pdf_bytes: bytes, pages: list[int], langs: str | None = None) -> list[OcrPage]:
    """OCR the given 0-based pages, one at a time. Each page is read at dpi() (150 by default); a page whose mean
    confidence is under low_conf() is read once more at retry_dpi() (300) and the better reading is kept. Lines use
    PDF points, the same shape as text-layer lines."""
    lang = usable_langs(langs)
    first, second, floor = dpi(), retry_dpi(), low_conf()
    doc = pdfium.PdfDocument(pdf_bytes)
    out: list[OcrPage] = []
    try:
        for pno in pages:
            got = _read_page(doc, pno, lang, first)
            if got.mean_conf < floor and second > first:
                again = _read_page(doc, pno, lang, second)
                if again.mean_conf > got.mean_conf:
                    got = again
            out.append(got)
    finally:
        doc.close()
    return out


def pages_with_text(pdf_bytes: bytes, indices: list[int]) -> set[int]:
    """Which of the given 0-based pages already carry a text layer (they need no OCR)."""
    doc = pdfium.PdfDocument(pdf_bytes)
    have: set[int] = set()
    try:
        for i in indices:
            page = doc[i]
            tp = page.get_textpage()
            if sum(ch.isalnum() for ch in (tp.get_text_range() or "")) >= MIN_CHARS_PER_PAGE:
                have.add(i)
            tp.close()
            page.close()
    finally:
        doc.close()
    return have
