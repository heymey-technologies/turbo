from dataclasses import replace
from pathlib import Path

import pytest

from app.adapters import MIN_CONFIDENCE, adapter_for, discover_source, extract_links
from app.registry import SEED, Source

FIX = Path(__file__).parent / "fixtures"


def src(name: str) -> Source:
    s = next(s for s in SEED if s.name == name)
    # The CTET listing fixture predates the r23 seeds; it starts from the home page.
    return replace(s, seeds=("https://ctet.nic.in/",)) if name == "ctet" else s


class Resp:
    def __init__(self, text: str, status: int = 200):
        self.text, self.status_code, self.ok = text, status, status < 400
        self.headers = {"content-type": "text/html"}


class FakeSession:
    def __init__(self, pages: dict[str, str], refuse: set[str] | None = None, hosts: set[str] | None = None):
        self.pages, self.refuse, self.hosts = pages, refuse or set(), hosts
        self.robots_status: dict[str, str] = {}
        self.robots_skipped: list[str] = []
        self.fetched: list[str] = []

    def allowed(self, url: str) -> bool:
        host = url.split("/")[2]
        self.robots_status.setdefault(host, "allowed")
        if host in self.refuse:
            self.robots_status[host] = "refused_403"
            if url not in self.robots_skipped:
                self.robots_skipped.append(url)
            return False
        return True

    def get(self, url: str, **_kw):
        self.fetched.append(url)
        return Resp(self.pages[url]) if url in self.pages else Resp("", 404)


def test_tnpsc_adapter_keeps_papers_and_keys_and_skips_departmental_and_outside_links():
    s = src("tnpsc")
    html = (FIX / "tnpsc_answerkeys.html").read_text(encoding="utf8")
    pdfs, pages = extract_links(html, "https://www.tnpsc.gov.in/english/answerkeys.aspx", s, adapter_for(s))
    assert [p.url.rsplit("/", 1)[-1] for p in pdfs] == ["07_2025_ccse_iv_final_answer_key.pdf", "07_2026_GR_II_GS_ENGLISH.pdf"]
    assert pages == [] or all(p.startswith("https://www.tnpsc.gov.in/") for p in pages)


def test_generic_adapter_follows_paper_pages_and_ignores_reports():
    s = src("ctet")
    html = (FIX / "generic_listing.html").read_text(encoding="utf8")
    pdfs, pages = extract_links(html, "https://ctet.nic.in/", s, adapter_for(s))
    assert [p.url.rsplit("/", 1)[-1] for p in pdfs] == ["CTET_Paper-I_Jan2024_QP.pdf", "CTET_Paper-I_Jan2024_Answer_Key.pdf"]
    assert pages == ["https://ctet.nic.in/previous-papers.html"]


def test_discover_classifies_with_confidence_and_pages_continue():
    s = src("ctet")
    html = (FIX / "generic_listing.html").read_text(encoding="utf8")
    sess = FakeSession({"https://ctet.nic.in/": html, "https://ctet.nic.in/previous-papers.html": "<html></html>"})
    logs: list[str] = []
    d = discover_source(sess, s, logs.append)
    by = {c.url.rsplit("/", 1)[-1]: c for c in d.candidates}
    qp, key = by["CTET_Paper-I_Jan2024_QP.pdf"], by["CTET_Paper-I_Jan2024_Answer_Key.pdf"]
    assert (qp.exam, qp.kind, qp.year) == ("ctet", "question_paper", 2024)
    assert (key.kind, key.language) == ("answer_key", "en") and key.confidence >= MIN_CONFIDENCE
    assert d.status == "ok" and d.pages == 2 and d.queue == []


def test_page_budget_is_respected_and_can_be_resumed():
    s = src("ctet")
    html = (FIX / "generic_listing.html").read_text(encoding="utf8")
    sess = FakeSession({"https://ctet.nic.in/": html, "https://ctet.nic.in/previous-papers.html": "<html></html>"})
    first = discover_source(sess, s, print, max_pages=1)
    assert first.pages == 1 and first.queue == ["https://ctet.nic.in/previous-papers.html"] and first.candidates
    second = discover_source(sess, s, print, max_pages=5, queue=first.queue, seen=first.seen)
    assert second.pages == 1 and second.queue == [] and sess.fetched.count("https://ctet.nic.in/") == 1


def test_robots_refusal_is_recorded_and_nothing_is_fetched():
    events: list[tuple] = []
    sess = FakeSession({}, refuse={"upsc.gov.in"})
    d = discover_source(sess, src("upsc"), print, lambda k, u, det: events.append((k, u, det)))
    assert d.status == "skipped_by_robots" and sess.fetched == []
    assert events and events[0][0] == "robots_skip" and "refused_403" in events[0][2]


def test_unreachable_pages_give_failed_not_ok():
    d = discover_source(FakeSession({}), src("ctet"), print)
    assert d.status == "failed"


@pytest.mark.parametrize("name", ["ssc", "ibps", "cbse-academic", "kpsc"])
def test_every_source_resolves_to_an_adapter(name):
    assert adapter_for(src(name)) is not None


def test_low_confidence_links_are_logged_not_kept():
    s = src("ibps")  # an HTML source (ssc reads the site's JSON API since r24)
    page = '<a href="https://www.ibps.in/files/notice.pdf">Corrigendum</a><a href="https://www.ibps.in/files/po_prelims_2023_question_paper.pdf">IBPS PO Prelims 2023 question paper</a>'
    events: list[tuple] = []
    d = discover_source(FakeSession({"https://www.ibps.in/": page}), s, print, lambda k, u, det: events.append((k, u)))
    assert [c.exam for c in d.candidates] == ["ibps-po"]
