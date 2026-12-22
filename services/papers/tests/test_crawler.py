from app.crawler import PaperLink, guess_exam, guess_kind, guess_language, guess_year, prioritise


def test_exam():
    assert guess_exam("COMBINED CIVIL SERVICES EXAMINATION - IV IN GROUP IV SERVICES") == "tnpsc-group-4"
    assert guess_exam("CCSE-IV VAO") == "tnpsc-group-4"
    assert guess_exam("07_2026_GR_II_GS_ENGLISH") == "tnpsc-group-2"
    assert guess_exam("Group II A Services") == "tnpsc-group-2a"
    assert guess_exam("COMBINED CIVIL SERVICES EXAMINATION - I IN GROUP - I and IA SERVICES") == "tnpsc-group-1"
    assert guess_exam("COMBINED TECHNICAL SERVICES EXAMINATION IN ITI LEVEL - II") == "tnpsc-ctse"


def test_kind_year_language():
    assert guess_kind("07_2025_CCSE_IV_FINAL_ANSWER_KEY") == "final_key"
    assert guess_kind("General Studies Click here", "https://www.tnpsc.gov.in/english/answerkeys.aspx") == "answer_key"
    assert guess_kind("436-Trade Fitter 06_2026", "https://www.tnpsc.gov.in/English/question_paper_withoutkey.html") == "question_paper"
    assert guess_year("8 03/09/2025 ... 08/04/2026", "13_2025_CTSE_ITI II_FINAL_KEY") == 2025
    assert guess_year("09/01/2025 31 30/01/2024 GROUP-IV 09/06/2024") == 2024
    assert guess_year("16 25/04/2025 GROUP IV 12/07/2025") == 2025
    assert guess_year("no year") is None
    assert guess_language("Tamil and English") == "both"


def test_priority_group4_first():
    links = [
        PaperLink("https://www.tnpsc.gov.in/a/ITI.pdf", "p", "Technical services"),
        PaperLink("https://www.tnpsc.gov.in/a/07_2025_CCSE_IV.pdf", "p", "Group IV services"),
    ]
    assert prioritise(links, include_other=True)[0].url.endswith("CCSE_IV.pdf")


def test_kind_from_file_name_and_page():
    page_keys = "https://www.tnpsc.gov.in/english/answerkeys.aspx"
    assert guess_kind("VIEW", page_keys, "07_2025_CCSE_IV_FINAL_ANSWER_KEY") == "final_key"
    assert guess_kind("x", page_keys, "04_2025_GR_I and 1A FAK") == "final_key"
    assert guess_kind("x", page_keys, "15_2018_CCS-II_QP_230219") == "question_paper"
    assert guess_kind("General Studies", page_keys, "07_2026_GR_II_GS_ENGLISH") == "answer_key"


def test_departmental_and_other_exams_skipped_by_default():
    from app.crawler import SKIP_PATHS

    assert SKIP_PATHS.search("/static_pdf/anskeys/deptl/may2018/133.pdf")
    assert not SKIP_PATHS.search("/document/answerkeyfinalresult/07_2025_ccse_iv_final_answer_key.pdf")
    links = [
        PaperLink("https://www.tnpsc.gov.in/a/ITI.pdf", "p", "Technical services"),
        PaperLink("https://www.tnpsc.gov.in/a/07_2025_CCSE_IV.pdf", "p", "Group IV services"),
    ]
    assert [l.url for l in prioritise(links)] == ["https://www.tnpsc.gov.in/a/07_2025_CCSE_IV.pdf"]
    assert len(prioritise(links, include_other=True)) == 2


def test_other_official_sources():
    from app.crawler import ALLOWED_HOSTS, describe, is_group_exam, source_of

    assert "ssc.gov.in" in ALLOWED_HOSTS and "ctet.nic.in" in ALLOWED_HOSTS
    # Sites that block bots are in the registry; robots.txt (not a hard-coded list) decides at run time and the skip is recorded.
    assert "upsc.gov.in" in ALLOWED_HOSTS and "neet.nta.nic.in" in ALLOWED_HOSTS
    # Sources seeded off (study abroad test makers, ACCA) are never fetched.
    assert "www.ets.org" not in ALLOWED_HOSTS
    assert source_of("https://ssc.gov.in/x.pdf").name == "ssc"
    assert guess_exam("CGL Tier 1 answer key", "ssc") == "ssc-cgl"
    assert guess_exam("Constable GD paper", "ssc") == "ssc-gd"
    assert guess_exam("Selection Post notice", "ssc") == "ssc-other"
    assert not is_group_exam("ssc-other")
    assert guess_exam("anything", "ctet") == "ctet"
    d = describe(PaperLink(url="https://www.ibps.in/qp/po_prelims_2024.pdf", page="https://www.ibps.in/", text="PO question paper", source="ibps"))
    assert d["exam"] == "ibps-po"


def test_tnpsc_r24_groups():
    from app.crawler import guess_exam

    assert guess_exam("Group III A Services 2024 question paper") == "tnpsc-group-3"
    assert guess_exam("CCSE V A 2023") == "tnpsc-group-5a"
    assert guess_exam("Group VII B Services") == "tnpsc-group-7"
    assert guess_exam("Group VIII Services") == "tnpsc-group-8"
    assert guess_exam("Group IV Services") == "tnpsc-group-4"
    assert guess_exam("Group II A Services") == "tnpsc-group-2a"
    assert guess_exam("Group I Services") == "tnpsc-group-1"
