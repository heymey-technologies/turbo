"""Map a draft question to a syllabus topic (r22). Explainable keyword overlap, high confidence only.

A topic is a name from the exam's own syllabus (for example "Preamble of the Constitution"). A question maps to a topic
when most of the topic's significant words appear in the question and no other topic of the same exam comes close.
Anything less certain stays unmapped for a person in Desk. No AI is involved and nothing is sent anywhere.
"""

from __future__ import annotations

import math
import re
from dataclasses import dataclass, field

METHOD = "keyword-overlap-v1"
MIN_CONFIDENCE = 0.6
MIN_MARGIN = 0.25
_STOP = frozenset(
    "the and for with from that this which what who whom whose are was were has have had not all any one two three four "
    "following above below about into than then them their there these those other each both also its used using under "
    "over between among of in on to is a an as at by or be it".split()
)
_WORD = re.compile(r"[^\W\d_]{3,}", re.U)


def tokens(text: str) -> set[str]:
    return {w for w in (m.group(0).lower() for m in _WORD.finditer(text)) if w not in _STOP and len(w) >= 4}


@dataclass
class Topic:
    id: str
    code: str
    name: str
    toks: set[str] = field(default_factory=set)

    def __post_init__(self) -> None:
        if not self.toks:
            self.toks = tokens(self.name)


class TopicMapper:
    def __init__(self, topics: list[Topic]) -> None:
        self.topics = [t for t in topics if t.toks]
        df: dict[str, int] = {}
        for t in self.topics:
            for w in t.toks:
                df[w] = df.get(w, 0) + 1
        n = max(1, len(self.topics))
        self.idf = {w: math.log(1 + n / c) for w, c in df.items()}

    def _cover(self, topic: Topic, q: set[str]) -> float:
        total = sum(self.idf[w] for w in topic.toks)
        hit = sum(self.idf[w] for w in topic.toks if w in q)
        return hit / total if total else 0.0

    def map(self, stem: str, options: dict[str, str]) -> tuple[Topic | None, float]:
        q = tokens(stem + " " + " ".join(options.values()))
        if not q or not self.topics:
            return None, 0.0
        scored = sorted(((self._cover(t, q), t) for t in self.topics), key=lambda x: -x[0])
        best_c, best = scored[0]
        second_c = scored[1][0] if len(scored) > 1 else 0.0
        if best_c < MIN_CONFIDENCE or best_c - second_c < MIN_MARGIN:
            return None, round(best_c, 3)
        return best, round(best_c, 3)
