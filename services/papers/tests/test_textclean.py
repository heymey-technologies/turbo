"""Deterministic text clean-up: markup residue goes, maths, Tamil and Hindi stay."""

from __future__ import annotations

from app.textclean import clean_option, clean_stem, clean_text

BS = chr(92)


def test_heading_and_bold_markup_removed():
    assert clean_text("## **Which** city is the capital?") == "Which city is the capital?"


def test_hash_star_residue_removed():
    assert clean_text("#* Chennai") == "Chennai"
    assert clean_text("Chennai *#") == "Chennai"


def test_math_is_untouched():
    src = f"Find $a_b*c$ if {BS}frac{{a}}{{b}} = 2*3"
    assert clean_text(src) == src


def test_stray_backslashes_and_escapes():
    assert clean_text(f"x {BS}{BS} y {BS}_ z {BS}* w") == "x y _ z w"


def test_underscores_blank_kept_emphasis_dropped():
    assert clean_text("Fill ____ and _word_ and snake_case") == "Fill _____ and word and snake_case"


def test_page_furniture_removed():
    assert clean_text("Which one?\nPage 3 of 9\n- 4 -\n5 / 12\nNext") == "Which one? Next"


def test_question_number_residue_only_on_stems():
    assert clean_stem("Q. 12. What is 2*3 ?") == "What is 2*3 ?"
    assert clean_stem("45) Who wrote it?") == "Who wrote it?"
    assert clean_text("45) Who wrote it?") == "45) Who wrote it?"


def test_option_label_removed_only_when_it_is_its_own():
    assert clean_option("(B) Madurai", "B") == "Madurai"
    assert clean_option("A. P. J. Abdul Kalam", "C") == "A. P. J. Abdul Kalam"
    assert clean_option("a) Delhi", "A") == "Delhi"


def test_broken_line_breaks_are_joined_lists_kept():
    assert clean_text("The capital of\nTamil Nadu is\n\nSecond para") == "The capital of Tamil Nadu is\nSecond para"
    assert clean_text("Choose:\n(A) one\n(B) two") == "Choose:\n(A) one\n(B) two"


def test_tamil_and_hindi_intact():
    ta = "தமிழ்நாட்டின் தலைநகரம் எது?"
    hi = "भारत की राजधानी क्या है?"
    assert clean_text(f"**{ta}**") == ta
    assert clean_text(f"## {hi}") == hi


def test_hash_in_words_kept_and_idempotent():
    assert clean_text("C# and F# are languages") == "C# and F# are languages"
    once = clean_text("## **A** #* b" + chr(92) + "_c\n\nPage 2")
    assert clean_text(once) == once


def test_empty():
    assert clean_text(None) == "" and clean_text("") == ""
