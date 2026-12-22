"""Every exam in the track catalogue has an official source, or a written reason why it cannot."""

from __future__ import annotations

import re
from pathlib import Path

from app.coverage import COVERAGE, NOT_IN_CATALOGUE, PENDING_TRACKS, PRIORITY, sources_for, table
from app.registry import SEED

ROOT = Path(__file__).resolve().parents[3]
TRACKS = ROOT / "packages" / "db" / "prisma" / "seed" / "tracks.ts"
GEN = ROOT / "tools" / "gen-tracks-sql.mts"  # the first five exams (TNPSC 2, 2A, 4 and SSC CHSL, MTS)


def catalogue_codes() -> set[str]:
    text = TRACKS.read_text(encoding="utf8")
    codes = set(re.findall(r'\bcode: "([a-z0-9-]+)"', text))
    codes |= set(re.findall(r'\bcode: "([a-z0-9-]+)"', GEN.read_text(encoding="utf8")))
    return codes


def test_every_catalogue_exam_is_covered_or_explained():
    codes = catalogue_codes()
    assert len(codes) > 40 and "tnpsc-group-4" in codes and "ca-final" in codes
    missing = sorted(codes - set(COVERAGE))
    assert missing == [], f"add these exams to app/coverage.py: {missing}"
    stale = sorted(set(COVERAGE) - codes - set(PENDING_TRACKS))
    assert stale == [], f"not in the track seed any more: {stale}"


def test_sources_exist_and_reasons_are_written():
    names = {s.name for s in SEED}
    enabled = {s.name for s in SEED if s.enabled}
    for code, c in {**COVERAGE, **NOT_IN_CATALOGUE}.items():
        assert c.status in {"specific", "partial", "manual", "off", "none"}, code
        assert set(c.sources) <= names, (code, set(c.sources) - names)
        if c.status == "none":
            assert not c.sources and len(c.note) > 20, code
        if c.status in {"specific", "partial", "manual"}:
            assert c.sources and set(c.sources) <= enabled, code
        if c.status in {"partial", "manual"}:
            assert len(c.note) > 10, code  # say why
        if c.status == "off":
            assert not set(c.sources) & enabled and c.note, code


def test_priority_exams_have_specific_adapters():
    for code in PRIORITY:
        c = COVERAGE[code]
        # TRB PG, BT and Poly rows do not name the post on trb.tn.gov.in, so Ops assigns them.
        assert c.status == "specific" or code in {"tn-trb-pg", "tn-trb-bt", "tn-trb-poly"}, code


def test_sources_for_and_table():
    assert sources_for("tnpsc-group-4") == ("tnpsc",)
    assert sources_for("acca") == ()  # off
    assert sources_for("placements") == ()
    assert sources_for("unknown") == ()
    rows = table()
    assert rows[0][0] in PRIORITY and len(rows) == len(COVERAGE) + len(NOT_IN_CATALOGUE)
    assert NOT_IN_CATALOGUE == {}  # every exam an adapter emits is a track (r24)
