"""Site-specific adapters for the priority exams (r23), tested on excerpts recorded from the live sites on 2026-12-01."""

import json
from pathlib import Path

from app.adapters import IcsiAdapter, adapter_for, discover_source, extract_links
from app.crawler import PaperLink
from app.registry import SEED, Source

FIX = Path(__file__).parent / "fixtures"


def src(name: str) -> Source:
    return next(s for s in SEED if s.name == name)


def html(name: str) -> str:
    return (FIX / name).read_text(encoding="utf8")


class Resp:
    def __init__(self, body, status: int = 200, ctype: str = "text/html"):
        self.status_code, self.ok = status, status < 400
        self._body = body
        self.text = body if isinstance(body, str) else json.dumps(body)
        self.headers = {"content-type": ctype}

    def json(self):
        return self._body if not isinstance(self._body, str) else json.loads(self._body)


class FakeSession:
    def __init__(self, pages: dict):
        self.pages = pages
        self.robots_status: dict[str, str] = {}
        self.robots_skipped: list[str] = []
        self.fetched: list[str] = []

    def allowed(self, url: str) -> bool:
        return True

    def get(self, url: str, **_kw):
        self.fetched.append(url)
        return Resp(self.pages[url]) if url in self.pages else Resp("", 404)


def test_priority_sources_use_their_own_adapters():
    for name in ("tnpsc", "icai", "icsi", "ctet", "trb-tn", "upsc"):
        assert adapter_for(src(name)).name == name


def test_icai_question_papers_keep_cdn_pdfs_and_drop_site_chrome():
    s = src("icai")
    page = "https://www.icai.org/post/question-papers"
    pdfs, pages = extract_links(html("icai_question_papers.html"), page, s, adapter_for(s))
    assert pdfs and all(p.url.startswith("https://resource.cdn.icai.org/") for p in pdfs)
    assert not any("statistics" in p or "tenders" in p for p in pages)


def test_icai_suggested_answers_are_classified_by_level_and_kind():
    s = src("icai")
    page = "https://www.icai.org/post/sugg-ans-fnd-june2024"
    a = adapter_for(s)
    pdfs, _ = extract_links(html("icai_sugg_ans.html"), page, s, a)
    cands = [a.classify(s, p) for p in pdfs]
    assert len(cands) == 2
    assert {(c.exam, c.kind) for c in cands} == {("ca-foundation", "suggested_answer")}
    assert "Accounting" in cands[0].text


def test_icsi_reads_the_sites_own_json_api():
    s = src("icsi")
    sessions = json.loads(html("icsi_sessions.json"))
    one = json.loads(html("icsi_session_october-2026.json"))
    base = IcsiAdapter.LIST
    sess = FakeSession({base: sessions, f"{base}october-2026/": one})
    d = discover_source(sess, s, print, max_pages=2)
    assert d.status == "ok" and d.pages == 2
    assert d.candidates and all(c.url.endswith(".pdf") for c in d.candidates)
    assert {c.exam for c in d.candidates} == {"cs-foundation"} and all(c.year == 2026 for c in d.candidates)
    assert all(c.url.split("/")[2] in s.hosts for c in d.candidates), "the PDF host (with port) must be an allowed host"


def test_ctet_final_keys_live_on_the_s3waas_cdn():
    s = src("ctet")
    page = "https://ctet.nic.in/previous-year-final-answer-key/"
    a = adapter_for(s)
    pdfs, _ = extract_links(html("ctet_final_keys.html"), page, s, a)
    assert pdfs and all("s3waas.gov.in" in p.url for p in pdfs)
    c = a.classify(s, pdfs[0])
    assert (c.exam, c.kind) == ("ctet", "final_key")


def test_trb_rows_carry_the_exam_by_notification_and_skip_results():
    s = src("trb-tn")
    a = adapter_for(s)
    page = "https://www.trb.tn.gov.in/answer-keys.php"
    rows = (
        "<table>"
        "<tr><td>1</td><td>03/ 2017</td><td></td><td>05-11-2013 TNTET Final Key for Paper I</td><td></td><td><a href='admin/pdf/a.pdf'>View</a></td></tr>"
        "<tr><td>2</td><td>03/ 2017</td><td></td><td>Final Key Answers</td><td>Telugu</td><td><a href='admin/pdf/b.pdf'>View</a></td></tr>"
        "<tr><td>3</td><td>04/ 2017</td><td></td><td>PUBLICATION OF EXAMINATION RESULTS 2017</td><td>MOP</td><td><a href='admin/pdf/c.pdf'>View</a></td></tr>"
        "<tr><td>4</td><td>2 /2018</td><td></td><td>4-12-2018 - Tentative Key</td><td>Taxation Law</td><td><a href='admin/pdf/d.pdf'>View</a></td></tr>"
        "<tr><td>5</td><td>Please Select</td><td></td><td>test</td><td>test</td><td><a href='admin/pdf/e.pdf'>View</a></td></tr>"
        "</table>"
    )
    pdfs, _ = extract_links(rows, page, s, a)
    got = {p.url.rsplit("/", 1)[-1]: a.classify(s, p) for p in pdfs}
    assert set(got) == {"a.pdf", "b.pdf", "d.pdf"}
    assert (got["a.pdf"].exam, got["a.pdf"].kind) == ("tn-tet", "final_key")
    assert (got["b.pdf"].exam, got["b.pdf"].kind) == ("tn-tet", "final_key")
    assert (got["d.pdf"].exam, got["d.pdf"].kind) == ("trb-tn-other", "answer_key")


