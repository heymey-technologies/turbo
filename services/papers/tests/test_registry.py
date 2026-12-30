import re
from pathlib import Path

from app.registry import SEED, rules_exam, seed_sql

SQL_DIR = Path(__file__).resolve().parents[3] / "infra" / "supabase" / "sql"
SQL = SQL_DIR / "020_seed_paper_sources.sql"
# CLAUDE.md section 6: coaching sites, apps, YouTube, Telegram and paid books are never sources.
FORBIDDEN = re.compile(r"byju|unacademy|testbook|adda247|gradeup|oliveboard|vedantu|toppr|youtube|youtu\.be|t\.me|telegram|drive\.google|pdfdrive|scribd|examveda|jagran|careers360|embibe", re.I)


def test_seed_is_official_only_and_every_url_is_https():
    for s in SEED:
        for url in s.seeds:
            assert url.startswith("https://"), url
            assert not FORBIDDEN.search(url), url
        assert not FORBIDDEN.search(" ".join(s.hosts))
        assert s.crawl_every_hours >= 6 and 1 <= s.max_pages <= 400


def test_every_catalogue_exam_family_has_a_source():
    covered = {s.exam for s in SEED if s.exam} | {code for s in SEED for _p, code in s.exam_rules}
    for code in ["sbi-po", "rbi-grade-b", "rrb-ntpc", "upsc-cse", "nda", "cds", "jee", "neet-ug", "cuet-ug", "clat", "gate", "cat",
                 "ctet", "judicial-services", "ca-final", "cs-executive", "cma-foundation", "ugc-net", "kpsc-kas", "mpsc-rajyaseva"]:
        assert code in covered or any(code.startswith(c) for c in covered), code
    # tnpsc, ssc and ibps pick the exam in guess_exam, so they have no fixed code here.
    assert {"tnpsc", "ssc", "ibps"} <= {s.name for s in SEED}


def test_study_abroad_and_acca_are_off_until_the_lawyer_says_so():
    off = {s.name for s in SEED if not s.enabled}
    assert {"ets", "ielts", "gmac", "acca"} <= off
    assert all(s.enabled for s in SEED if s.name in {"tnpsc", "ssc", "ibps", "upsc"})


def test_exam_rules():
    cbse = next(s for s in SEED if s.name == "cbse-academic")
    assert rules_exam("Class XII Physics question paper 2024", cbse.exam_rules) == "school-12-science"
    assert rules_exam("Class X Social Science", cbse.exam_rules) == "school-board-10"
    rrb = next(s for s in SEED if s.name == "rrb")
    assert rules_exam("RRB NTPC CBT 1 paper", rrb.exam_rules) == "rrb-ntpc"


def test_sql_seed_matches_the_registry():
    text = SQL.read_text(encoding="utf8")
    block = text.split("-- BEGIN SEED", 1)[1].split("-- END SEED", 1)[0]
    assert seed_sql().strip() in block, "run `python -m app.cli seed-sql` and paste it between the SEED markers in 020_seed_paper_sources.sql"


def test_sql_is_idempotent_text():
    text = (SQL_DIR / "010_papers_pipeline.sql").read_text(encoding="utf8")
    assert text.count("CREATE TABLE") == text.count("CREATE TABLE IF NOT EXISTS")
    assert "DROP TABLE" not in text.upper()
    cron = (SQL_DIR / "013_jobs_cron.sql").read_text(encoding="utf8")
    assert "cron.schedule('papersvc-" not in cron  # no timed calls to a hosted papers service (D-2026-12-29-04)
    assert "OR jobname LIKE 'papersvc-%'" in cron  # and old ones are removed
