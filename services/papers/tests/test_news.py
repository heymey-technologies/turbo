"""The exam news run: offered exams only, recent only, no PDF, a posting date never passed off as an exam date."""

from __future__ import annotations

import json
import os
from datetime import date

import pytest

from app import cli, coverage, news, storage
from app.notices import Notice

TODAY = date(2026, 12, 29)
TRB = "https://www.trb.tn.gov.in/"
TNPSC = "https://www.tnpsc.gov.in/Home.aspx"


def test_exam_names():
    t = "www.tnpsc.gov.in"
    assert news.exam_of("COMBINED CIVIL SERVICES EXAMINATION – IV (GROUP IV SERVICES)", t) == "tnpsc-group-4"
    assert news.exam_of("Group II and IIA Services", t) == "tnpsc-group-2"
    assert news.exam_of("GROUP-II A SERVICES", t) == "tnpsc-group-2a"
    assert news.exam_of("(GROUP I SERVICES)", t) == "tnpsc-group-1"
    assert news.exam_of("Group I-B and I-C Services", t) is None
    assert news.exam_of("Group VA Services", t) is None and news.exam_of("Group III", t) is None
    assert news.exam_of("Selection List for P.G. Assistant - Economics", "www.trb.tn.gov.in") == "tn-trb-pg"
    assert news.exam_of("Combined Hindi Translators Examination, 2026", "ssc.gov.in") is None


def test_every_exam_code_is_offered():
    codes = {code for rules in news.EXAMS.values() for _p, code in rules}
    assert codes == set(coverage.OFFERED) - {"upsc-cse", "rrb-ntpc"}  # those two sites refuse automated reading
    assert all(e in coverage.COVERAGE for e in coverage.OFFERED)


def test_html_page():
    body = """<ul>
      <li><a href="n.php?id=1">23-12-2026 TEACHER ELIGIBILITY TEST OCTOBER - 2026 – RELEASE OF HALLTICKET.</a> 23 Dec</li>
      <li><a href="admin/pdf/Press News.pdf">15-12-2026 TEACHER ELIGIBILITY TEST - exam on 24.01.2027</a></li>
      <li><a href="old.pdf">10-01-2025 TEACHER ELIGIBILITY TEST notification</a></li>
      <li><a href="x.pdf">TEACHER ELIGIBILITY TEST 2024 certificate download</a></li>
      <li><a href="https://coaching.example.com/a.pdf">23-12-2026 TEACHER ELIGIBILITY TEST notes</a></li>
      <li><a href="#">TEACHER ELIGIBILITY TEST 2026 menu entry</a></li></ul>""".encode()
    got = news.from_html(body, TRB, TODAY)
    assert [n.title[:22] for n in got] == ["TEACHER ELIGIBILITY TE"] * 2
    ticket, press = got
    assert ticket.dates == [] and "–" in ticket.title  # the posting date is not reported as a date of the exam
    assert press.dates == ["2027-01-24"] and press.pdf_url == TRB + "admin/pdf/Press%20News.pdf" and press.source_page == TRB


def test_press_releases_sharing_one_address_are_all_kept():
    row = '<li><a href="../english/press_releases.aspx">{} GROUP IV SERVICES dated 20.12.2026</a></li>'
    got = news.from_html((row.format("RESULT OF") + row.format("KEYS OF")).encode(), TNPSC, TODAY)
    assert len(got) == 2 and got[0].source_page == "https://www.tnpsc.gov.in/english/press_releases.aspx"


def test_ssc_records():
    rec = {"headline": "\u200bCombined Graduate Level Examination, 2026 (Tier-II) &amp; schedule", "createdAt": "2026-12-28T12:00:00Z",
           "attachments": [{"path": "uploads\\masterData\\NoticeBoards\\a b.pdf"}]}
    got = news.from_ssc({"data": [rec, {**rec, "createdAt": "2026-01-01T00:00:00Z"}, {**rec, "headline": "MTS 2026"}]}, TODAY)
    assert len(got) == 1 and got[0].dates == [] and got[0].title.startswith("Combined") and "&amp;" not in got[0].title
    assert got[0].pdf_url == "https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/a%20b.pdf"


class Session:
    def __init__(self, _hosts):
        pass

    def allowed(self, _url):
        return False


def test_news_fails_loudly_when_no_site_answers(monkeypatch, capsys):
    monkeypatch.setattr(cli, "PoliteSession", Session)
    assert cli.main(["news"]) == 1
    assert len(json.loads(capsys.readouterr().out)["problems"]) == len(news.PAGES)


def test_news_sends_notices_and_reports_refusals(monkeypatch, capsys):
    sent: list[list[dict]] = []
    monkeypatch.setattr(news, "collect", lambda *_a: ([Notice("notification", "ssc-cgl", "CGL", "https://ssc.gov.in/", None, [])], 4))
    monkeypatch.setattr(storage, "report_notices", lambda items: sent.append(items) or {"created": 1, "refused": ["https://x"]})
    assert cli.main(["news"]) == 0
    out = json.loads(capsys.readouterr().out)
    assert sent[0][0]["examCode"] == "ssc-cgl" and out["new"] == 1 and "refused" in out["problems"][0]


def test_local_run_names_missing_settings(monkeypatch, capsys):
    for name in ("DATABASE_URL", "CLOUDINARY_URL", "HEYMEY_API_URL", "PAPERS_SERVICE_SECRET"):
        monkeypatch.delenv(name, raising=False)
    monkeypatch.setattr(cli, "_load_env", lambda _p: None)
    assert cli.main(["local"]) == 2
    assert "CLOUDINARY_URL" in capsys.readouterr().err


@pytest.mark.parametrize("already,expect", [("shell", "shell"), (None, "one")])
def test_env_file_never_overrides_the_shell(monkeypatch, tmp_path, already, expect):
    f = tmp_path / ".env"
    f.write_text('# note\nHM_TEST="one"\n', encoding="utf-8")
    monkeypatch.setenv("HM_TEST", already or "x")  # registers the restore
    if already is None:
        monkeypatch.delenv("HM_TEST")
    cli._load_env(f)
    assert os.environ["HM_TEST"] == expect