def test_trb_unnamed_file_is_not_a_question_paper():
    """These rows link to answer keys and to lists of candidates' roll numbers and marks. Question papers publish by themselves."""
    s = src("trb-tn")
    a = adapter_for(s)
    page = "https://www.trb.tn.gov.in/tntet.php"

    def kind(text, at=page):
        return a.classify(s, PaperLink(url="https://www.trb.tn.gov.in/admin/pdf/1.pdf", page=at, text=text, source="trb-tn")).kind

    assert kind("[tn-tet] 01/2022 . F.N") == "answer_key"
    assert kind("[tn-tet] 01/2022 Social Science") == "answer_key"
    assert kind("[tn-tet] 01/2022 Question Paper I") == "question_paper"
    assert kind("[tn-trb-pg] 01/2024 Physics", "https://www.trb.tn.gov.in/model-paper.php") == "question_paper"


def test_trb_recorded_table_yields_keys_on_the_trb_host():
    s = src("trb-tn")
    pdfs, _ = extract_links(html("trb_answer_keys.html"), "https://www.trb.tn.gov.in/answer-keys.php", s, adapter_for(s))
    assert pdfs and all(p.url.startswith("https://www.trb.tn.gov.in/admin/pdf/") for p in pdfs)


def test_tnpsc_previous_questions_rows_name_the_group():
    s = src("tnpsc")
    a = adapter_for(s)
    pdfs, _ = extract_links(html("tnpsc_previous_questions.html"), "https://www.tnpsc.gov.in/English/previous-questions.html", s, a)
    exams = {a.classify(s, p).exam for p in pdfs}
    assert pdfs and exams & {"tnpsc-group-1", "tnpsc-group-4"}


def test_upsc_csat_and_keys():
    s = src("upsc")
    a = adapter_for(s)
    page = "https://upsc.gov.in/examinations/answer-keys"
    body = (
        '<a href="https://upsc.gov.in/sites/default/files/AnswerKey-CSP-2024-GS-Paper-I.pdf">Civil Services (Preliminary) 2024 GS Paper I answer key</a>'
        '<a href="https://upsc.gov.in/sites/default/files/QP-CSP-24-CSAT-Paper-II.pdf">Civil Services (Preliminary) 2024 CSAT Paper II</a>'
    )
    pdfs, _ = extract_links(body, page, s, a)
    got = [a.classify(s, p) for p in pdfs]
    assert (got[0].exam, got[0].kind) == ("upsc-cse", "final_key")
    assert (got[1].exam, got[1].kind) == ("upsc-cse", "question_paper")


def test_icai_bos_list_rows_carry_course_term_and_paper_name():
    s = src("icai")
    page = "https://boslive.icai.org/education_content_rtp_list.php?c=Final&content_year=May, 2026"
    a = adapter_for(s)
    pdfs, _ = extract_links(html("icai_bos_rtp_list.html"), page, s, a)
    assert [p.url.rsplit("/", 1)[-1] for p in pdfs] == ["90001bos-final-may2026-p1.pdf", "90002bos-final-may2026-p2.pdf"]
    assert pdfs[0].text == "Final RTP May, 2026 Paper-1 : Financial Reporting"
    c = a.classify(s, pdfs[0])
    assert (c.exam, c.kind, c.year) == ("ca-final", "rtp", 2026)


def test_icai_bos_index_pages_still_use_plain_anchors():
    s = src("icai")
    a = adapter_for(s)
    body = '<a href="/education_content_rtp_list.php?c=Final&content_year=May, 2026">May, 2026</a>'
    pdfs, pages = extract_links(body, "https://boslive.icai.org/education_content_rtp.php?c=Final", s, a)
    assert pdfs == [] and pages and "_list.php" in pages[0]
