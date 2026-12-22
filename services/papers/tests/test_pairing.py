"""Pairing a question paper with its answer key (pairing.py): clear fits pair, anything that two keys could fit does not."""

from __future__ import annotations

from app.pairing import choose_key, paper_groups, signature

KEY = [{1: "A", 2: "B", 3: "C", 4: "D", 5: "A"}]
OTHER = [{1: "D", 2: "C", 3: "B", 4: "A", 5: "D"}]


def f(title: str, kind: str = "question_paper", year: int | None = 2024, url: str = "", **kw) -> dict:
    return {"id": title, "title": title, "kind": kind, "year": year, "sourceUrl": url or f"https://x.gov.in/{title.replace(' ', '_')}.pdf", **kw}


def pick(paper, keys, papers=None, entries=None):
    table = entries or {}
    return choose_key(paper, keys, papers or [paper], lambda k: table.get(k["id"], KEY))


def test_the_only_key_and_the_only_paper_pair_with_the_safe_flag():
    k, why = pick(f("Prelims GS"), [f("Answer Key", "answer_key")])
    assert k and why == "only_pair"


def test_no_key_at_all_and_keys_without_entries_are_no_key():
    assert pick(f("Prelims GS"), [])[1] == "no_key"
    assert pick(f("Prelims GS"), [f("Answer Key", "answer_key")], entries={"Answer Key": []})[1] == "no_key"


def test_series_paper_and_shift_decide_between_keys():
    papers = [f("CSAT Paper II Series A"), f("CSAT Paper II Series B"), f("GS Paper I Series A")]
    keys = [f("CSAT Paper II Series A key", "answer_key"), f("CSAT Paper II Series B key", "answer_key"), f("GS Paper I Series A key", "answer_key")]
    k, why = pick(papers[1], keys, papers)
    assert k["id"] == "CSAT Paper II Series B key" and why == "name_match"
    k, _ = pick(papers[2], keys, papers)
    assert k["id"] == "GS Paper I Series A key"


def test_a_key_that_states_a_different_series_or_shift_is_never_paired():
    paper = f("Paper Series A")
    assert pick(paper, [f("Paper Series B key", "answer_key")], [paper, f("Paper Series B")])[1] == "no_key"
    s1, s2 = f("SSC CGL Tier 1 Shift 1"), f("SSC CGL Tier 1 Shift 2")
    k, _ = pick(s1, [f("SSC CGL Tier 1 Shift 2 Answer Key", "answer_key"), f("SSC CGL Tier 1 Shift 1 Answer Key", "answer_key")], [s1, s2])
    assert k["id"].endswith("Shift 1 Answer Key") and "Shift 1" in k["id"]


def test_two_keys_that_both_fit_and_disagree_are_ambiguous():
    paper = f("Group 4 Paper")
    keys = [f("Group 4 Answer Key A", "answer_key"), f("Group 4 Answer Key B", "answer_key")]
    assert pick(paper, keys, entries={"Group 4 Answer Key A": KEY, "Group 4 Answer Key B": OTHER})[1] == "ambiguous_key"


def test_two_keys_that_give_the_same_answers_are_equivalent():
    paper = f("Group 4 Paper")
    keys = [f("Group 4 Answer Key A", "answer_key"), f("Group 4 Answer Key B", "answer_key")]
    k, why = pick(paper, keys, entries={"Group 4 Answer Key A": KEY, "Group 4 Answer Key B": KEY})
    assert k and why == "equivalent_keys"


def test_a_final_key_beats_a_tentative_one_for_the_same_paper():
    paper = f("TNPSC Group 2 Prelims")
    keys = [f("TNPSC Group 2 Prelims tentative key", "answer_key"), f("TNPSC Group 2 Prelims final key", "final_key")]
    k, why = pick(paper, keys, entries={keys[0]["id"]: OTHER, keys[1]["id"]: KEY})
    assert k["kind"] == "final_key" and why == "name_match"


def test_a_tamil_and_an_english_copy_of_one_paper_count_once():
    ps = [f("Group 4 Paper English"), f("Group 4 Paper Tamil")]
    assert paper_groups(ps) == 1
    k, why = pick(ps[0], [f("Group 4 Answer Key", "answer_key")], ps)
    assert k and why == "only_pair"


def test_several_different_papers_and_one_unnamed_key_is_ambiguous():
    ps = [f("Paper One alpha"), f("Paper Two beta")]
    assert pick(ps[0], [f("Answers", "answer_key")], ps)[1] == "ambiguous_key"


def test_a_key_without_a_year_needs_a_strong_name_match_and_says_so():
    paper = f("CDS II Elementary Mathematics Series A")
    weak = f("Answer Key", "answer_key", year=None)
    assert pick(paper, [weak])[1] == "no_key"
    strong = f("CDS II Elementary Mathematics Series A Answer Key", "answer_key", year=None)
    k, why = pick(paper, [strong])
    assert k and why.endswith("year_unconfirmed")


def test_signature_reads_roman_paper_numbers_dates_and_sessions():
    s = signature(f("Paper-II 12-03-2024 Afternoon"))
    assert (s["paper"], s["date"], s["shift"]) == ("2", "2024-03-12", "an")
