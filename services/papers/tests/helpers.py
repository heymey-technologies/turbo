"""Small synthetic PDFs for the tests: text-layer papers, a two-column paper and a scanned (image-only) paper."""

from __future__ import annotations

import io

from PIL import Image, ImageDraw, ImageFont
from reportlab.lib.utils import ImageReader
from reportlab.pdfgen import canvas


def pdf_from_pages(pages: list[list[tuple[float, float, str]]], size: tuple[float, float] = (595, 842)) -> bytes:
    """Each page is a list of (x, y_from_top, text)."""
    buf = io.BytesIO()
    c = canvas.Canvas(buf, pagesize=size)
    for page in pages:
        for x, y, text in page:
            c.drawString(x, size[1] - y, text)
        c.showPage()
    c.save()
    return buf.getvalue()


def stack(lines: list[str], x: float = 60, top: float = 60, step: float = 16) -> list[tuple[float, float, str]]:
    return [(x, top + i * step, t) for i, t in enumerate(lines)]


QUESTIONS = [
    ("Which river is the longest in Tamil Nadu?", ["Cauvery", "Vaigai", "Palar", "Bhavani"]),
    ("Who wrote the Tamil epic Silappathikaram?", ["Ilango Adigal", "Kamban", "Thiruvalluvar", "Avvaiyar"]),
    ("The Preamble of the Constitution begins with which words?", ["We the People", "In the name of God", "All citizens", "The Union"]),
    ("Which gas do plants take in for photosynthesis?", ["Oxygen", "Carbon dioxide", "Nitrogen", "Helium"]),
    ("What is the capital city of Tamil Nadu?", ["Madurai", "Coimbatore", "Chennai", "Salem"]),
    ("The Kallanai dam is built across which river?", ["Cauvery", "Periyar", "Tamirabarani", "Noyyal"]),
]


def question_lines(start: int = 1, inline: bool = False, digits: bool = False, n: int | None = None) -> list[str]:
    out: list[str] = []
    for i, (stem, opts) in enumerate(QUESTIONS[: n or len(QUESTIONS)], start):
        out.append(f"{i}. {stem}")
        marks = [f"({j})" for j in "1234"] if digits else [f"({c})" for c in "ABCD"]
        if inline:
            out.append(" ".join(f"{m} {o}" for m, o in zip(marks, opts)))
        else:
            out.extend(f"{m} {o}" for m, o in zip(marks, opts))
    return out


def text_paper(**kw) -> bytes:
    return pdf_from_pages([stack(question_lines(**kw), step=14)])


def key_pdf(answers: str = "1 B  2 A  3 A  4 B  5 C  6 A") -> bytes:
    return pdf_from_pages([stack(["Answer key", answers])])


def two_column_paper() -> bytes:
    left = stack(question_lines(1, n=3), x=50, top=100, step=14)
    right = stack(question_lines(4, n=3), x=470, top=100, step=14)
    heading = [(50, 60, "GENERAL STUDIES PAPER ONE ALL QUESTIONS ARE COMPULSORY READ EACH CAREFULLY BEFORE ANSWERING")]
    return pdf_from_pages([heading + left + right], size=(900, 842))


def scanned_paper(lines: list[str] | None = None, pages: int = 1) -> bytes:
    """A PDF whose only content is a picture of text (no text layer), as from a scanner."""
    lines = lines or question_lines(1, n=3)
    img = Image.new("L", (1240, 1754), 255)  # A4 at 150 dpi
    d = ImageDraw.Draw(img)
    try:
        font = ImageFont.truetype("DejaVuSans.ttf", 30)
    except OSError:
        font = ImageFont.load_default(size=30)
    y = 160
    for t in lines:
        d.text((120, y), t, fill=0, font=font)
        y += 48
    buf = io.BytesIO()
    c = canvas.Canvas(buf, pagesize=(595, 842))
    for _ in range(pages):
        c.drawImage(ImageReader(img), 0, 0, width=595, height=842)
        c.showPage()
    c.save()
    return buf.getvalue()
