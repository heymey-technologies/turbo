"""Memory guard for the papers service (r30).

The free Render instance has 512 MB. A big scanned paper can push the process past that and Render then restarts it
(the "exceeded its memory limit" email). Python and glibc keep freed memory, so the number only ever grows inside one
process. This module lets the job loop (a) hand freed memory back to the system after every job and (b) stop taking new
jobs while the process is close to the limit; the unfinished work stays in the queue and the next tick continues it.
"""

from __future__ import annotations

import ctypes
import gc
import os


def soft_limit_mb() -> int:
    """Stop starting new jobs above this resident size. Default 380 MB leaves room for one page of OCR."""
    try:
        return max(150, int(os.environ.get("PAPERS_MEMORY_SOFT_MB", "380")))
    except ValueError:
        return 380


def rss_mb(status_text: str | None = None) -> float | None:
    """Resident memory of this process in MB, read from /proc (Linux). None where /proc is not available."""
    try:
        text = status_text if status_text is not None else open("/proc/self/status", encoding="ascii").read()
    except OSError:
        return None
    for line in text.splitlines():
        if line.startswith("VmRSS:"):
            parts = line.split()
            if len(parts) >= 2 and parts[1].isdigit():
                return int(parts[1]) / 1024.0
    return None


def release() -> None:
    """Collect garbage and ask glibc to return freed pages to the system. A no-op where malloc_trim is missing."""
    gc.collect()
    try:
        ctypes.CDLL("libc.so.6").malloc_trim(0)
    except (OSError, AttributeError):
        pass


def over_limit(limit_mb: int | None = None) -> bool:
    """True when the process is above the soft limit even after releasing what it can."""
    limit = limit_mb if limit_mb is not None else soft_limit_mb()
    now = rss_mb()
    if now is None or now <= limit:
        return False
    release()
    after = rss_mb()
    return after is not None and after > limit
