"""Duplicate detection for draft questions across years and papers (r22).

Exact duplicates share a hash of the normalised stem and the set of options (so a re-ordered option list still matches).
Near duplicates (a year-old question with one word changed, or a re-typeset copy) share most word pairs of
stem plus options. Duplicates are flagged for Desk, never deleted: the same question in two papers is real history.
"""

from __future__ import annotations

import hashlib
import re

from .cleanup import content_key

NEAR_THRESHOLD = 0.75
_WS = re.compile(r"[^\w]+", re.U)


def norm(text: str) -> str:
    return _WS.sub(" ", text.lower()).strip()


def stem_hash(stem: str, options: dict[str, str]) -> str:
    body = norm(stem) + "|" + "|".join(sorted(norm(v) for v in options.values()))
    return hashlib.sha1(body.encode("utf8")).hexdigest()  # nosemgrep: python.lang.security.insecure-hash-algorithms.insecure-hash-algorithm-sha1 -- dedupe key, not a signature


def shingles(text: str, k: int = 2) -> set[str]:
    words = norm(text).split()
    if len(words) <= k:
        return {" ".join(words)} if words else set()
    return {" ".join(words[i : i + k]) for i in range(len(words) - k + 1)}


def jaccard(a: set[str], b: set[str]) -> float:
    if not a or not b:
        return 0.0
    return len(a & b) / len(a | b)


class DupIndex:
    """In-memory index of questions already known for one exam. Memory is bounded by the exam's draft count."""

    def __init__(self) -> None:
        self._hash: dict[str, str] = {}
        self._sh: dict[str, set[str]] = {}
        self._inv: dict[str, set[str]] = {}

    def add(self, qid: str, stem: str, options: dict[str, str]) -> None:
        self._hash.setdefault(stem_hash(stem, options), qid)
        self._hash.setdefault(content_key(stem, options), qid)
        sh = shingles(stem + " " + " ".join(options.values()))
        self._sh[qid] = sh
        for s in sh:
            self._inv.setdefault(s, set()).add(qid)

    def find(self, stem: str, options: dict[str, str], skip: str | None = None) -> tuple[str, float] | None:
        """(id of an earlier copy, similarity 0-1) or None."""
        hit = self._hash.get(stem_hash(stem, options)) or self._hash.get(content_key(stem, options))
        if hit and hit != skip:
            return hit, 1.0
        sh = shingles(stem + " " + " ".join(options.values()))
        votes: dict[str, int] = {}
        for s in sh:
            for qid in self._inv.get(s, ()):
                if qid != skip:
                    votes[qid] = votes.get(qid, 0) + 1
        best: tuple[str, float] | None = None
        for qid, _n in sorted(votes.items(), key=lambda kv: -kv[1])[:5]:
            sim = jaccard(sh, self._sh[qid])
            if sim >= NEAR_THRESHOLD and (best is None or sim > best[1]):
                best = (qid, round(sim, 3))
        return best
