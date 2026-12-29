"""File storage and the HeyMey API calls the pipeline uses (r22). Cloudinary raw files, as the service already did.

PDFs are named by their SHA-256 so a file is stored once however many addresses list it. Figure crops are WebP images
named by content. Reading a stored PDF back (for OCR or parsing in a later job) is a plain download of our own file.
Environment: CLOUDINARY_URL, HEYMEY_API_URL, PAPERS_SERVICE_SECRET (names only; values live in Render or GitHub).

Archive copy (r24), OFF by default: it fills the 1 GB of Supabase Free storage and nothing reads it back. With
PAPERS_ARCHIVE_TO_SUPABASE=1, SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY set, every PDF is also stored in the private
Supabase Storage bucket PAPERS_BUCKET (default "papers") as <sha256>.pdf. Cloudinary stays the address the API and Desk
use; the bucket is the long-term archive that does not depend on Cloudinary's quota. A failed archive copy is logged by
the caller's job and never loses the file, because the Cloudinary copy already exists.
"""

from __future__ import annotations

import hashlib
import os

import cloudinary
import cloudinary.api
import cloudinary.exceptions
import cloudinary.uploader
import requests

SECRET_HEADER = "x-heymey-papers-secret"
FOLDER = "heymey/papers"
FIGURE_FOLDER = "heymey/paper-figures"
MAX_STORED_BYTES = int(os.environ.get("PAPERS_MAX_PDF_MB", "40")) * 1024 * 1024


def secret() -> str:
    s = os.environ.get("PAPERS_SERVICE_SECRET", "")
    if len(s) < 32:
        raise RuntimeError("PAPERS_SERVICE_SECRET is not set")
    return s


def configure() -> None:
    cloudinary.config(secure=True)  # reads CLOUDINARY_URL


def archive_pdf(data: bytes, sha256: str, post=requests.post) -> str | None:
    """Private Supabase Storage copy, once per content. Returns the object path, or None when not configured."""
    base = os.environ.get("SUPABASE_URL", "").rstrip("/")
    key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")
    if os.environ.get("PAPERS_ARCHIVE_TO_SUPABASE") != "1" or not base or not key:
        return None
    bucket = os.environ.get("PAPERS_BUCKET", "papers")
    path = f"{bucket}/{sha256}.pdf"
    r = post(
        f"{base}/storage/v1/object/{path}",
        data=data,
        headers={"authorization": f"Bearer {key}", "apikey": key, "content-type": "application/pdf", "x-upsert": "false"},
        timeout=120,
    )
    # 409 or a 400 "Duplicate" body: already archived, which is the same as success (content-named).
    if r.status_code in (200, 201, 409) or (r.status_code == 400 and "uplicate" in r.text):
        return path
    raise RuntimeError(f"archive upload failed: HTTP {r.status_code}")


def upload_pdf(data: bytes, sha256: str, source_url: str, exam: str, kind: str) -> str:
    """Upload once per file content (and archive it in Supabase Storage when configured). Returns the Cloudinary https URL."""
    archive_pdf(data, sha256)
    public_id = f"{FOLDER}/{sha256}"
    try:
        return cloudinary.api.resource(public_id, resource_type="raw")["secure_url"]
    except cloudinary.exceptions.NotFound:
        pass
    r = cloudinary.uploader.upload(
        data,
        resource_type="raw",
        public_id=public_id,
        overwrite=False,
        context={"source": source_url[:250], "exam": exam, "kind": kind},
        tags=["heymey-papers", exam, kind],
    )
    return r["secure_url"]


def upload_figure(webp: bytes) -> str:
    public_id = f"{FIGURE_FOLDER}/{hashlib.sha256(webp).hexdigest()}"
    r = cloudinary.uploader.upload(webp, resource_type="image", public_id=public_id, overwrite=False, tags=["heymey-paper-figures"])
    return r["secure_url"]


def fetch_stored(url: str) -> bytes:
    """Our own stored PDF, streamed with a size cap."""
    if "cloudinary.com" not in url:
        raise ValueError("not a stored file")
    r = requests.get(url, stream=True, timeout=120)
    r.raise_for_status()
    buf = bytearray()
    for chunk in r.iter_content(256 * 1024):
        buf.extend(chunk)
        if len(buf) > MAX_STORED_BYTES:
            raise ValueError("stored file larger than the limit")
    out = bytes(buf)
    del buf  # the download buffer and its copy would otherwise both stay alive for the whole job
    return out


def _post(path: str, items: list[dict], timeout: int) -> dict:
    api = os.environ["HEYMEY_API_URL"].rstrip("/")
    r = requests.post(
        f"{api}{path}",
        json={"items": items},
        headers={SECRET_HEADER: secret(), "content-type": "application/json"},
        timeout=timeout,
    )
    r.raise_for_status()
    return r.json()


def report_files(items: list[dict]) -> dict:
    return _post("/v1/internal/papers", items, 60)


def auto_publish() -> dict:
    """D-2026-12-02-02: the API publishes auto-checked drafts with an official key answer when papers.auto_publish is 1."""
    api = os.environ["HEYMEY_API_URL"].rstrip("/")
    r = requests.post(f"{api}/v1/internal/papers/auto-publish", json={"limit": 500},
                      headers={SECRET_HEADER: secret(), "content-type": "application/json"}, timeout=120)
    r.raise_for_status()
    return r.json()


def report_questions(items: list[dict]) -> dict:
    return _post("/v1/internal/papers/questions", items, 120)
