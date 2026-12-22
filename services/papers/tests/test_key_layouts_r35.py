"""Layouts seen on real official keys (r35). Synthetic stand-ins: only question numbers and letters, in the shapes the real
files use. No key content is copied."""

from __future__ import annotations

from app.keyparse import PARSER_VERSION, parse_key_detail

ABCD = "ABCD"


def letters(n: int, shift: int = 0) -> str:
    return ABCD[(n + shift) % 4]


def test_digit_columns_that_start_at_different_numbers():
    # one subject per column: 1.., 51.., 76.., 101.. (a school-entrance key). Steps between columns are not constant.
    starts = [1, 51, 76, 101]
    rows = [" ".join(f"{s + r} {(s + r) % 4 + 1}" for s in starts) for r in range(25)]
    kp = parse_key_detail("Test Booklet Code : A\nQ.No. Answer Q.No. Answer Q.No. Answer Q.No. Answer\n" + "\n".join(rows))
    assert kp.readable and kp.digit_mode and kp.answers == 100
    assert kp.sections[0][1] == ABCD[1] and kp.sections[0][51] == ABCD[51 % 4]
    assert kp.sections[0][125] == ABCD[125 % 4]


def test_irregular_digit_row_that_is_not_part_of_a_column_run_is_not_read():
    # numbers that do not continue each other from row to row (a page of marks, not a key)
    text = "\n".join(["1 2 51 3 76 4", "9 1 40 2 77 3", "3 4 60 1 90 2", "20 3 30 4 81 1", "5 2 62 3 79 4"])
    assert parse_key_detail(text).answers == 0


def test_a_letter_inside_a_digit_key_drops_that_row_only():
    starts = [1, 26, 51, 76]
    rows = [" ".join(f"{s + r} {(s + r) % 4 + 1}" for s in starts) for r in range(25)]
    rows[9] = "10 F 35 2 60 3 85 4"
    kp = parse_key_detail("\n".join(rows))
    assert kp.readable and kp.digit_mode and 10 not in kp.sections[0] and 35 not in kp.sections[0] and kp.answers == 96


def test_tick_marks_after_the_answer_are_ignored():
    text = "S.No. Key S.No. Key\n" + "\n".join(f"{n}. {letters(n)} / {n + 20}. {letters(n, 1)}/" for n in range(1, 21))
    kp = parse_key_detail(text)
    assert kp.readable and kp.answers == 40 and kp.sections[0][1] == "B" and kp.sections[0][21] == "C"
    text2 = "1 D ,- 2 A r 3 B ~ 4 C ./ 5 B ..,, 6 A \"\n7 c _.. 8 d ,,"
    assert parse_key_detail(text2).sections[0][8] == "D"


def test_a_tick_read_as_a_letter_is_dropped_but_two_option_letters_are_not_split():
    text = "\n".join(f"{n} {letters(n)}{'ZYSK'[n % 4]}" for n in range(1, 11))
    kp = parse_key_detail(text)
    assert kp.answers == 10 and kp.sections[0][3] == letters(3)
    # "BA" could be B then a tick, or A: not read
    assert parse_key_detail("1 BA\n2 BA\n3 BA\n4 BA\n5 BA\n6 BA").answers == 0


def test_a_star_after_an_answer_is_not_a_tick():
    assert parse_key_detail("1 A\n2 B\n3 C\n4 D\n5 A *\n6 B").answers == 5  # the starred line is left out


def test_series_named_at_the_end_of_a_subject_line():
    def page(s: str) -> str:
        return f"SUBJECT : SOME SUBJECT (071) PG -- {s} SERIES\n" + "\n".join(f"{n}. {letters(n, ord(s))} /" for n in range(1, 31))

    kp = parse_key_detail("\n".join(page(s) for s in "ABC"))
    assert kp.series == ["A", "B", "C"] and [len(x) for x in kp.sections] == [30, 30, 30]
    kp2 = parse_key_detail("VERSION KEY - B\n" + "\n".join(f"{n} {letters(n)}" for n in range(1, 21)))
    assert kp2.sections[0][2] == letters(2) and kp2.answers == 20


def test_prose_with_a_series_is_not_a_header():
    text = "a series of notes follows\n" + "\n".join(f"{n} {letters(n)}" for n in range(1, 11))
    kp = parse_key_detail(text)
    assert len(kp.sections) == 1 and kp.series == []


def test_id_tables_stay_unreadable():
    # question id then option id: the option position is not in the key, so nothing can be read
    text = "Question ID Correct Option ID\n" + "\n".join(f"47954819{n:02d} 47954878{n:02d}" for n in range(10, 40))
    assert parse_key_detail(text).answers == 0


def test_parser_version_was_bumped_for_these_layouts():
    assert int(PARSER_VERSION) >= 3


def test_ocr_of_some_pages_is_compared_with_the_section_it_matches_not_the_first():
    from app.keyparse import parse_key_readings

    def page(shift: int) -> str:
        return "\n".join(f"{n}. {letters(n, shift)} /" for n in range(1, 31))

    full = "Series A\n" + page(0) + "\nSeries B\n" + page(1)
    only_b = "Series B\n" + page(1)  # what OCR gives when only the scanned second page needed it
    kp = parse_key_readings([full, only_b])
    assert "key_readings_disagree" not in kp.flags and kp.readable
    wrong_b = "Series B\n" + page(2)  # agrees with neither section
    assert "key_readings_disagree" in parse_key_readings([full, wrong_b]).flags
