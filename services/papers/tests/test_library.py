"""The local library: originals kept once, small copies uploaded, disk before network."""

from __future__ import annotations

import hashlib
import io

import pypdfium2 as pdfium
import pytest
from PIL import Image

from app import library, ocr
from app.library import Library


def scan_pdf(pages: int = 2, size: tuple[int, int] = (1700, 2200), colour: bool = False) -> bytes:
    """Noisy page images without a text layer, like a scanned paper."""
    imgs = [Image.effect_noise(size, 60) for _ in range(pages)]
    if colour:
        imgs = [Image.merge("RGB", (i, i.point(lambda v: 255 - v), i)) for i in imgs]
    buf = io.BytesIO()
    imgs[0].save(buf, "PDF", save_all=True, append_images=imgs[1:], resolution=200, quality=95)
    return buf.getvalue()


def test_a_scan_gets_smaller_and_keeps_its_pages():
    data = scan_pdf()
    small = library.shrink_pdf(data)
    assert small.startswith(b"%PDF") and len(small) < len(data) * 0.6
    assert ocr.page_count(small) == 2
    a, b = pdfium.PdfDocument(data), pdfium.PdfDocument(small)
    assert a[0].get_size() == pytest.approx(b[0].get_size(), abs=1)
    # The picture fills the page: the rendered copy is not blank.
    lo, hi = b[0].render(scale=0.5).to_pil().convert("L").getextrema()
    assert hi - lo > 60


def test_colour_is_kept_only_where_there_is_colour():
    assert library._is_grey(Image.new("RGB", (50, 50), (200, 195, 190)))
    assert not library._is_grey(Image.new("RGB", (50, 50), (200, 20, 20)))


def test_over_the_limit_steps_down_and_then_gives_up():
    data = scan_pdf(1)
    first = len(library._render(data, *library.STEPS[0]))
    assert len(library.shrink_pdf(data, limit=first - 1)) < first
    with pytest.raises(ValueError, match="after shrinking"):
        library.shrink_pdf(data, limit=1000)


def test_original_is_kept_and_never_fetched_again(tmp_path):
    data = scan_pdf()
    sha = hashlib.sha256(data).hexdigest()
    sent: list[bytes] = []

    def upload(d, s, url, exam, kind):
        sent.append(d)
        return f"https://res.cloudinary.com/x/raw/upload/v1/heymey/papers/{s}"

    def fetch(_url):
        raise AssertionError("must not use the network")

    lib = Library(tmp_path / "lib", upload, fetch, log=lambda _m: None)
    url = lib.upload_pdf(data, sha, "https://x", "ssc-cgl", "question_paper")
    assert len(sent[0]) < len(data)
    assert lib.fetch_stored(url) == data  # OCR reads the full-quality original
    assert sorted(p.name for p in (tmp_path / "lib").iterdir()) == sorted([f"{sha}.pdf", "urls.txt"])


def test_a_file_that_cannot_be_uploaded_is_still_kept(tmp_path):
    data = scan_pdf(1)
    sha = hashlib.sha256(data).hexdigest()

    def upload(*_a):
        raise RuntimeError("quota")

    lib = Library(tmp_path, upload, lambda _u: b"", log=lambda _m: None)
    with pytest.raises(RuntimeError):
        lib.upload_pdf(data, sha, "u", "e", "k")
    # The next run starts from the saved file instead of the official site.
    again = Library(tmp_path, upload, lambda _u: b"", log=lambda _m: None)
    assert again.saved("u") == data and again.saved("other") is None


def test_unknown_stored_file_is_fetched_once(tmp_path):
    calls: list[str] = []

    def fetch(url):
        calls.append(url)
        return b"%PDF-1.4 x"

    lib = Library(tmp_path, lambda *_a: "", fetch)
    url = f"https://res.cloudinary.com/x/raw/upload/heymey/papers/{'a' * 64}"
    assert lib.fetch_stored(url) == lib.fetch_stored(url) == b"%PDF-1.4 x"
    assert len(calls) == 1
    lib.fetch_stored("https://res.cloudinary.com/x/other-name")
    assert len(calls) == 2
    with pytest.raises(ValueError):
        lib.path("../../etc/passwd")


def test_a_poster_sized_page_is_not_rendered_at_full_size():
    buf = io.BytesIO()
    Image.effect_noise((2480, 3508), 60).save(buf, "PDF", resolution=72, quality=95)  # one pixel per point
    small = library.shrink_pdf(buf.getvalue())
    image = next(iter(pdfium.PdfDocument(small)[0].get_objects()))
    assert max(image.get_px_size()) <= 150 * library.MAX_INCHES + 1


def test_a_page_that_cannot_be_drawn_keeps_the_original(monkeypatch):
    def broken(*_a):
        raise pdfium.PdfiumError("bad page")

    monkeypatch.setattr(library, "_render", broken)
    data = scan_pdf(1)
    assert library.shrink_pdf(data) == data
    with pytest.raises(ValueError):
        library.shrink_pdf(data, limit=1000)
