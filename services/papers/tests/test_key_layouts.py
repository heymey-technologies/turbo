"""Answer-key layouts (keyparse.py). The texts are short synthetic stand-ins for the layouts official keys use: only question
numbers and letters, no copyrighted content. Nothing here was fetched from a live site."""

from __future__ import annotations

from app.keyparse import PARSER_VERSION, merge_sections, parse_key_detail, parse_key_readings
from app.questions import apply_key, parse_key, parse_key_sections, read_key
from tests.helpers import pdf_from_pages, stack

ABCD = "ABCD"


def letters(n: int, shift: int = 0) -> str:
    return ABCD[(n + shift) % 4]


def test_plain_pairs_with_headers_footers_and_page_numbers_ignored():
    text = "UNION PUBLIC SERVICE COMMISSION\nAnswer Key - Paper I\nPage 1 of 2\nQ.No. Ans\n" + "\n".join(f"{n} {letters(n)}" for n in range(1, 21)) + "\nPage 2 of 2\n"
    kp = parse_key_detail(text)
    assert kp.readable and kp.answers == 20 and kp.sections[0][7] == letters(7) and len(kp.sections) == 1


def test_many_separator_styles_in_one_key():
    text = "1 A\n2. (b)\n3) C\nQ.4: d\nQuestion 5 - (a)\n6D\nQ7 B\n8-C\n[9] A\n10 . D"
    assert parse_key(text) == {1: "A", 2: "B", 3: "C", 4: "D", 5: "A", 6: "D", 7: "B", 8: "C", 9: "A", 10: "D"}


def test_four_column_table_rows_read_row_by_row():
    text = "Q.No Ans Q.No Ans Q.No Ans Q.No Ans\n" + "\n".join(f"{r} {letters(r)} {r + 25} {letters(r, 1)} {r + 50} {letters(r, 2)} {r + 75} {letters(r, 3)}" for r in range(1, 26))
    kp = parse_key_detail(text)
    assert kp.answers == 100 and len(kp.sections) == 1 and kp.sections[0][26] == letters(1, 1) and kp.sections[0][100] == letters(25, 3)


def test_numbers_row_then_answers_row_grid():
    text = "Q.No 1 2 3 4 5 6 7 8\nAns B A D C A B C D\nQ.No 9 10 11 12 13 14 15 16\nAns A A A B D C B C"
    kp = parse_key_detail(text)
    assert kp.answers == 16 and kp.sections[0][1] == "B" and kp.sections[0][16] == "C"


def test_a_grid_whose_answer_row_is_the_wrong_length_is_not_guessed():
    assert parse_key_detail("Q.No 1 2 3 4 5 6\nAns A B C\n").answers == 0


def test_digit_answers_one_to_four_map_to_letters():
    text = "Q.No. Ans.\n" + "\n".join(f"{n}. {1 + n % 4}" for n in range(1, 31))
    kp = parse_key_detail(text)
    assert kp.readable and kp.digit_mode and kp.sections[0][1] == "B" and kp.sections[0][3] == "D" and "key_digits" in kp.flags


def test_digit_pairs_on_one_line():
    assert parse_key("1 3 2 1 3 2 4 4 5 2 6 1") == {1: "C", 2: "A", 3: "B", 4: "D", 5: "B", 6: "A"}


def test_digits_need_numbers_that_run_in_order():
    # 5 digit pairs in no regular order and covering few numbers: not read
    kp = parse_key_detail("3 1 40 2 7 4 91 3 12 1 66 2")
    assert not kp.readable


def test_letters_win_over_digits_when_a_key_has_both():
    text = "\n".join(f"{n} {letters(n)}" for n in range(1, 11)) + "\nTotal 10 4\n"
    assert parse_key_detail(text).digit_mode is False


def test_cancelled_dropped_grace_and_multi_answers_never_become_answers():
    rows = {3: "Q", 4: "ANNULLED", 5: "A/B", 6: "ALL", 7: "*", 8: "BONUS"}
    text = "\n".join(f"{n} {rows.get(n, letters(n))}" for n in range(1, 21))
    kp = parse_key_detail(text)
    assert kp.answers == 14 and kp.cancelled == 6 and "key_has_cancelled" in kp.flags
    assert all(n not in kp.sections[0] for n in rows)


def test_series_blocks_become_labelled_sections():
    text = "Series A\n" + "\n".join(f"{n} {letters(n)}" for n in range(1, 8)) + "\nSeries B\n" + "\n".join(f"{n} {letters(n, 2)}" for n in range(1, 8))
    kp = parse_key_detail(text)
    assert kp.series == ["A", "B"] and len(kp.sections) == 2 and "key_series:A,B" in kp.flags
    assert kp.sections[0][1] != kp.sections[1][1]


def test_part_headers_and_restarts_make_sections():
    text = "Part I\n" + "\n".join(f"{n} {letters(n)}" for n in range(1, 7)) + "\nPart II\n" + "\n".join(f"{n} {letters(n, 1)}" for n in range(1, 7))
    secs = parse_key_sections(text)
    assert len(secs) == 2 and parse_key_detail(text).series == []
    restart = " ".join(f"{n} {letters(n)}" for n in range(1, 6)) + " " + " ".join(f"{n} {letters(n, 3)}" for n in range(1, 6))
    assert len(parse_key_sections(restart)) == 2


