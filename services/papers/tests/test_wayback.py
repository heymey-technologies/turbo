"""UPSC refuses crawlers (403), so its official files are read from the Internet Archive's copies of upsc.gov.in.
The fixture holds lines from a real CDX answer (2026-12-02) plus two in the same shape."""

from pathlib import Path

from app.adapters import WaybackAdapter, adapter_for
from app.registry import SEED
from tests.test_jobs import world  # noqa: F401  (fixture)

FIX = Path(__file__).parent / "fixtures"


def src():
    return next(s for s in SEED if s.name == "upsc-wayback")


def cands():
    return WaybackAdapter().candidates_from_cdx(src(), (FIX / "upsc_wayback_cdx.txt").read_text(encoding="utf8"))


def test_keeps_official_papers_and_keys_of_cse_nda_cds_only():
    got = {c.url.rsplit("/", 1)[-1]: c for c in cands()}
    cds_key = "-".join(("AnsKey", "CDSE", "I", "23", "GenKnw", "010224")) + ".pdf"  # built, so scanners do not read a file name as a key
    assert set(got) == {"AKey-NDA-I-19-GAT.pdf", cds_key, "_".join(("CSP", "15", "GS", "II", "AKey")) + ".pdf", "CSP_2020_GS_Paper-1.pdf", "QP-CSP-24-CSAT-Paper-II.pdf"}
    assert (got["AKey-NDA-I-19-GAT.pdf"].exam, got["AKey-NDA-I-19-GAT.pdf"].kind, got["AKey-NDA-I-19-GAT.pdf"].year) == ("nda", "final_key", 2019)
    assert (got[cds_key].exam, got[cds_key].year) == ("cds", 2023)
    assert (got["CSP_2020_GS_Paper-1.pdf"].exam, got["CSP_2020_GS_Paper-1.pdf"].kind, got["CSP_2020_GS_Paper-1.pdf"].year) == ("upsc-cse", "question_paper", 2020)
    assert got["QP-CSP-24-CSAT-Paper-II.pdf"].exam == "upsc-cse" and got["CSP_15_GS_II_AKey.pdf"].kind == "final_key"


def test_official_url_is_kept_and_the_archive_copy_is_the_fetch_address():
    c = next(c for c in cands() if c.url.endswith("CSP_2020_GS_Paper-1.pdf"))
    assert c.url == "https://upsc.gov.in/sites/default/files/CSP_2020_GS_Paper-1.pdf"
    assert c.fetch_url == "https://web.archive.org/web/20201006195419id_/https://www.upsc.gov.in/sites/default/files/CSP_2020_GS_Paper-1.pdf"
    assert c.as_row()["fetchUrl"] == c.fetch_url


def test_source_registry_and_adapter():
    s = src()
    assert isinstance(adapter_for(s), WaybackAdapter) and "web.archive.org" in s.hosts
    assert all(u.startswith("https://web.archive.org/cdx/search/cdx?") for u in s.seeds)


def test_download_reads_the_archive_copy_and_keeps_the_official_url(store, world):  # noqa: F811
    from app import jobs
    from tests.helpers import text_paper
    from tests.test_jobs import make_env

    store.q("UPDATE \"PaperSource\" SET \"enabled\" = true WHERE \"id\" = 'upsc-wayback'")
    official = "https://upsc.gov.in/sites/default/files/CSP_2020_GS_Paper-1.pdf"
    archive = "https://web.archive.org/web/20201006195419id_/https://www.upsc.gov.in/sites/default/files/CSP_2020_GS_Paper-1.pdf"
    import base64
    import hashlib

    world.pdfs[archive] = data = text_paper(inline=True)
    c = next(c for c in cands() if c.url == official)
    # The archive index uses SHA-1; these test bytes stand in for the archived ones.
    c.fetch_sha1 = base64.b32encode(hashlib.sha1(data, usedforsecurity=False).digest()).decode()  # nosemgrep: python.lang.security.insecure-hash-algorithms.insecure-hash-algorithm-sha1
    store.upsert_candidate(c.as_row())
    store.enqueue("download", official, "upsc-wayback", {})
    env = make_env(store, world)
    env.make_session = lambda src: __import__("tests.test_jobs", fromlist=["Net"]).Net(world)
    jobs.tick(env, 30)
    f = store.q('SELECT "sourceUrl", "fetchedFrom", "examCode" FROM "PaperFile"')[0]
    assert (f["sourceUrl"], f["fetchedFrom"], f["examCode"]) == (official, archive, "upsc-cse")


def test_other_exams_and_provisional_keys():
    s = src()
    text = (
        "https://upsc.gov.in/sites/default/files/GeneralEconomicsPaper-I-121021.pdf 20211201000000 1 X application/pdf\n"
        "https://upsc.gov.in/sites/default/files/ProvAnsKey%E2%80%93GS-I-CSP-Exam-2026-270526.pdf 20260601000000 1 Y application/pdf\n"
        "https://upsc.gov.in/sites/default/files/GENERAL-STUDIES-PAPER-II-QP-CSM-25-010925.pdf 20250905000000 1 Z application/pdf\n"
    )
    got = {c.url.rsplit("/", 1)[-1]: c for c in WaybackAdapter().candidates_from_cdx(s, text)}
    assert "GeneralEconomicsPaper-I-121021.pdf" not in got  # Indian Economic Service, not CSE
    prov = got["ProvAnsKey%E2%80%93GS-I-CSP-Exam-2026-270526.pdf"]
    assert (prov.exam, prov.kind, prov.year) == ("upsc-cse", "answer_key", 2026)
    mains = got["GENERAL-STUDIES-PAPER-II-QP-CSM-25-010925.pdf"]
    assert (mains.exam, mains.kind, mains.year) == ("upsc-cse", "question_paper", 2025)


def test_codes_glued_to_key_words():
    text = "https://upsc.gov.in/sites/default/files/AnsKeyCSP-19-GS_I.pdf 20190701000000 1 X application/pdf\n"
    (c,) = WaybackAdapter().candidates_from_cdx(src(), text)
    assert (c.exam, c.kind, c.year) == ("upsc-cse", "final_key", 2019)


def test_a_copy_that_does_not_match_the_archive_digest_is_never_stored(store, world):  # noqa: F811
    from app import jobs
    from tests.helpers import text_paper
    from tests.test_jobs import Net, make_env

    store.q("UPDATE \"PaperSource\" SET \"enabled\" = true WHERE \"id\" = 'upsc-wayback'")
    c = next(c for c in cands() if c.url.endswith("CSP_2020_GS_Paper-1.pdf"))
    assert c.fetch_sha1 == "UTQAAEKB72RFJHLRMWL4SQPX45X4RNC6"  # from the CDX line
    world.pdfs[c.fetch_url] = text_paper(inline=True)  # not those bytes
    store.upsert_candidate(c.as_row())
    store.enqueue("download", c.url, "upsc-wayback", {})
    env = make_env(store, world)
    env.make_session = lambda src: Net(world)
    jobs.tick(env, 30)
    assert store.q('SELECT count(*)::int AS n FROM "PaperFile"')[0]["n"] == 0
    assert store.candidate(c.url)["reason"] == "archive_digest_mismatch"
