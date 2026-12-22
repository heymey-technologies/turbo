import io

from PIL import Image
from reportlab.lib.utils import ImageReader
from reportlab.pdfgen import canvas

from app.questions import extract, key_text, parse_key


def _paper() -> bytes:
    buf = io.BytesIO()
    c = canvas.Canvas(buf, pagesize=(595, 842))
    y = 780

    def line(text, dy=16):
        nonlocal y
        c.drawString(60, y, text)
        y -= dy

    line("1. Which river is the longest in Tamil Nadu?")
    line("(A) Cauvery", 14)
    line("(B) Vaigai", 14)
    line("(C) Palar", 14)
    line("(D) Bhavani", 30)
    line("2. In the figure below, how many sides does the shape have?")
    img = Image.new("RGB", (300, 160), (200, 40, 40))
    c.drawImage(ImageReader(img), 60, y - 170, width=300, height=160)
    y -= 190
    line("(A) Three", 14)
    line("(B) Four", 14)
    line("(C) Five", 14)
    line("(D) Six", 30)
    line("3. The year 1947 is remembered for what?")
    line("(A) Independence", 14)
    line("(B) The Salt March", 14)
    c.save()
    return buf.getvalue()


def _key() -> bytes:
    buf = io.BytesIO()
    c = canvas.Canvas(buf)
    c.drawString(60, 780, "Answer key")
    c.drawString(60, 760, "1 A   2 B   3 A")
    c.save()
    return buf.getvalue()


def test_parse_key():
    assert parse_key("1 A 2. (C) 3-b 10 D") == {1: "A", 2: "C", 3: "B", 10: "D"}


def test_reads_questions_options_and_answers_from_the_key():
    key = parse_key(key_text(_key()))
    assert key == {1: "A", 2: "B", 3: "A"}
    qs = extract(_paper(), key)
    assert [q.number for q in qs] == [1, 2, 3]
    assert qs[0].stem.startswith("Which river")
    assert qs[0].options == {"A": "Cauvery", "B": "Vaigai", "C": "Palar", "D": "Bhavani"}
    assert [q.answer for q in qs] == ["A", "B", "A"]


def test_crops_only_the_question_with_a_figure_to_a_small_webp():
    qs = extract(_paper())
    assert [q.has_figure for q in qs] == [False, True, False]
    assert qs[1].figure_webp is not None and qs[1].figure_webp[:4] == b"RIFF"
    img = Image.open(io.BytesIO(qs[1].figure_webp))
    assert img.format == "WEBP" and img.width <= 1000
    assert qs[0].answer is None  # no key given: left for the reviewer


def test_a_page_without_text_yields_nothing():
    buf = io.BytesIO()
    c = canvas.Canvas(buf)
    c.save()
    assert extract(buf.getvalue()) == []
