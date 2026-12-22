"""Tamil and English versions of a paper, and exam suggestions for rows the crawler could not place."""

from app.assign import UNPLACED, suggest, suggestions
from app.bilingual import file_language, pair_files, pair_name, pair_questions, script_of


def f(id_, title, url, lang=None, exam="tn-trb-pg", year=2024, kind="question_paper"):
    return {"id": id_, "title": title, "sourceUrl": url, "language": lang, "examCode": exam, "year": year, "kind": kind}


def test_script_and_file_language():
    assert script_of("தமிழ்நாட்டின் தலைநகரம் எது?") == "ta"
    assert script_of("Which is the capital? (தலைநகரம்)") == "en"
    assert file_language("PG Assistant Tamil", "x.pdf") == "ta"
    assert file_language("", "https://trb.tn.gov.in/a/pg_2024_EM.pdf") == "en"
    assert file_language("Paper", "x.pdf", "இது ஒரு வினா") == "ta"
    assert file_language("Paper", "x.pdf") is None


def test_language_versions_share_a_pair_name():
    assert pair_name("PG Assistant Chemistry 2024 Tamil", "pg_chem_2024_tm.pdf") == pair_name("PG Assistant Chemistry 2024 English", "pg_chem_2024_em.pdf")


def test_files_pair_once_by_exam_year_kind_and_name():
    files = [
        f("e1", "PG Assistant Chemistry 2024 English", "https://trb.tn.gov.in/chem_em.pdf"),
        f("t1", "PG Assistant Chemistry 2024 Tamil", "https://trb.tn.gov.in/chem_tm.pdf"),
        f("e2", "PG Assistant Physics 2024 English", "https://trb.tn.gov.in/phy_em.pdf"),
        f("t2", "PG Assistant Physics 2024 Tamil", "https://trb.tn.gov.in/phy_tm.pdf", year=2023),  # other year: no pair
        f("t3", "PG Assistant Chemistry 2024 Tamil", "https://trb.tn.gov.in/chem_tm.pdf", kind="answer_key"),
    ]
    pairs = pair_files(files)
    assert [(p.english["id"], p.tamil["id"]) for p in pairs] == [("e1", "t1")]


def test_a_tie_between_two_tamil_files_pairs_nothing():
    files = [
        f("e1", "PG Chemistry 2024 English", "a_em.pdf"),
        f("t1", "PG Chemistry 2024 Tamil", "a_tm.pdf"),
        f("t2", "PG Chemistry 2024 Tamil", "a_tm.pdf"),
    ]
    assert pair_files(files) == []


def test_questions_pair_by_number_when_options_match():
    en = [
        {"id": "d1", "number": 1, "stem": "Capital of Tamil Nadu?", "options": {"A": "Chennai", "B": "Madurai"}},
        {"id": "d2", "number": 2, "stem": "Longest river?", "options": {"A": "x", "B": "y", "C": "z"}},
        {"id": "d3", "number": 3, "stem": "Third?", "options": {"A": "x", "B": "y"}},
    ]
    ta = [
        {"number": 1, "stem": "தமிழ்நாட்டின் தலைநகரம் எது?", "options": {"A": "சென்னை", "B": "மதுரை"}},
        {"number": 2, "stem": "நீளமான ஆறு எது?", "options": {"A": "x", "B": "y"}},
    ]
    pairs, skipped = pair_questions(en, ta)
    assert [(p.number, p.english_id) for p in pairs] == [(1, "d1")]
    assert pairs[0].tamil_options["A"] == "சென்னை"
    assert skipped == ["2:options_differ", "3:no_tamil_question", "counts:3:2"]


def test_english_text_in_the_tamil_file_is_not_paired():
    en = [{"id": "d1", "number": 1, "stem": "Q?", "options": {"A": "a", "B": "b"}}]
    ta = [{"number": 1, "stem": "Q in English again?", "options": {"A": "a", "B": "b"}}]
    assert pair_questions(en, ta)[1] == ["1:not_tamil_text"]


def test_exam_suggestions_from_post_names():
    assert suggest("Combined Civil Services Examination - IV (Group IV Services)") == ("tnpsc-group-4", 0.9)
    assert suggest("Gr. II A Main") == ("tnpsc-group-2a", 0.9)
    assert suggest("Group I Preliminary") == ("tnpsc-group-1", 0.9)
    assert suggest("Combined Technical Services Examination (Non-Interview)")[0] == "tnpsc-ctse"
    assert suggest("Direct Recruitment of Post Graduate Assistants 2023")[0] == "tn-trb-pg"
    assert suggest("Assistant Professor in Government Arts Colleges")[0] == "trb-ap"
    assert suggest("Annual report") is None
    rows = suggestions([{"url": "u", "title": "Graduate Assistant", "linkText": "", "examCode": "trb-tn-other"}])
    assert rows[0]["suggested"] == "tn-trb-bt" and rows[0]["examCode"] in UNPLACED


class _R:
    def __init__(self, body: bytes, status: int = 200):
        self.ok, self.status_code, self.body = status < 400, status, body

    def iter_content(self, n):
        yield self.body


def test_human_fetch_uses_a_browser_agent_and_only_official_hosts():
    from app.jobs import BROWSER_UA, human_fetch

    seen = {}

    def get(url, headers, **_kw):
        seen["ua"] = headers["User-Agent"]
        return _R(b"%PDF-1.7 x")

    hosts = frozenset({"upsc.gov.in"})
    assert human_fetch("https://upsc.gov.in/a.pdf", hosts, 100, get) == (b"%PDF-1.7 x", "")
    assert seen["ua"] == BROWSER_UA
    assert human_fetch("https://evil.example/a.pdf", hosts, 100, get)[1] == "robots_or_host_not_allowed"
    assert human_fetch("http://upsc.gov.in/a.pdf", hosts, 100, get)[1] == "robots_or_host_not_allowed"
    assert human_fetch("https://upsc.gov.in/a.pdf", hosts, 3, get)[1] == "too_large"
    assert human_fetch("https://upsc.gov.in/a.pdf", hosts, 100, lambda *a, **k: _R(b"<html>"))[1] == "not_pdf"
    assert human_fetch("https://upsc.gov.in/a.pdf", hosts, 100, lambda *a, **k: _R(b"", 403))[1] == "http_403"
