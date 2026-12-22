"""ssc.gov.in is a JavaScript app; its page data comes from the site's own JSON API (read 2026-12-02). The answer-key
and model-question lists are read there; no browser is needed. The records below are in the shape of the live answer."""

from app.adapters import SscAdapter, adapter_for
from app.registry import SEED

RECORDS = {
    "statusCode": "200",
    "data": [
        {
            "id": "amr05mqm0p2f3qmc761mw",
            "headline": "Combined Graduate Level Examination, 2025: Uploading of Tentative Answer Keys along with Candidates' Response Sheet(s).",
            "examYear": "2025",
            "contentType": "answer-key",
            "attachments": [{"fileName": "Tentative answer key CGL 2025.pdf", "type": "application/pdf", "path": "uploads\\masterData\\AnswerKey\\cgl_2025_key.pdf"}],
        },
        {
            "id": "x2",
            "headline": "Junior Engineer Examination, 2026: Uploading of Tentative Answer Keys",
            "examYear": "2026",
            "contentType": "answer-key",
            "attachments": [{"fileName": "je.pdf", "type": "application/pdf", "path": "uploads\\masterData\\AnswerKey\\je.pdf"}],
        },
        {
            "id": "x3",
            "headline": "Previous Year Question Paper",
            "examYear": "2023",
            "contentType": "model-questions",
            "attachments": [{"fileName": "model-question-paper-english.pdf", "type": "application/pdf", "path": "uploads\\masterData\\QuestionPapers\\model-question-paper-english.pdf"}],
        },
        {"id": "x4", "headline": "No file", "examYear": "2024", "contentType": "answer-key", "attachments": []},
    ],
}


def src():
    return next(s for s in SEED if s.name == "ssc")


def test_records_become_official_pdf_candidates():
    got = SscAdapter().candidates_from_records(src(), "https://ssc.gov.in/api/general-website/portal/records?contentType=answer-key", RECORDS)
    by = {c.url.rsplit("/", 1)[-1]: c for c in got}
    assert set(by) == {"cgl_2025_key.pdf", "je.pdf", "model-question-paper-english.pdf"}
    cgl = by["cgl_2025_key.pdf"]
    assert cgl.url == "https://ssc.gov.in/api/attachment/uploads/masterData/AnswerKey/cgl_2025_key.pdf"
    assert (cgl.exam, cgl.kind, cgl.year) == ("ssc-cgl", "answer_key", 2025)
    assert by["je.pdf"].exam == "ssc-other"  # not a track: skipped by the crawl job
    assert by["model-question-paper-english.pdf"].kind == "question_paper"


def test_registered():
    assert isinstance(adapter_for(src()), SscAdapter)
