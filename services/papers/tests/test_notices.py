from app.crawler import SOURCES
from app.notices import classify, notices_from_html, parse_dates

SSC = next(s for s in SOURCES if s.name == "ssc")

HTML = """
<table>
<tr><td>1</td><td><a href="/docs/cgl_2026_notice.pdf">Notice of Combined Graduate Level Examination, 2026</a></td><td>Exam: 12/03/2026 to 20 March 2026</td></tr>
<tr><td><a href="/syllabus/cgl.pdf">Syllabus and scheme of examination CGL</a></td></tr>
<tr><td><a href="https://coaching.example.com/notice.pdf">Notice from a coaching site</a></td></tr>
<tr><td><a href="/about">About us</a></td></tr>
<tr><td><a href="/cal.html">Exam calendar 2026-27</a></td></tr>
</table>
"""


def test_parse_dates_day_first_and_valid_only():
    assert parse_dates("12/03/2026 and 5th April 2026, 31/02/2026") == ["2026-03-12", "2026-04-05"]
    assert parse_dates("no dates here") == []


def test_classify():
    assert classify("Syllabus for CGL") == "syllabus"
    assert classify("Exam calendar 2026") == "exam_date"
    assert classify("Notice of examination") == "notification"
    assert classify("About us") is None


def test_notices_keep_official_hosts_only():
    found = notices_from_html(HTML, "https://ssc.gov.in/notices", SSC)
    urls = [n.pdf_url or n.source_page for n in found]
    assert "https://ssc.gov.in/docs/cgl_2026_notice.pdf" in urls
    assert not any("coaching" in u for u in urls)
    kinds = {n.kind for n in found}
    assert kinds == {"notification", "syllabus", "exam_date"}
    cgl = next(n for n in found if n.kind == "notification")
    assert cgl.exam_code == "ssc-cgl"
    assert cgl.dates == ["2026-03-12", "2026-03-20"]
    cal = next(n for n in found if n.kind == "exam_date")
    assert cal.pdf_url is None and cal.source_page == "https://ssc.gov.in/cal.html"
