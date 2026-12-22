import sys
import types

import pytest

from app import ocr
from app.questions import extract_paper
from tests.helpers import scanned_paper, text_paper


def test_text_layer_detection():
    assert ocr.has_text_layer(text_paper()) is True
    assert ocr.has_text_layer(scanned_paper()) is False
    assert ocr.page_count(text_paper()) == 1
    assert ocr.pages_with_text(text_paper(), [0]) == {0}
    assert ocr.pages_with_text(scanned_paper(), [0]) == set()


def _fake_tesseract(monkeypatch, words):
    mod = types.ModuleType("pytesseract")
    mod.Output = types.SimpleNamespace(DICT="dict")
    mod.get_languages = lambda config="": ["eng", "osd"]
    seen = {}

    def image_to_data(img, lang, config, output_type):
        seen["lang"] = lang
        cols = {k: [] for k in ("text", "conf", "left", "top", "width", "height")}
        for text, x, y in words:
            cols["text"].append(text)
            cols["conf"].append("90")
            cols["left"].append(x)
            cols["top"].append(y)
            cols["width"].append(60)
            cols["height"].append(20)
        cols["text"].append("")
        cols["conf"].append("-1")
        for k in ("left", "top", "width", "height"):
            cols[k].append(0)
        return cols

    mod.image_to_data = image_to_data
    monkeypatch.setitem(sys.modules, "pytesseract", mod)
    return seen


def test_ocr_pages_turns_pixels_into_points_and_falls_back_to_english(monkeypatch):
    monkeypatch.setenv("PAPERS_OCR_DPI", "144")  # 2 pixels per point
    seen = _fake_tesseract(monkeypatch, [("1.", 200, 400), ("Which", 280, 400), ("river?", 360, 400)])
    pages = ocr.ocr_pages(scanned_paper(), [0], "eng+tam+hin")
    assert seen["lang"] == "eng"  # tam and hin packs are not installed in the fake
    assert len(pages) == 1 and pages[0].lines[0]["text"] == "1. Which river?"
    assert abs(pages[0].lines[0]["top"] - 200) < 1 and pages[0].mean_conf == 90.0


def test_ocr_lines_flow_through_the_parser_and_are_marked(monkeypatch):
    lines = {0: [
        {"text": "1. Which river is the longest in Tamil Nadu?", "top": 100.0, "bottom": 110.0, "page": 0, "h": 842.0, "conf": 88.0},
        {"text": "(A) Cauvery", "top": 120.0, "bottom": 130.0, "page": 0, "h": 842.0, "conf": 88.0},
        {"text": "(B) Vaigai", "top": 140.0, "bottom": 150.0, "page": 0, "h": 842.0, "conf": 88.0},
        {"text": "(C) Palar", "top": 160.0, "bottom": 170.0, "page": 0, "h": 842.0, "conf": 88.0},
        {"text": "(D) Bhavani", "top": 180.0, "bottom": 190.0, "page": 0, "h": 842.0, "conf": 88.0},
    ]}
    res = extract_paper(scanned_paper(), ocr_lines=lines)
    assert [q.number for q in res.questions] == [1]
    assert "ocr" in res.flags and "ocr" in res.questions[0].flags and res.ocr_pages == 1
    assert 0.8 < res.questions[0].confidence < 1.0  # OCR noise lowers it a little


def test_scanned_pdf_without_ocr_lines_yields_nothing_and_says_why():
    res = extract_paper(scanned_paper())
    assert res.questions == [] and "no_questions" in res.flags


def test_availability_is_false_without_the_binary(monkeypatch):
    monkeypatch.setattr(ocr.shutil, "which", lambda name: None)
    assert ocr.available() is False


@pytest.mark.skipif(not ocr.available(), reason="Tesseract is not installed")
def test_real_tesseract_reads_a_scanned_paper():
    data = scanned_paper()
    pages = ocr.ocr_pages(data, [0], "eng")
    res = extract_paper(data, ocr_lines={p.page: p.lines for p in pages})
    assert len(res.questions) >= 2
    assert res.questions[0].options.get("A", "").lower().startswith("cauvery")


def test_low_confidence_pages_are_read_again_at_300_dpi_and_the_better_reading_wins(monkeypatch):
    monkeypatch.delenv("PAPERS_OCR_DPI", raising=False)
    monkeypatch.delenv("PAPERS_OCR_RETRY_DPI", raising=False)
    assert ocr.dpi() == 150 and ocr.retry_dpi() == 300
    calls: list[int] = []
    mod = types.ModuleType("pytesseract")
    mod.Output = types.SimpleNamespace(DICT="dict")
    mod.get_languages = lambda config="": ["eng"]

    def image_to_data(img, lang, config, output_type):
        calls.append(img.size[0])
        conf = "40" if len(calls) == 1 else "85"
        return {"text": ["1.", "Which"], "conf": [conf, conf], "left": [10, 40], "top": [10, 10], "width": [20, 40], "height": [10, 10]}

    mod.image_to_data = image_to_data
    monkeypatch.setitem(sys.modules, "pytesseract", mod)
    pages = ocr.ocr_pages(scanned_paper(), [0])
    assert len(calls) == 2 and calls[1] == pytest.approx(calls[0] * 2, rel=0.02)
    assert pages[0].dpi == 300 and pages[0].mean_conf == 85.0


def test_confident_pages_are_read_once(monkeypatch):
    monkeypatch.delenv("PAPERS_OCR_DPI", raising=False)
    seen = _fake_tesseract(monkeypatch, [("1.", 20, 40)])
    pages = ocr.ocr_pages(scanned_paper(), [0])
    assert seen["lang"] == "eng" and pages[0].dpi == 150
