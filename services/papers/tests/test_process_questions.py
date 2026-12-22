"""process_questions: keys are read first, answers come only from the matching official key, figures go to Cloudinary."""

from app import main
from app.crawler import Paper
from tests.test_questions import _key, _paper


def _paper_obj(kind: str, data: bytes, url: str) -> Paper:
    return Paper("tnpsc-group-4", "Group 4 2025", 2025, kind, "en", url, "https://www.tnpsc.gov.in/list", data, "x" * 64)


def test_questions_get_answers_from_the_key_and_figures_are_uploaded(monkeypatch):
    sent: list[dict] = []
    monkeypatch.setattr(main, "report_questions", lambda items: sent.extend(items) or {})
    monkeypatch.setattr(main, "upload_figure", lambda webp: "https://res.cloudinary.com/demo/image/upload/fig.webp")
    keys: dict = {}
    main.process_questions(_paper_obj("answer_key", _key(), "https://www.tnpsc.gov.in/key.pdf"), keys)
    assert keys == {}  # fewer than five answers: not trusted as a key
    keys[("tnpsc-group-4", 2025)] = ({1: "A", 2: "B", 3: "A"}, "https://www.tnpsc.gov.in/key.pdf")
    main.process_questions(_paper_obj("question_paper", _paper(), "https://www.tnpsc.gov.in/paper.pdf"), keys)
    assert [i["questionNo"] for i in sent] == [1, 2, 3]
    assert [i["correctOptionId"] for i in sent] == ["A", "B", "A"]
    assert all(i["answerKeySource"] == "https://www.tnpsc.gov.in/key.pdf" for i in sent)
    assert sent[1]["imageUrls"] == ["https://res.cloudinary.com/demo/image/upload/fig.webp"]
    assert sent[0]["imageUrls"] == []


def test_no_matching_key_means_no_answer(monkeypatch):
    sent: list[dict] = []
    monkeypatch.setattr(main, "report_questions", lambda items: sent.extend(items) or {})
    monkeypatch.setattr(main, "upload_figure", lambda webp: "https://res.cloudinary.com/demo/image/upload/fig.webp")
    main.process_questions(_paper_obj("question_paper", _paper(), "https://www.tnpsc.gov.in/paper.pdf"), {})
    assert all(i["correctOptionId"] is None and i["answerKeySource"] is None for i in sent)
