"""Which official source feeds each exam in the track catalogue, or why none can (r24, live-checked 2026-12-02).

`tests/test_coverage.py` reads every exam code from the track seed (packages/db/prisma/seed/tracks.ts plus the first
five in tools/gen-tracks-sql.mts) and fails when an exam is missing here or names a source that is not in the registry.

Statuses (each from one live crawl of the seed pages, at most 4 pages, robots.txt read first, one request per 1.2 s):
  specific  a site-specific adapter or exam rules with fixture tests, and the live crawl found papers or keys
  partial   the adapter exists, but this exam's papers were not found live or it was not run live (the note says which)
  manual    an official source exists but cannot be crawled (refuses robots.txt, unreachable, JavaScript-only or no PDF
            addresses); Ops adds official papers by hand in Desk (Question papers, Add paper)
  off       an official source exists but is seeded off (terms of use need the founder's decision)
  none      no official previous-paper source exists; the note says what to do instead
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class Coverage:
    sources: tuple[str, ...]
    status: str  # specific | partial | manual | off | none
    note: str = ""


PRIORITY = ("ca-foundation", "ca-inter", "ca-final", "cs-foundation", "cs-executive", "cs-professional",
            "tnpsc-group-1", "tnpsc-group-2", "tnpsc-group-2a", "tnpsc-group-4", "upsc-cse", "ctet", "tn-tet", "tn-trb-pg", "tn-trb-bt", "tn-trb-poly")

_TNPSC = "tnpsc.gov.in, all 181 listing pages read 2026-12-02: Group 1 42 papers + 9 keys (11 years, 2011-2025), Group 2 9 + 4, Group 2A 4 keys, Group 3 2 keys, Group 4 4 papers + 12 keys (10 years, 2011-2025), Group 5A 8 + 1, Group 7 4 keys, Group 8 3 keys."
_TRB = "trb.tn.gov.in, all 6 listing pages read 2026-12-02: TN TET keys 2013-2022 (notification 01/2022 now recognised by its pedagogy paper). PG, BT and Poly rows do not name the post, so they wait in Desk for Ops to assign."
_UNREACHABLE = "did not answer from the test machine on 2026-12-02 (connection failed); retried daily, Ops adds papers by hand meanwhile."
_SSC = "ssc.gov.in JSON API (the page itself is JavaScript): 42 answer-key notices and 1 model paper on 2026-12-02 (CGL 2024, CHSL 2023-24, MTS 2024, GD 2024-26). SSC publishes keys mostly behind candidate login, so few question papers."
_SPA = "the page is built by JavaScript and its HTML holds no paper links; Ops adds papers by hand."

COVERAGE: dict[str, Coverage] = {
    # Priority: CA, CS, TNPSC, UPSC, TET, TRB.
    "ca-foundation": Coverage(("icai",), "specific"),
    "ca-inter": Coverage(("icai",), "specific"),
    "ca-final": Coverage(("icai",), "specific"),
    "cs-foundation": Coverage(("icsi",), "specific", "CSEET papers (8 live)."),
    "cs-executive": Coverage(("icsi",), "specific", "18 live."),
    "cs-professional": Coverage(("icsi",), "specific", "31 live."),
    "tnpsc-group-1": Coverage(("tnpsc",), "specific", _TNPSC),
    "tnpsc-group-1a": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-1b": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-1c": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-2": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-2a": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-3": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-4": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-5a": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-7": Coverage(("tnpsc",), "specific"),
    "tnpsc-group-8": Coverage(("tnpsc",), "specific"),
    "upsc-cse": Coverage(("upsc-wayback",), "specific", "Read from Internet Archive copies of upsc.gov.in (upsc.gov.in itself answers 403, never contacted); each copy must match the archive's SHA-1. CDX of 2026-12-02: 22 prelims and CSAT papers, 434 mains papers, 24 keys. CSAT files under upsc-cse."),
    "ctet": Coverage(("ctet", "trb-tn"), "specific", "ctet.nic.in live: 27 final keys and papers."),
    "tn-tet": Coverage(("trb-tn",), "specific", _TRB),
    "tn-trb-pg": Coverage(("trb-tn",), "partial", _TRB),
    "tn-trb-bt": Coverage(("trb-tn",), "partial", _TRB),
    "tn-trb-poly": Coverage(("trb-tn",), "partial", _TRB),
    # Entrance (not in the r24 live list).
    "nda": Coverage(("upsc-wayback",), "specific", "Read from Internet Archive copies of upsc.gov.in (upsc.gov.in itself answers 403, never contacted); each copy must match the archive's SHA-1. CDX of 2026-12-02: 40 papers, 35 keys."),
    # Government.
    "ssc-cgl": Coverage(("ssc",), "partial", _SSC),
    "ssc-chsl": Coverage(("ssc",), "partial", _SSC),
    "ssc-mts": Coverage(("ssc",), "partial", _SSC),
    "ssc-gd": Coverage(("ssc",), "partial", _SSC),
    "ibps-po": Coverage(("ibps",), "manual", "ibps.in home page lists call letters and scores; no question papers or keys were linked."),
    "ibps-clerk": Coverage(("ibps",), "manual", "As ibps-po."),
    "sbi-po": Coverage(("sbi",), "manual", "SBI careers pages (4 read live) link notifications only, no papers."),
    "rbi-grade-b": Coverage(("rbi",), "manual", "opportunities.rbi.org.in links recruitments only, no papers."),
    "rrb-ntpc": Coverage(("rrb",), "manual", "rrbcdg.gov.in and rrbchennai.gov.in " + _UNREACHABLE),
    "rrb-group-d": Coverage(("rrb",), "manual", "As rrb-ntpc."),
    "rrb-alp": Coverage(("rrb",), "manual", "As rrb-ntpc."),
    "cds": Coverage(("upsc-wayback", "afcat"), "specific", "Read from Internet Archive copies of upsc.gov.in (upsc.gov.in itself answers 403, never contacted); each copy must match the archive's SHA-1. CDX of 2026-12-02: 48 papers, 41 keys. afcat.cdac.in " + _UNREACHABLE),
    "judicial-services": Coverage(("madras-hc",), "manual", "mhc.tn.gov.in " + _UNREACHABLE),
    # State PSCs (r24).
    "kpsc": Coverage(("kpsc",), "manual", "kpsc.kar.nic.in and kpsc.karnataka.gov.in " + _UNREACHABLE),
    "keralapsc": Coverage(("keralapsc",), "specific", "keralapsc.gov.in live: 55 keys on 3 pages; rules keep KAS and LDC (3), other posts are skipped."),
    "appsc": Coverage(("appsc",), "manual", "psc.ap.gov.in home page: " + _SPA),
    "tspsc": Coverage(("tspsc",), "manual", "tgpsc.gov.in serves keys through downloadresponcesheet?accessId= links, not PDF addresses."),
    "mpsc": Coverage(("mpsc",), "manual", "mpsc.gov.in home page held no paper links in its HTML; its papers page was not found from it."),
    "uppsc": Coverage(("uppsc",), "partial", "uppsc.up.nic.in previous-papers page live: 49 files, none PCS on page 1; later pages are ASP.NET postbacks the crawler cannot follow."),
    "bpsc": Coverage(("bpsc",), "manual", "Moved to bpsc.bihar.gov.in; its question-booklets page holds no PDF addresses in HTML."),
    "rpsc": Coverage(("rpsc",), "specific", "rpsc.rajasthan.gov.in live: 275 RAS papers and keys of 2,907 files; other posts are skipped."),
    "wbpsc": Coverage(("wbpsc",), "manual", "wbpsc.gov.in " + _UNREACHABLE),
    "mppsc": Coverage(("mppsc",), "manual", "mppsc.mp.gov.in " + _UNREACHABLE),
    # Professional.
    "ugc-net": Coverage(("ugcnet", "csirnet"), "specific", "Live: 179 UGC NET and 7 CSIR NET keys and papers."),
    # School (under-18 tracks wait for the guardian flow; papers can still be collected as drafts).
    # No official previous papers.
    "tnpsc-ctse": Coverage(("tnpsc",), "specific", "Combined Technical Services papers and keys on tnpsc.gov.in, placed by the crawler's CTSE rule."),
    "afcat": Coverage(("afcat",), "manual", "afcat.cdac.in " + _UNREACHABLE),
    "sbi-clerk": Coverage(("sbi",), "manual", "As sbi-po: SBI careers pages link notifications only, no papers."),
    "rbi-assistant": Coverage(("rbi",), "manual", "As rbi-grade-b: opportunities.rbi.org.in links recruitments only, no papers."),
    "kpsc-kas": Coverage(("kpsc",), "manual", "kpsc.kar.nic.in and kpsc.karnataka.gov.in " + _UNREACHABLE),
    "kerala-psc-kas": Coverage(("keralapsc",), "specific", "keralapsc.gov.in live: 55 keys on 3 pages; rules keep KAS and LDC (3), other posts are skipped."),
    "appsc-group-1": Coverage(("appsc",), "manual", "psc.ap.gov.in home page: " + _SPA),
    "tgpsc-group-1": Coverage(("tspsc",), "manual", "tgpsc.gov.in serves keys through downloadresponcesheet?accessId= links, not PDF addresses."),
    "mpsc-rajyaseva": Coverage(("mpsc",), "manual", "mpsc.gov.in home page held no paper links in its HTML; its papers page was not found from it."),
    "uppsc-pcs": Coverage(("uppsc",), "partial", "uppsc.up.nic.in previous-papers page live: 49 files, none PCS on page 1; later pages are ASP.NET postbacks the crawler cannot follow."),
    "bpsc-cce": Coverage(("bpsc",), "manual", "Moved to bpsc.bihar.gov.in; its question-booklets page holds no PDF addresses in HTML."),
    "rpsc-ras": Coverage(("rpsc",), "specific", "rpsc.rajasthan.gov.in live: 275 RAS papers and keys of 2,907 files; other posts are skipped."),
    "wbpsc-wbcs": Coverage(("wbpsc",), "manual", "wbpsc.gov.in " + _UNREACHABLE),
    "mppsc-sse": Coverage(("mppsc",), "manual", "mppsc.mp.gov.in " + _UNREACHABLE),
    "cma-foundation": Coverage(("icmai",), "specific"),
    "cma-inter": Coverage(("icmai",), "specific"),
    "cma-final": Coverage(("icmai",), "specific"),
    "csir-net": Coverage(("csirnet",), "specific", "csirnet.nta.ac.in live: 7 CSIR NET keys and papers."),
}

# Exam codes adapters emit that are not tracks. CSAT files under upsc-cse since r24.
NOT_IN_CATALOGUE: dict[str, Coverage] = {}

# Exams covered above whose tracks are being added on the r24/exams branch (TNPSC groups 3, 5A, 7, 8, TN TET, TRB,
# state civil services). Their drafts are collected now and wait in Desk until the track exists.
PENDING_TRACKS = ("tnpsc-group-3", "tnpsc-group-5a", "tnpsc-group-7", "tnpsc-group-8", "tn-tet",
                  "kpsc", "keralapsc", "appsc", "tspsc", "mpsc", "uppsc", "bpsc", "rpsc", "wbpsc", "mppsc")


# The exams learners can choose now (D-2026-12-29-03). Keep in step with infra/supabase/sql/run_2026_12_29/24.
OFFERED = ("tnpsc-group-4", "tnpsc-group-2", "tnpsc-group-2a", "tn-tet", "tnpsc-group-1", "ssc-cgl", "rrb-ntpc", "tn-trb-bt",
           "tn-trb-pg", "upsc-cse", "ugc-net")


def sources_for(exam: str) -> tuple[str, ...]:
    c = COVERAGE.get(exam) or NOT_IN_CATALOGUE.get(exam)
    return c.sources if c and c.status != "off" else ()


def table() -> list[tuple[str, str, str, str]]:
    """Rows of (exam, sources, status, note) for the README and the CLI."""
    out = []
    for code, c in sorted({**COVERAGE, **NOT_IN_CATALOGUE}.items(), key=lambda kv: (kv[0] not in PRIORITY, kv[0])):
        out.append((code, ", ".join(c.sources) or "-", c.status, c.note))
    return out
