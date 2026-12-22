"""Model repair of pending drafts: a fake model and an in-memory store; no network, no database."""

from __future__ import annotations

import copy
import json

from app import rewrite
from app.llm import LlmResult, LlmUnavailable


def opts(*texts: str) -> list[dict]:
    return [{"id": c, "text": t} for c, t in zip("ABCDE", texts, strict=False)]


def draft(i: str, stem: str, options: list[dict], **kw) -> dict:
    return {"id": i, "stem": stem, "options": options, "status": "pending", "kind": "single_choice", "flags": [], **kw}


class FakeStore:
    def __init__(self, drafts: list[dict]) -> None:
        self.drafts = {d["id"]: copy.deepcopy(d) for d in drafts}
        self.rows: dict[str, dict] = {}
        self.flagged: list[tuple[str, str]] = []

    def cleanup_candidates(self, limit, exam):
        return [d for d in self.drafts.values() if d["id"] not in self.rows][:limit]

    def cleanup_record(self, row):
        if row["draft_id"] in self.rows:
            return False
        self.rows[row["draft_id"]] = row
        if row["status"] == "applied":
            self.drafts[row["draft_id"]].update(stem=row["new_stem"], options=row["new_options"])
        return True

    def cleanup_flag_staff(self, draft_id, flag):
        self.flagged.append((draft_id, flag))


class FakeModel:
    """Answers each batch with a function of the items it was sent."""

    def __init__(self, fn, fail: str | None = None) -> None:
        self.fn, self.fail, self.sent, self.calls = fn, fail, [], 0

    def complete(self, system, user, max_tokens=800):
        if self.fail:
            raise LlmUnavailable(self.fail)
        self.calls += 1
        items = json.loads(user)["items"]
        self.sent.append(items)
        return LlmResult(json.dumps({"r": [self.fn(x) for x in items]}), "fake/model", 10, 10)


def echo(x, stem=None, o=None):
    return {"i": x["i"], "s": x["s"] if stem is None else stem, "o": x["o"] if o is None else o}


GOOD = draft("1", "Which  city is the capital of Tamil Nadu ?", opts("Chennal", "Madurai", "Salem", "Trichy"), correctOptionId="A")


def test_applies_a_safe_repair_and_stores_the_original():
    s = FakeStore([GOOD])
    m = FakeModel(lambda x: echo(x, "Which city is the capital of Tamil Nadu?", ["Chennai", "Madurai", "Salem", "Trichy"]))
    rep = rewrite.run(s, m)
    assert rep.applied == 1
    assert s.drafts["1"]["stem"] == "Which city is the capital of Tamil Nadu?"
    assert s.drafts["1"]["options"][0] == {"id": "A", "text": "Chennai"}
    row = s.rows["1"]
    assert row["original_stem"] == GOOD["stem"] and row["original_options"][0]["text"] == "Chennal"
    assert "correctOptionId" not in json.dumps(m.sent)


def test_second_run_does_nothing_and_spends_no_tokens():
    s = FakeStore([GOOD])
    m = FakeModel(lambda x: echo(x))
    rewrite.run(s, m)
    calls = m.calls
    rep = rewrite.run(s, m)
    assert rep.seen == 0 and m.calls == calls


def test_rejects_changed_number_negation_option_count_and_drift():
    cases = {
        "numbers_changed": echo({"i": 0, "s": "", "o": []}, "A train travels 60 km in 2 hours. Speed?", ["30 km/h", "20", "40", "50"]),
    }
    base = draft("2", "A train travels 50 km in 2 hours. Speed?", opts("25 km/h", "20", "40", "50"))
    for reason, out in cases.items():
        s = FakeStore([base])
        rep = rewrite.run(s, FakeModel(lambda x, out=out: {**out, "i": x["i"]}))
        assert rep.reasons == {f"stem_{reason}": 1} or reason in str(rep.reasons)
        assert s.drafts["2"]["stem"] == base["stem"]
        assert s.rows["2"]["status"] == "rejected_output"
    neg = draft("3", "Which of these is NOT a river?", opts("Ganga", "Cauvery", "Madurai", "Vaigai"))
    s = FakeStore([neg])
    rewrite.run(s, FakeModel(lambda x: echo(x, "Which of these is a river?")))
    assert s.rows["3"]["status"] == "rejected_output" and s.drafts["3"]["stem"] == neg["stem"]
    s = FakeStore([GOOD])
    rewrite.run(s, FakeModel(lambda x: echo(x, o=["Chennai", "Madurai", "Salem"])))
    assert s.rows["1"]["note"] == "option_count" and s.drafts["1"]["options"] == GOOD["options"]
    s = FakeStore([GOOD])
    rewrite.run(s, FakeModel(lambda x: echo(x, "Name the longest river in India, with its source and mouth?")))
    assert s.rows["1"]["status"] == "rejected_output"


