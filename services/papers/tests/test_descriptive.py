"""Descriptive CA/CS papers: questions, sub-parts and marks; suggested answers matched to question numbers and files.
The text below is written for the tests in the layout ICAI and ICSI use; it is not copied from a paper."""

from app.descriptive import (
    answer_for,
    answers_by_number,
    best_answer_file,
    desc_key,
    is_descriptive,
    pair_score,
    split_questions,
)

PAPER = """Time Allowed - 3 Hours   Maximum Marks - 100
Question No. 1 is compulsory.
Attempt any four questions out of the remaining five questions.
1. (a) A Ltd. bought a machine for 5,00,000 on 1 April. Compute the depreciation for the year. (5 Marks)
(b) State two features of a partnership deed. (5 Marks)
(c) Explain the going concern assumption with an example.
The example must be from a trading firm. (4 Marks)
2. A trader had the following balances:
1. Cash 20,000
2. Stock 40,000
(a) Prepare the trading account. (10 Marks)
(b) Show the balance sheet. (i) Assets side (3 Marks)
(ii) Liabilities side (2 Marks)
3. Write short notes on any two of the following. [10 marks]
""".splitlines()

ANSWERS = """Answer 1
(a) Depreciation is 50,000 at ten per cent on cost.
(b) Profit sharing ratio; interest on capital.
(c) The firm will continue to operate.
Answer 2
(a) Gross profit is 15,000.
3. Notes on the two chosen topics.
""".splitlines()


def test_questions_parts_and_marks_are_split():
    qs = split_questions(PAPER)
    assert [q.number for q in qs] == [1, 2, 3]
    q1 = qs[0]
    assert [p.label for p in q1.parts] == ["a", "b", "c"]
    assert [p.marks for p in q1.parts] == [5.0, 5.0, 4.0]
    assert q1.total_marks == 14.0
    assert "trading firm" in q1.parts[2].text and "Marks" not in q1.parts[2].text


def test_numbered_list_inside_a_question_does_not_start_a_new_question():
    q2 = split_questions(PAPER)[1]
    assert "1. Cash 20,000" in q2.text and "2. Stock" in q2.text
    assert [p.label for p in q2.parts] == ["a", "b", "b.ii"]  # an inline "(i)" stays in the text of (b)
    assert q2.total_marks == 15.0


def test_marks_on_a_question_without_parts():
    q3 = split_questions(PAPER)[2]
    assert q3.parts == [] and q3.marks == 10.0 and q3.total_marks == 10.0
    assert q3.stem() == "Write short notes on any two of the following."


def test_stem_lays_out_parts_with_marks():
    s = split_questions(PAPER)[0].stem()
    assert s.splitlines()[0].startswith("(a) A Ltd. bought") and s.splitlines()[0].endswith("(5 marks)")


def test_suggested_answers_land_on_question_numbers_and_parts():
    ans = answers_by_number(ANSWERS)
    assert set(ans) == {1, 2, 3}
    assert ans[1]["b"].startswith("Profit sharing")
    qs = split_questions(PAPER)
    a1 = answer_for(qs[0], ans)
    assert a1 is not None and a1.splitlines() == [
        "(a) Depreciation is 50,000 at ten per cent on cost.",
        "(b) Profit sharing ratio; interest on capital.",
        "(c) The firm will continue to operate.",
    ]
    assert answer_for(qs[2], ans) == "Notes on the two chosen topics."
    assert answer_for(qs[2], {}) is None


def test_which_exams_are_descriptive():
    assert is_descriptive("ca-final") and is_descriptive("cs-executive")
    assert not is_descriptive("cs-foundation") and not is_descriptive("tnpsc-group-4")
    assert not is_descriptive("ca-foundation", "Paper 3 MCQ Business Mathematics")


def test_answer_files_pair_by_term_year_and_paper():
    assert desc_key("CA Final May 2026 Paper 1 Financial Reporting") == {"month": "may", "year": 2026, "paper": 1, "group": None}
    assert desc_key("", "https://resource.cdn.icai.org/1bos-final-may2026-p3.pdf")["paper"] == 3
    paper = {"title": "Final May 2026 Paper-2 AFM", "sourceUrl": "https://resource.cdn.icai.org/qp-final-may2026-p2.pdf"}
    files = [
        {"title": "Suggested answer Final May 2026 Paper 1", "sourceUrl": "https://resource.cdn.icai.org/sa-may2026-p1.pdf"},
        {"title": "Suggested answer Final May 2026 Paper 2", "sourceUrl": "https://resource.cdn.icai.org/sa-may2026-p2.pdf"},
        {"title": "Suggested answer Final Nov 2025 Paper 2", "sourceUrl": "https://resource.cdn.icai.org/sa-nov2025-p2.pdf"},
    ]
    assert best_answer_file(paper, files) == files[1]
    assert pair_score(desc_key("May 2026 Paper 2"), desc_key("Nov 2025 Paper 2")) == 0.0


def test_no_guess_when_two_answer_files_tie_or_nothing_is_close():
    paper = {"title": "Final May 2026 Paper 2", "sourceUrl": ""}
    twins = [{"title": "May 2026 Paper 2 English", "sourceUrl": ""}, {"title": "May 2026 Paper 2 Hindi", "sourceUrl": ""}]
    assert best_answer_file(paper, twins) is None
    assert best_answer_file(paper, [{"title": "Paper 2", "sourceUrl": ""}]) is None
    assert best_answer_file(paper, []) is None
