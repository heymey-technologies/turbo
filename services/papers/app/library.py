"""The local paper library: every official PDF is downloaded once and kept on this computer.

Originals are stored as <library>/<sha256>.pdf, never changed and never fetched again: OCR and parsing read them from disk,
so a run uses no Cloudinary bandwidth. Only a smaller viewing copy goes to Cloudinary (free plan: 10 MB for one raw file).
A scan is re-rendered as compressed page images; a PDF with real text is uploaded as it is unless it is over the limit.
"""

from __future__ import annotations

import io
import os
from collections.abc import Callable
from pathlib import Path
from urllib.parse import urlparse

import pypdfium2 as pdfium
from PIL import ImageChops

from . import ocr

UPLOAD_LIMIT = 10 * 1000 * 1000  # Cloudinary free plan, one raw file
SMALL_ENOUGH = 700 * 1000  # not worth touching
STEPS = ((150, 60), (130, 50), (110, 42), (90, 35))  # (dpi, JPEG quality), best first
MAX_INCHES = 17  # some scans claim a poster-sized page; never render more pixels than an A3 sheet has
GREY_TOLERANCE = 24  # channel difference that still counts as black and white (scanner tint)


def _is_grey(img) -> bool:
    small = img.convert("RGB").resize((80, 80))
    r, g, b = small.split()
    # Highest histogram bin in use = the largest difference between two colour channels.
    spread = [max(v for v, n in enumerate(ImageChops.difference(x, y).histogram()) if n) for x, y in ((r, g), (g, b), (r, b))]
    return max(spread) <= GREY_TOLERANCE


def _render(data: bytes, dpi: int, quality: int) -> bytes:
    """The same pages as JPEG images. One page is held in memory at a time."""
    src = pdfium.PdfDocument(data)
    out = pdfium.PdfDocument.new()
    try:
        for i in range(len(src)):
            page = src[i]
            width, height = page.get_size()
            img = page.render(scale=min(dpi / 72, dpi * MAX_INCHES / max(width, height))).to_pil()
            img = img.convert("L" if _is_grey(img) else "RGB")
            jpeg = io.BytesIO()
            img.save(jpeg, "JPEG", quality=quality, optimize=True)
            jpeg.seek(0)
            picture = pdfium.PdfImage.new(out)
            picture.load_jpeg(jpeg, inline=True)
            picture.set_matrix(pdfium.PdfMatrix().scale(width, height))
            target = out.new_page(width, height)
            target.insert_obj(picture)
            target.gen_content()
            target.close()
            page.close()
        buf = io.BytesIO()
        out.save(buf)
        return buf.getvalue()
    finally:
        out.close()
        src.close()


def shrink_pdf(data: bytes, limit: int = UPLOAD_LIMIT) -> bytes:
    """A smaller copy for viewing, or the same bytes when that is already the best choice. Raises ValueError if nothing fits."""
    if len(data) <= SMALL_ENOUGH or (len(data) <= limit and ocr.has_text_layer(data)):
        return data
    best = data
    for dpi, quality in STEPS:
        try:
            candidate = _render(data, dpi, quality)
        except pdfium.PdfiumError:  # a page pdfium cannot draw: the original is still fine when it fits
            break
        if len(candidate) < len(best):
            best = candidate
        if len(best) <= limit:
            return best
    if len(best) <= limit:
        return best
    raise ValueError(f"still {len(best) // 1_000_000} MB after shrinking (limit {limit // 1_000_000} MB)")


class Library:
    def __init__(self, root: Path, upload: Callable[[bytes, str, str, str, str], str], fetch: Callable[[str], bytes], log: Callable[[str], None] = print):
        self.root, self._upload, self._fetch, self._log = root, upload, fetch, log
        root.mkdir(parents=True, exist_ok=True)
        self._index = root / "urls.txt"  # "<sha256> <address>" per line: which address gave which file
        lines = self._index.read_text(encoding="utf-8").splitlines() if self._index.exists() else []
        self._urls = {url: sha for sha, _, url in (line.partition(" ") for line in lines)}

    def path(self, sha: str) -> Path:
        if len(sha) != 64 or any(c not in "0123456789abcdef" for c in sha):
            raise ValueError("not a SHA-256 name")
        return self.root / f"{sha}.pdf"

    def save(self, data: bytes, sha: str) -> None:
        target = self.path(sha)
        if target.exists():
            return
        part = target.with_suffix(".part")  # a run stopped half-way never leaves a broken PDF behind
        part.write_bytes(data)
        os.replace(part, target)

    def upload_pdf(self, data: bytes, sha: str, source_url: str, exam: str, kind: str) -> str:
        """Keep the original here first, then upload the small copy under the original's name."""
        self.save(data, sha)
        if self._urls.get(source_url) != sha:
            with self._index.open("a", encoding="utf-8", newline="\n") as f:
                f.write(f"{sha} {source_url}\n")
            self._urls[source_url] = sha
        small = shrink_pdf(data)
        if len(small) < len(data):
            self._log(f"{sha[:12]}: {len(data) / 1e6:.1f} MB -> {len(small) / 1e6:.1f} MB")
        return self._upload(small, sha, source_url, exam, kind)

    def saved(self, source_url: str) -> bytes | None:
        """The file this address gave earlier, so a retry after a failed upload does not download it again."""
        sha = self._urls.get(source_url)
        return self.path(sha).read_bytes() if sha and self.path(sha).exists() else None

    def fetch_stored(self, url: str) -> bytes:
        """The original from disk; the stored copy only for a file this computer never had."""
        sha = Path(urlparse(url).path).name.split(".")[0]
        try:
            local = self.path(sha)
        except ValueError:
            return self._fetch(url)
        if local.exists():
            return local.read_bytes()
        data = self._fetch(url)
        # Kept under the name used to look it up, so the next read is free. It may be the smaller copy, so never overwrite.
        self.save(data, sha)
        return data