def test_option_ids_and_order_survive():
    s = FakeStore([GOOD])
    rewrite.run(s, FakeModel(lambda x: echo(x, o=["Chennai", "Madurai", "Salem", "Trichy"])))
    assert [o["id"] for o in s.drafts["1"]["options"]] == ["A", "B", "C", "D"]


def test_legacy_font_is_flagged_not_sent():
    junk = draft("4", "Y»Ýlùç [ýc÷ÝFX» åEõçQö EõçEõTö Ac÷O", opts("Y»Ýlùç åEõçQö", "EõçEõTö Ac÷O", "[ýc÷ÝFX»", "Y»Ý"))
    tagged = draft("5", "Which city is the capital?", opts("Chennai", "Madurai"), flags=["legacy_font"])
    s = FakeStore([junk, tagged])
    m = FakeModel(lambda x: echo(x))
    rep = rewrite.run(s, m)
    assert rep.flagged_legacy_font == 2 and m.calls == 0
    assert sorted(s.flagged) == [("4", "legacy_font"), ("5", "legacy_font")]
    assert rewrite.run(s, m).seen == 0


def test_personal_data_never_reaches_the_model():
    d = draft("6", "Mail the answer to someone@example.com today", opts("Yes", "No", "Maybe", "Later"))
    s = FakeStore([d])
    m = FakeModel(lambda x: echo(x))
    rep = rewrite.run(s, m)
    assert rep.skipped_personal == 1 and m.calls == 0 and s.drafts["6"]["stem"] == d["stem"]


def test_only_pending_single_choice():
    a = draft("7", "Explain the causes of the revolt of 1857 in detail", [], kind="descriptive")
    b = draft("8", "Which city is the capital of India?", opts("Delhi", "Pune"), status="approved")
    s = FakeStore([a, b])
    m = FakeModel(lambda x: echo(x))
    rep = rewrite.run(s, m)
    assert m.calls == 0 and rep.skipped_other == 2 and not s.rows


def test_model_unavailable_stops_without_rows_so_a_later_run_retries():
    for why in ("budget_exhausted", "not_configured", "all_models_failed"):
        s = FakeStore([GOOD])
        rep = rewrite.run(s, FakeModel(lambda x: echo(x), fail=why))
        assert rep.stopped == why and not s.rows


def test_garbage_model_output_leaves_drafts_for_next_time():
    class Junk:
        def complete(self, *a, **k):
            return LlmResult("not json", "m", 1, 1)

    s = FakeStore([GOOD])
    rep = rewrite.run(s, Junk())  # type: ignore[arg-type]
    assert rep.applied == 0 and not s.rows


def test_chunks_and_time_budget():
    ds = [draft(str(i), f"Which city number {i} is the capital?", opts("Chennai", "Madurai")) for i in range(13)]
    s = FakeStore(ds)
    m = FakeModel(lambda x: echo(x))
    rep = rewrite.run(s, m)
    assert m.calls == 3 and rep.unchanged == 13
    ticks = iter([0, 0, 999, 999, 999])
    s = FakeStore(ds)
    m = FakeModel(lambda x: echo(x))
    rep = rewrite.run(s, m, seconds=10, clock=lambda: next(ticks))
    assert m.calls == 1 and rep.stopped == "time"


def test_dry_run_changes_and_sends_nothing():
    s = FakeStore([GOOD])
    m = FakeModel(lambda x: echo(x, "Which city is the capital of Tamil Nadu?"))
    rewrite.run(s, m, dry_run=True)
    assert m.calls == 0 and not s.rows


def test_tamil_script_and_markers():
    ta = draft("9", "தமிழ்நாட்டின் தலைநகரம் எது?", opts("சென்னை", "மதுரை"))
    s = FakeStore([ta])
    rewrite.run(s, FakeModel(lambda x: echo(x, "Capital of Tamil Nadu?")))
    assert s.rows["9"]["status"] == "rejected_output"
    assert rewrite.check_field("All of the above", "of the above") == "marker_changed"
