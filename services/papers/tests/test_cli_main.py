import json

from fastapi import HTTPException

from app import cli, main
from tests.helpers import key_pdf, text_paper

SECRET = "s" * 40


def test_cli_parse_file_prints_questions(tmp_path, capsys):
    pdf, key = tmp_path / "p.pdf", tmp_path / "k.pdf"
    pdf.write_bytes(text_paper())
    key.write_bytes(key_pdf())
    assert cli.main(["parse-file", str(pdf), "--key", str(key), "--no-figures"]) == 0
    out = json.loads(capsys.readouterr().out)
    assert [q["answer"] for q in out["questions"]] == ["B", "A", "A", "B", "C", "A"] and out["confidence"] > 0.8


def test_cli_lists_sources_hosts_and_seed_sql(capsys):
    assert cli.main(["sources"]) == 0
    assert "tnpsc" in capsys.readouterr().out
    assert cli.main(["hosts"]) == 0
    hosts = capsys.readouterr().out.split()
    assert "tnpsc.gov.in" in hosts and "www.ets.org" not in hosts
    assert cli.main(["seed-sql"]) == 0
    assert capsys.readouterr().out.startswith('INSERT INTO "PaperSource"')


def _status(fn, **headers) -> int:
    try:
        fn(**{"x_heymey_jobs_secret": None, "x_heymey_papers_secret": None, **headers})
    except HTTPException as e:
        return e.status_code
    return 200


def test_internal_routes_need_a_secret(monkeypatch):
    monkeypatch.setenv("JOBS_SECRET", SECRET)
    monkeypatch.setenv("PAPERS_SERVICE_SECRET", "p" * 40)
    assert _status(main.tick) == 401
    assert _status(main.tick, x_heymey_jobs_secret="wrong" * 10) == 401
    assert _status(main.pipeline_status) == 401
    assert _status(main.rekey) == 401
    assert _status(main.rekey, x_heymey_jobs_secret="wrong" * 10) == 401
    # A valid secret but no database configured: a clear 503, not a crash.
    for name in ("DATABASE_URL", "CLOUDINARY_URL", "HEYMEY_API_URL"):
        monkeypatch.delenv(name, raising=False)
    assert _status(main.tick, x_heymey_jobs_secret=SECRET) == 503
    assert _status(main.rekey, x_heymey_jobs_secret=SECRET) == 503
    assert _status(main.pipeline_status, x_heymey_papers_secret="p" * 40) == 503


def test_a_short_jobs_secret_is_never_accepted(monkeypatch):
    monkeypatch.setenv("JOBS_SECRET", "short")
    monkeypatch.setenv("PAPERS_SERVICE_SECRET", "p" * 40)
    assert _status(main.tick, x_heymey_jobs_secret="short") == 401


def test_cli_coverage_table(capsys):
    assert cli.main(["coverage", "--markdown"]) == 0
    out = capsys.readouterr().out
    assert out.startswith("| Exam |") and "| tnpsc-group-4 | tnpsc | specific |" in out and "tnpsc-ctse" in out
