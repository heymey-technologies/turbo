"""Source registry: which official sites we read, for which exams (r22).

This list is the seed for the `PaperSource` table (infra/supabase/sql/020_seed_paper_sources.sql). The table is the live
registry: staff can switch a source off, change its schedule or add seed URLs there, and the crawler reads it first.
When the database is not configured (local runs, tests) the crawler falls back to this list.

Allowed sources only (CLAUDE.md section 6): exam bodies' own sites, government textbook and board portals, official
government sources. No coaching sites, apps, YouTube, Telegram or paid books. Seed URLs are starting points: robots.txt
is read before every host, and a page that no longer exists is recorded as a failure, not guessed around.
Priority sources (r23: ICAI, ICSI, TNPSC, UPSC, CTET, TN TRB) have site-specific adapters in adapters.py.
Sources whose terms usually forbid copying (study-abroad test makers, ACCA) are seeded OFF until the founder's lawyer
has confirmed what may be stored.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from urllib.parse import urlparse


@dataclass(frozen=True)
class Source:
    """One exam body's official website.

    `exam` names the exam when the site serves one exam only. `exam_rules` are (regex, exam code) pairs tried on the
    link text, listing row and file name, in order. `adapter` picks a per-source adapter in adapters.py; "generic" is
    link discovery plus heuristics.
    """

    name: str
    hosts: frozenset
    seeds: tuple
    exam: str | None = None
    max_pages: int = 60
    exam_rules: tuple = ()
    adapter: str = "generic"
    enabled: bool = True
    crawl_every_hours: int = 24
    body: str = ""
    notes: str = ""


def _hosts(*urls: str) -> frozenset:
    out: set[str] = set()
    for u in urls:
        h = urlparse(u).netloc.lower()
        out.add(h)
        out.add(h[4:] if h.startswith("www.") else "www." + h)
    return frozenset(out)


def _src(name: str, seeds: tuple, **kw) -> Source:
    extra = tuple(kw.pop("extra_hosts", ()))
    return Source(name=name, hosts=_hosts(*seeds, *(f"https://{h}/" for h in extra)), seeds=seeds, **kw)


_SCHOOL_RULES = (
    (r"physics|chemistry|biology|mathematics|maths|computer science|botany|zoology", "school-12-science"),
    (r"accountancy|business studies|economics|commerce", "school-12-commerce"),
    (r"history|political science|geography|sociology|psychology", "school-12-arts"),
    (r"\bclass[\s-]*(x|10)\b|\b(x|10)(th)?\s*(std|standard|class)\b|sslc|secondary", "school-board-10"),
    (r"\bclass[\s-]*(viii|8|vii|7|vi|6)\b", "school-middle"),
)

SEED: tuple[Source, ...] = (
    # Existing, tested adapters.
    _src(
        "tnpsc",
        ("https://www.tnpsc.gov.in/English/previous-questions.html", "https://www.tnpsc.gov.in/english/answerkeys.aspx"),
        max_pages=200,
        adapter="tnpsc",
        body="Tamil Nadu Public Service Commission",
    ),
    _src("ssc", ("https://ssc.gov.in/",), adapter="ssc", body="Staff Selection Commission"),
    _src("ibps", ("https://www.ibps.in/",), adapter="ibps", body="IBPS"),
    _src(
        "ctet",
        ("https://ctet.nic.in/previous-year-final-answer-key/", "https://ctet.nic.in/archive/"),
        exam="ctet",
        adapter="ctet",
        body="CBSE",
        extra_hosts=("cdnbbsr.s3waas.gov.in",),
    ),
    _src("ugcnet", ("https://ugcnet.nta.ac.in/",), exam="ugc-net", body="NTA"),
    _src("csirnet", ("https://csirnet.nta.ac.in/",), exam="csir-net", body="NTA"),
    _src("cuet", ("https://cuet.nta.nic.in/",), exam="cuet-ug", body="NTA"),
    _src(
        "icai",
        (
            "https://www.icai.org/post/question-papers",
            "https://boslive.icai.org/education_content.php?p=Suggested%20Answers",
            "https://boslive.icai.org/education_content.php?p=Question%20Papers%20New%20Scheme",
            "https://boslive.icai.org/education_content.php?p=Mock%20Test%20Papers",
            "https://boslive.icai.org/education_content_rtp.php?c=Foundation",
            "https://boslive.icai.org/education_content_rtp.php?c=Intermediate",
            "https://boslive.icai.org/education_content_rtp.php?c=Final",
        ),
        exam="ca",
        adapter="icai",
        max_pages=150,
        body="ICAI",
        notes="BoS has no JSON API: course and term are query strings (education_content_rtp.php?c=Final, then _list.php?c=..&content_year=..), read as HTML tables. Suggested answers are icai.org posts; PDFs on resource.cdn.icai.org.",
        extra_hosts=("resource.cdn.icai.org",),
    ),
    # Entrance exams.
    _src("jee-main", ("https://jeemain.nta.nic.in/",), exam="jee", body="NTA"),
    _src("jee-advanced", ("https://jeeadv.ac.in/",), exam="jee", body="IITs", notes="Past papers page is published yearly."),
    _src("neet-ug", ("https://neet.nta.nic.in/",), exam="neet-ug", body="NTA", notes="NTA hosts often refuse bots."),
    _src("clat", ("https://consortiumofnlus.ac.in/",), exam="clat", body="Consortium of NLUs"),
    _src("gate", ("https://gate2026.iitg.ac.in/",), exam="gate", body="IISc and IITs", notes="Site moves each year; update the seed."),
    _src("cat", ("https://iimcat.ac.in/",), exam="cat", body="IIMs", notes="IIMs publish sample questions, rarely full papers."),
    # Government exams.
    _src(
        "upsc",
        ("https://upsc.gov.in/examinations/previous-question-papers", "https://upsc.gov.in/examinations/answer-keys"),
        adapter="upsc",
        body="UPSC",
        notes="Often refuses bots (403 on robots.txt); recorded as skipped, Ops adds papers by hand.",
        exam_rules=(
            (r"national defence academy|\bnda\b|naval academy", "nda"),
            (r"combined defence|\bcds\b", "cds"),
            (r"civil services|\bcse\b|prelim", "upsc-cse"),
        ),
    ),
    _src(
        "upsc-wayback",
        ("https://web.archive.org/cdx/search/cdx?url=upsc.gov.in/sites/default/files/&matchType=prefix&filter=statuscode:200"
         "&filter=mimetype:application/pdf&collapse=urlkey&fl=original,timestamp,length,digest&limit=50000",),
        adapter="wayback",
        max_pages=1,
        crawl_every_hours=168,
        body="UPSC (official files, read from Internet Archive copies of upsc.gov.in)",
        notes="upsc.gov.in refuses crawlers (403). The Wayback Machine's copies of its own PDFs are used instead; the official URL is kept as the source.",
        extra_hosts=("upsc.gov.in",),
    ),
    _src("afcat", ("https://afcat.cdac.in/",), exam="afcat", body="Indian Air Force"),
    _src("sbi", ("https://bank.sbi/web/careers", "https://sbi.co.in/web/careers"), body="State Bank of India",
         exam_rules=((r"clerk|junior associate", "sbi-clerk"), (r"probationary|\bpo\b", "sbi-po"))),
    _src("rbi", ("https://opportunities.rbi.org.in/Scripts/Recruitments.aspx",), body="Reserve Bank of India",
         exam_rules=((r"grade\s*['\"]?b|officers? in grade", "rbi-grade-b"), (r"assistant", "rbi-assistant"))),
    _src(
        "rrb",
        ("https://www.rrbcdg.gov.in/", "https://www.rrbchennai.gov.in/", "https://indianrailways.gov.in/"),
        body="Railway Recruitment Boards",
        exam_rules=(
            (r"ntpc|non[\s-]*technical", "rrb-ntpc"),
            (r"group[\s-]*d|level[\s-]*1", "rrb-group-d"),
            (r"\balp\b|assistant loco|technician", "rrb-alp"),
        ),
    ),
    _src(
        "trb-tn",
        (
            "https://www.trb.tn.gov.in/answer-keys.php?language=LG-1&status=Active",
            "https://www.trb.tn.gov.in/tntet.php?language=LG-1&status=Active",
            "https://www.trb.tn.gov.in/model-paper.php?language=LG-1&status=Active",
        ),
        exam="trb-tn-other",
        adapter="trb-tn",
        body="Teachers Recruitment Board, Tamil Nadu",
        notes="Answer-key table: exam carried across rows of one notification number; TN TET lives here too.",
    ),
    _src("madras-hc", ("https://www.mhc.tn.gov.in/",), exam="judicial-services", body="Madras High Court"),
    # State public service commissions. Codes follow the body name; tracks for them are added in Desk Tracks.
    _src("kpsc", ("https://kpsc.kar.nic.in/",), exam="kpsc-kas", body="Karnataka PSC"),
    _src("mpsc", ("https://mpsc.gov.in/",), exam="mpsc-rajyaseva", body="Maharashtra PSC"),
    # State PSCs (r24, live-checked 2026-12-02). Only the state civil-service exams that have a track are kept; other
    # posts fall to "<source>-other" and are skipped unless PAPERS_INCLUDE_OTHER is on.
    _src(
        "keralapsc",
        ("https://www.keralapsc.gov.in/index.php/answerkey_omrexams", "https://www.keralapsc.gov.in/previous-question-papers"),
        body="Kerala PSC",
        exam_rules=((r"kerala administrative|\bkas\b|\bldc\b|lower division|clerk", "kerala-psc-kas"),),
    ),
    _src(
        "tspsc",
        ("https://www.tgpsc.gov.in/",),
        body="Telangana PSC (TGPSC)",
        extra_hosts=("websitenew.tgpsc.gov.in",),
        notes="Renamed TGPSC. Keys are served through downloadresponcesheet?accessId=... links, not PDF addresses, so the generic crawler finds none; Ops adds Group 1 and 2 papers by hand.",
        exam_rules=((r"group[\s-]*(i|1)\b", "tgpsc-group-1"),),
    ),
    _src("appsc", ("https://psc.ap.gov.in/",), exam="appsc-group-1", body="Andhra Pradesh PSC"),
    _src(
        "uppsc",
        ("https://uppsc.up.nic.in/OuterPages/PreQuesPapers.aspx?ID=PrevQues",),
        body="Uttar Pradesh PSC",
        exam_rules=((r"combined state|upper subordinate|\bpcs\b|\bp\.c\.s\b", "uppsc-pcs"),),
    ),
    _src(
        "bpsc",
        ("https://bpsc.bihar.gov.in/question-booklets/",),
        body="Bihar PSC",
        notes="Moved from bpsc.bih.nic.in (unreachable on 2026-12-02) to bpsc.bihar.gov.in.",
        exam_rules=((r"combined competitive|\bcce\b|\bcombined \d+(st|nd|rd|th)\b", "bpsc-cce"),),
    ),
    _src(
        "rpsc",
        ("https://rpsc.rajasthan.gov.in/viewcommon?Slice=QP", "https://rpsc.rajasthan.gov.in/viewcommon?Slice=AK"),
        body="Rajasthan PSC",
        adapter="rpsc",
        exam_rules=((r"\bras\b|r\.a\.s|state and subordinate|raj\.? state", "rpsc-ras"),),
    ),
    _src("gpsc", ("https://gpsc.gujarat.gov.in/",), exam="gpsc", body="Gujarat PSC"),
    _src("mppsc", ("https://mppsc.mp.gov.in/",), exam="mppsc-sse", body="Madhya Pradesh PSC"),
    _src("wbpsc", ("https://wbpsc.gov.in/",), exam="wbpsc-wbcs", body="West Bengal PSC"),
    _src("hpsc", ("https://hpsc.gov.in/",), exam="hpsc", body="Haryana PSC"),
    _src("ppsc", ("https://ppsc.gov.in/",), exam="ppsc", body="Punjab PSC"),
    _src("opsc", ("https://www.opsc.gov.in/",), exam="opsc", body="Odisha PSC"),
    _src("jpsc", ("https://www.jpsc.gov.in/",), exam="jpsc", body="Jharkhand PSC"),
    # Professional exams.
    _src(
        "icsi",
        ("https://www.icsi.edu/examination/previous-sessions-qps",),
        exam="cs",
        adapter="icsi",
        body="ICSI",
        notes="Single-page app; papers come from the site's own JSON (/api/question-papers/). PDFs on icsis3-console.icsi.edu:9002.",
        extra_hosts=("icsis3-console.icsi.edu:9002",),
    ),
    _src(
        "icmai",
        tuple(f"https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId={i}" for i in range(1, 7)),
        exam="cma-foundation",
        adapter="icmai",
        body="ICMAI",
        notes="Question papers per term and syllabus (menuId 1-6); PDFs on cdn.icmai.in.",
        extra_hosts=("cdn.icmai.in",),
    ),
    _src("natboard", ("https://natboard.edu.in/",), exam="neet-pg", body="NBEMS"),
    _src("aiims", ("https://aiimsexams.ac.in/",), exam="neet-pg", body="AIIMS"),
    # School boards.
    _src(
        "cbse-academic",
        ("https://cbseacademic.nic.in/",),
        exam_rules=_SCHOOL_RULES,
        body="CBSE",
        notes="Previous-year papers and marking schemes.",
        extra_hosts=("www.cbse.gov.in", "cbse.gov.in"),
    ),
    _src("dge-tn", ("https://dge.tn.gov.in/",), exam_rules=_SCHOOL_RULES, body="Directorate of Government Examinations, Tamil Nadu"),
    # Study abroad and global bodies: seeded OFF until the lawyer confirms what official sample papers may be kept.
    _src("ets", ("https://www.ets.org/",), exam="ielts", enabled=False, body="ETS", notes="GRE and TOEFL official samples; off until terms reviewed."),
    _src("ielts", ("https://ielts.org/",), exam="ielts", enabled=False, body="IELTS owners", notes="Off until terms reviewed."),
    _src("gmac", ("https://www.mba.com/",), exam="ielts", enabled=False, body="GMAC", notes="Off until terms reviewed."),
    _src("acca", ("https://www.accaglobal.com/",), exam="acca", enabled=False, body="ACCA", notes="Off until terms reviewed."),
)

assert len({s.name for s in SEED}) == len(SEED), "duplicate source name"


def compile_rules(rules) -> list[tuple[re.Pattern, str]]:
    return [(re.compile(p, re.I), code) for p, code in rules]


def rules_exam(text: str, rules) -> str | None:
    """First exam code whose pattern matches `text`, or None."""
    for rx, code in compile_rules(rules):
        if rx.search(text):
            return code
    return None


def seed_sql() -> str:
    """The INSERT statements for 020_seed_paper_sources.sql, generated so the SQL file never drifts from this list."""
    import json

    def q(v: str) -> str:
        return "'" + v.replace("'", "''") + "'"

    def arr(items) -> str:
        return "ARRAY[" + ", ".join(q(i) for i in items) + "]::text[]" if items else "ARRAY[]::text[]"

    rows = []
    for s in SEED:
        cfg = {"exam": s.exam, "adapter": s.adapter, "examRules": [list(r) for r in s.exam_rules]}
        rows.append(
            f"  ({q(s.name)}, {q(s.body or s.name)}, {arr(s.seeds)}, {arr(sorted(s.hosts))}, {q(s.adapter)}, "
            f"{q(json.dumps(cfg, sort_keys=True))}::jsonb, {s.max_pages}, {s.crawl_every_hours}, "
            f"{'true' if s.enabled else 'false'}, {q(s.notes)})"
        )
    return (
        'INSERT INTO "PaperSource" ("id", "body", "seedUrls", "hosts", "adapter", "config", "maxPages", '
        '"crawlEveryHours", "enabled", "notes") VALUES\n'
        + ",\n".join(rows)
        + "\nON CONFLICT (\"id\") DO UPDATE SET "
        '"body" = EXCLUDED."body", "hosts" = EXCLUDED."hosts", "adapter" = EXCLUDED."adapter", '
        '"config" = EXCLUDED."config";\n'
    )
