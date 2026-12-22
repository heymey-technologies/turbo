"""r24 adapters and exam rules, on excerpts in the shape of the live pages read on 2026-12-02."""

from pathlib import Path

from app.adapters import adapter_for, extract_links
from app.crawler import PaperLink, describe
from app.registry import SEED, Source

FIX = Path(__file__).parent / "fixtures"


def src(name: str) -> Source:
    return next(s for s in SEED if s.name == name)


def test_icmai_keeps_cma_papers_with_level_and_term_and_skips_cat():
    s = src("icmai")
    a = adapter_for(s)
    page = "https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId=1"
    pdfs, pages = extract_links((FIX / "icmai_qp_list.html").read_text(encoding="utf8"), page, s, a)
    got = [a.classify(s, p) for p in pdfs]
    assert len(got) == 3 and [c.exam for c in got] == ["cma-foundation", "cma-inter", "cma-final"] and {c.kind for c in got} == {"question_paper"}
    assert got[0].title.startswith("CMA Foundation") and got[1].title.startswith("CMA Intermediate") and got[2].title.startswith("CMA Final")
    assert got[2].year == 2025 and got[0].year == 2026
    assert pages == ["https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId=3"]


def test_rpsc_rows_read_from_divs_and_only_ras_is_kept():
    s = src("rpsc")
    a = adapter_for(s)
    page = "https://rpsc.rajasthan.gov.in/viewcommon?Slice=QP"
    pdfs, _ = extract_links((FIX / "rpsc_qp.html").read_text(encoding="utf8"), page, s, a)
    got = [a.classify(s, p) for p in pdfs]
    assert [c.exam for c in got] == ["rpsc-other", "rpsc-ras"]
    assert got[1].year == 2024 and got[1].url.endswith("000000000001.pdf")


def _exam(source: str, text: str) -> str:
    return describe(PaperLink(url=f"https://x/{source}.pdf", page="", text=text, source=source))["exam"]


def test_state_psc_rules_keep_civil_services_only():
    assert _exam("uppsc", "COMBINED STATE / UPPER SUBORDINATE SERVICES (PRE) EXAMINATION 2024 GS PAPER I") == "uppsc-pcs"
    assert _exam("uppsc", "ASSISTANT PROSECUTION OFFICER EXAMINATION (MAINS) 2025") == "uppsc-other"
    assert _exam("keralapsc", "Lower Division Clerk - Revenue 2025 question paper") == "kerala-psc-kas"
    assert _exam("keralapsc", "Junior Assistant - Kerala State Backward Classes Development") == "keralapsc-other"
    assert _exam("bpsc", "70th Combined Competitive Examination (Pre) question booklet") == "bpsc-cce"
    assert _exam("tspsc", "Group-I Services Preliminary Final Key") == "tgpsc-group-1"
    assert _exam("upsc", "Civil Services (Preliminary) 2024 CSAT Paper II") == "upsc-cse"


def test_nta_net_links_as_seen_live():
    """ugcnet.nta.ac.in and csirnet.nta.ac.in (live 2026-12-02): UGC keys file under ugc-net, CSIR keys under csir-net."""
    for source, url, text, kind, exam in (
        ("ugcnet", "https://ugcnet.nta.ac.in/images/UGC_JUNE_2025_FINALKEY/046.pdf", "Adult Education/ Continuing Education (046)", "final_key", "ugc-net"),
        ("csirnet", "https://csirnet.nta.ac.in/images/FINAL_KEY_CSIR_JUNE_2025.pdf", "CSIR JUNE 2025 : FINAL ANSWER KEY", "final_key", "csir-net"),
    ):
        d = describe(PaperLink(url=url, page=f"https://{source}.nta.ac.in/", text=text, source=source))
        assert d["exam"] == exam and d["kind"] == kind and d["year"] == 2025
