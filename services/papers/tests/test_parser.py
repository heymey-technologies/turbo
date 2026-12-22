from app.questions import (
    apply_key,
    extract_paper,
    parse_key,
    parse_key_sections,
    parse_lines,
    split_options,
    strip_running_lines,
)
from tests.helpers import key_pdf, question_lines, text_paper, two_column_paper


def L(text: str, page: int = 0, top: float = 100.0, h: float = 842.0, **kw) -> dict:
    return {"text": text, "top": top, "bottom": top + 10, "page": page, "h": h, **kw}


def lines_of(texts: list[str]) -> list[dict]:
    return [L(t, top=100 + i * 12) for i, t in enumerate(texts)]


def test_options_on_one_line():
    qs = parse_lines(lines_of(question_lines(1, inline=True, n=3)))
    assert [q.number for q in qs] == [1, 2, 3]
    assert qs[0].options == {"A": "Cauvery", "B": "Vaigai", "C": "Palar", "D": "Bhavani"}


def test_digit_options_become_letters():
    qs = parse_lines(lines_of(question_lines(1, digits=True, n=2)))
    assert qs[1].options["B"] == "Kamban" and len(qs[1].options) == 4


def test_split_options_keeps_order_and_ignores_stray_markers():
    pre, segs = split_options("Pick one (A) red (B) blue (C) green (D) pink", "A", "alpha")
    assert pre == "Pick one" and [s[0] for s in segs] == ["A", "B", "C", "D"]
    assert split_options("(B) not first", "A", "alpha")[1] == []


def test_five_options_are_read():
    qs = parse_lines(lines_of(["1. Pick the right bank name here", "(A) a1", "(B) b1", "(C) c1", "(D) d1", "(E) e1"]))
    assert list(qs[0].options) == list("ABCDE") and qs[0].confidence >= 0.9


def test_numbered_statements_inside_a_stem_do_not_split_the_question():
    qs = parse_lines(lines_of([
        "1. Consider the following statements:", "1. The Preamble is a part of the Constitution.", "2. It was amended once.",
        "Which of the statements is correct?", "(A) 1 only", "(B) 2 only", "(C) Both", "(D) Neither",
        "2. Next question is about rivers here", "(A) x1", "(B) y1", "(C) z1", "(D) w1",
    ]))
    assert [q.number for q in qs] == [1, 2]
    assert "Preamble is a part" in qs[0].stem


def test_numbering_restart_starts_a_new_section_and_a_gap_is_flagged():
    texts = []
    for n in range(1, 6):
        texts += [f"{n}. Question number {n} stem text", "(A) one", "(B) two", "(C) three", "(D) four"]
    texts += ["1. Section two first question", "(A) one", "(B) two", "(C) three", "(D) four"]
    texts += ["3. Skipped number two here", "(A) one", "(B) two", "(C) three", "(D) four"]
    qs = parse_lines(lines_of(texts))
    assert [(q.section, q.number) for q in qs][-2:] == [(1, 1), (1, 3)]
    assert "number_gap" in qs[-1].flags and qs[-1].confidence < qs[0].confidence


def test_years_and_stray_numbers_are_not_questions():
    qs = parse_lines(lines_of(["2025. Notification issued", "1. First real question stem", "(A) a1", "(B) b1", "(C) c1", "(D) d1"]))
    assert [q.number for q in qs] == [1]


def test_bilingual_text_is_kept_apart():
    ta = "காவிரி"
    qs = parse_lines(lines_of([f"1. Which river is the longest here? {ta} எது", f"(A) Cauvery {ta}", "(B) Vaigai", "(C) Palar", "(D) Bhavani"]))
    q = qs[0]
    assert q.stem == "Which river is the longest here?" and "bilingual" in q.flags
    assert q.options["A"] == "Cauvery" and q.alt_options["A"] == ta and q.alt_script == "ta"


def test_non_english_only_questions_use_the_other_script():
    ta = "காவிரி நதி எங்கு உள்ளது"
    qs = parse_lines(lines_of([f"1. {ta}", f"(A) {ta}", f"(B) {ta}", "(C) x", "(D) y"]))
    assert qs and "non_english_only" in qs[0].flags and qs[0].stem.startswith("க")


def test_running_headers_and_page_numbers_are_dropped():
    lines = []
    for p in range(4):
        lines += [L("TNPSC GROUP IV 2025", page=p, top=10), L(f"{p + 1}", page=p, top=830), L(f"body {p}", page=p, top=300)]
    out = strip_running_lines(lines)
    assert [ln["text"] for ln in out] == [f"body {p}" for p in range(4)]


def test_confidence_drops_for_few_options_and_ocr_noise():
    good = parse_lines(lines_of(question_lines(1, n=1)))[0]
    few = parse_lines(lines_of(["1. A long enough stem for the question", "(A) one", "(B) two"]))[0]
    noisy = parse_lines([{**ln, "conf": 40.0} for ln in lines_of(question_lines(1, n=1))])[0]
    assert good.confidence > noisy.confidence and good.confidence > few.confidence
    assert few.needs_review and "few_options" in few.flags and not good.needs_review


def test_keys_letters_digits_and_sections():
    assert parse_key("1 3 2 1 3 2 4 4 5 2 6 1") == {1: "C", 2: "A", 3: "B", 4: "D", 5: "B", 6: "A"}
    letters = " ".join(f"{n} {'ABCD'[n % 4]}" for n in range(1, 6)) + " " + " ".join(f"{n} {'DCBA'[n % 4]}" for n in range(1, 6))
    secs = parse_key_sections(letters)
    assert len(secs) == 2 and len(secs[0]) == 5 and secs[1][1] == "C"


def test_apply_key_never_guesses_when_sections_do_not_line_up():
    texts = []
    for n in range(1, 6):
        texts += [f"{n}. Question number {n} stem text", "(A) one", "(B) two", "(C) three", "(D) four"]
    texts += ["1. Section two first question", "(A) one", "(B) two", "(C) three", "(D) four"]
    qs = parse_lines(lines_of(texts))
    assert apply_key(qs, [{1: "A"}, {1: "B"}, {1: "C"}]) == 0 and all(q.answer is None for q in qs)
    assert apply_key(qs, [{n: "A" for n in range(1, 6)}, {1: "B"}]) == 6


def test_pdf_with_inline_options_and_a_key():
    key = parse_key_pdf()
    res = extract_paper(text_paper(inline=True), key)
    assert [q.answer for q in res.questions] == ["B", "A", "A", "B", "C", "A"]
    assert res.confidence > 0.8 and res.expected == 6 and res.sections == 1


def parse_key_pdf():
    from app.questions import key_text

    return parse_key(key_text(key_pdf()))


def test_two_column_pdf_reads_each_column_in_order():
    res = extract_paper(two_column_paper())
    assert [q.number for q in res.questions] == [1, 2, 3, 4, 5, 6]
    assert res.questions[3].stem.startswith("Which river") and res.questions[2].options["A"] == "We the People"


def test_expected_count_lowers_paper_confidence_when_questions_are_missing():
    texts = []
    for n in (1, 2, 3, 4):
        texts += [f"{n}. Question number {n} stem text", "(A) one", "(B) two", "(C) three", "(D) four"]
    texts += ["5. Broken question with no options at all"]
    all_qs = parse_lines(lines_of(texts), keep_invalid=True)
    from app.questions import paper_confidence

    expected, conf = paper_confidence(all_qs, [q for q in all_qs if q.valid])
    assert expected == 5 and conf < 0.85