def test_series_in_columns():
    text = "Q.No A B C D\n" + "\n".join(f"{n} {letters(n)} {letters(n, 1)} {letters(n, 2)} {letters(n, 3)}" for n in range(1, 9))
    kp = parse_key_detail(text)
    assert kp.series == ["A", "B", "C", "D"] and len(kp.sections) == 4 and kp.sections[1][1] == letters(1, 1) and "key_series_columns" in kp.flags


def test_a_number_with_two_different_answers_is_left_out():
    text = "\n".join(f"{n} {letters(n)}" for n in range(1, 11)) + "\n4 " + letters(4, 1)
    kp = parse_key_detail(text)
    assert 4 not in kp.sections[0] and kp.conflicts == 1 and kp.answers == 9
    assert parse_key_detail(text + "\n4 " + letters(4)).answers == 9  # once blocked, a third mention does not bring it back


def test_many_conflicts_make_the_key_unreadable():
    text = "\n".join(f"{n} A\n{n} B" for n in range(1, 11))
    kp = parse_key_detail(text)
    assert not kp.readable and "key_reason:conflicts" in kp.flags


def test_fewer_than_five_answers_is_unreadable_and_says_why():
    kp = parse_key_detail("Answer key\n1 A 2 B 3 C\nSet A")
    assert not kp.readable and "key_reason:few_answers" in kp.flags


def test_prose_is_never_read_as_answers():
    text = "Candidates who scored 5 B marks in the 2024 round, 3 A grade and 10 C category are listed in Annexure 4 D.\n" * 6
    assert parse_key_detail(text).answers == 0


def test_hindi_and_english_headers_do_not_disturb_the_rows():
    text = "संघ लोक सेवा आयोग\nUnion Public Service Commission\nउत्तर कुंजी / Answer Key\nप्रश्न संख्या Q.No  उत्तर Ans\n" + "\n".join(f"{n} {letters(n)}" for n in range(1, 11))
    assert parse_key_detail(text).answers == 10


def test_ocr_text_with_stray_marks_and_spacing():
    text = "Q.No | Answer\n" + "\n".join(f"{n} | ({letters(n).lower()})" for n in range(1, 9)) + "\n~ ;\n"
    assert parse_key_detail(text).answers == 8


def test_partial_long_key_is_flagged_not_hidden():
    text = "\n".join(f"{n} {letters(n)}" for n in range(1, 61)) + "\n" + "\n".join(f"{n} {letters(n)}" for n in range(100, 101))
    kp = parse_key_detail(text)
    assert kp.readable and "key_partial" in kp.flags


def test_two_readings_that_disagree_are_not_trusted():
    a = "\n".join(f"{n} {letters(n)}" for n in range(1, 21))
    b = "\n".join(f"{n} {letters(n, 1)}" for n in range(1, 21))
    kp = parse_key_readings([a, b])
    assert not kp.readable and "key_readings_disagree" in kp.flags
    same = parse_key_readings([a, a + "\nPage 2"])
    assert same.readable


def test_merge_never_takes_the_first_when_sections_disagree():
    merged, bad = merge_sections([{1: "A", 2: "B", 3: "C"}, {1: "A", 2: "D"}])
    assert merged == {1: "A", 3: "C"} and bad == 1


def test_apply_key_with_a_series_key_and_a_single_section_paper_gives_no_guess():
    from app.questions import parse_lines
    from tests.test_parser import lines_of  # the small helper the parser tests use

    texts: list[str] = []
    for n in range(1, 4):
        texts += [f"{n}. Question number {n} stem text here", "(A) one", "(B) two", "(C) three", "(D) four"]
    qs = parse_lines(lines_of(texts))
    assert apply_key(qs, [{1: "A", 2: "B", 3: "C"}, {1: "B", 2: "B", 3: "D"}]) == 1  # only question 2 is the same in both
    assert [q.answer for q in qs] == [None, "B", None]


def test_pdf_with_a_table_text_layer_and_with_ocr_lines():
    rows = [(60.0 + 130 * c, 80.0 + 14 * r, f"{r + 1 + 25 * c} {letters(r + 1 + 25 * c)}") for c in range(4) for r in range(25)]
    pdf = pdf_from_pages([[(60.0, 50.0, "Answer Key CSAT"), *rows]])
    kp = read_key(pdf)
    assert kp.readable and kp.answers == 100
    # a scan: no text layer at all, the OCR lines carry the key
    blank = pdf_from_pages([stack([""])])
    ocr = {0: [{"text": f"{n} {letters(n)}"} for n in range(1, 13)]}
    kp2 = read_key(blank, ocr)
    assert kp2.readable and kp2.answers == 12


def test_parser_version_is_a_string_the_rekey_job_can_use_in_keys():
    assert PARSER_VERSION and ":" not in PARSER_VERSION


def test_scanned_key_with_noisy_numbers_and_series_headers():
    def block(tag: str, off: int) -> str:
        rows = [f"{n} . {letters(n + off).lower()} /   {n + 50} . {letters(n + off + 1)} /" for n in range(1, 51)]
        return f"KEY SHEET (QP CODE : X)\nSUBJECT : SCIENCE ( 071 ) PG -- {tag} SERIE S /\n" + "\n".join(rows)

    kp = parse_key_detail(block("A", 0) + "\n" + block("B", 1))
    assert kp.answers >= 150 and len(kp.sections) == 2
    assert kp.series == ["A", "B"]
