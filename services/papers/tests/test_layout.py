from app.layout import dominant_script, find_gutter, split_script, words_to_lines


def _words(text: str, x: float, y: float, w: float = 40) -> list[dict]:
    out = []
    for i, t in enumerate(text.split()):
        out.append({"text": t, "x0": x + i * (w + 5), "x1": x + i * (w + 5) + w, "top": y, "bottom": y + 10})
    return out


def test_single_column_is_top_to_bottom():
    words = _words("first line here", 50, 100) + _words("second line here", 50, 120)
    lines = words_to_lines(words, 595, 842, 0)
    assert [ln["text"] for ln in lines] == ["first line here", "second line here"]


def test_two_columns_read_left_then_right_with_a_heading_across_both():
    words = _words("HEADING ACROSS BOTH COLUMNS OF THE PAGE HERE", 50, 40, 55)
    for i in range(8):
        words += _words(f"left{i} aa bb", 50, 100 + i * 14)
        words += _words(f"right{i} cc dd", 320, 100 + i * 14)
    lines = words_to_lines(words, 595, 842, 0)
    texts = [ln["text"] for ln in lines]
    assert texts[0].startswith("HEADING")
    assert texts[1].startswith("left0") and texts[8].startswith("left7")
    assert texts[9].startswith("right0") and texts[-1].startswith("right7")
    assert find_gutter(words, 595) is not None


def test_scripts():
    assert dominant_script("hello") == "latin"
    assert dominant_script("காவிரி") == "ta"
    assert dominant_script("नदी") == "hi"
    latin, other, code = split_script("Cauvery காவிரி")
    assert (latin, code) == ("Cauvery", "ta") and other.startswith("க")
