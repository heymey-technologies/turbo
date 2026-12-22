"""Auto-check: which drafts may join the one-click batch. It never approves; it only sorts."""

from __future__ import annotations

from app.autocheck import AUTO_CHECK_MIN, check, looks_garbled, looks_legacy_font, mentions_figure

KEY = "https://www.tnpsc.gov.in/document/answerkeys/2024_g4_key.pdf"
OPTS = [{"id": k, "text": t} for k, t in zip("ABCD", ["Chennai", "Madurai", "Salem", "Tiruchirappalli"], strict=True)]


def good(**over):
    base = dict(
        stem="Which city is the capital of Tamil Nadu?", options=OPTS, correct="A", answer_key_source=KEY, image_urls=[],
        confidence=0.95, flags=[], duplicate=False, file_flags=[],
    )
    base.update(over)
    return check(**base)


def test_clean_item_is_auto_checked():
    v = good()
    assert v.passed and v.state == "auto_checked" and v.reasons == []


def test_five_options_pass_three_do_not():
    five = OPTS + [{"id": "E", "text": "None of the above"}]
    assert good(options=five).passed
    v = good(options=OPTS[:3])
    assert not v.passed and "option_count" in v.reasons


def test_answer_must_come_from_an_official_key():
    assert "answer_from_official_key" in good(correct=None).reasons
    assert "answer_from_official_key" in good(answer_key_source=None).reasons
    assert "answer_from_official_key" in good(correct="E").reasons


def test_figure_mentioned_needs_a_picture():
    stem = "Study the figure given below and find the missing number."
    assert "figure_present" in good(stem=stem).reasons
    assert good(stem=stem, image_urls=["https://res.cloudinary.com/x/image/upload/f.webp"]).passed


def test_ocr_damage_blocks():
    assert "no_ocr_damage" in good(stem="Wh¤ch ¶§ ¦¦ ¤¤ ¬¬ ¤ capital ¦¶§ ¤¤ ¬¬ ¦").reasons
    assert "no_ocr_damage" in good(stem="Which city � is the capital?").reasons


def test_low_confidence_flags_duplicates_and_ambiguous_keys_block():
    assert "confidence" in good(confidence=AUTO_CHECK_MIN - 0.01).reasons
    assert "clean_flags" in good(flags=["number_gap"]).reasons
    assert "not_duplicate" in good(duplicate=True).reasons
    assert "paper_key_clear" in good(file_flags=["ambiguous_key"]).reasons


def test_descriptive_always_needs_a_person():
    v = good(kind="descriptive", options=[], correct=None)
    assert not v.passed and v.reasons == ["descriptive_needs_person"]


def test_helpers():
    assert mentions_figure("In the Venn diagram shown below")
    assert mentions_figure("கீழே உள்ள படம்")
    assert not mentions_figure("Who wrote Thirukkural?")
    assert not looks_garbled("திருக்குறளை எழுதியவர் யார்? (A) கம்பர்")
    assert not looks_garbled("If x² + 2x = 15, find x (x > 0).")


def test_legacy_font_text_is_garbled_but_hindi_and_tamil_are_not():
    assert looks_legacy_font("Y»Ýlùç [ýc÷ÝFX» åEõçQö EõçEõTö Ac÷O")
    for text in ("भारत की राजधानी क्या है?", "தமிழ்நாட்டின் தலைநகரம் எது?", "What is 25 × 4 ÷ 5?"):
        assert not looks_garbled(text)
