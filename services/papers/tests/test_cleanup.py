"""Question clean-up: pre-filter, batched model step with fallbacks and cache, content hash for dedupe."""

from __future__ import annotations

import json

import requests

from app.cleanup import Item, MemoryCache, content_key, prefilter, process
from app.llm import LlmUnavailable, OpenRouterClient, parse_models

ENV = {"OPENROUTER_API_KEY": "test-key-not-real", "AI_MODEL_PRIMARY": "paid/one", "AI_MODEL_FALLBACKS": "f/a, f/b ,f/a"}


def opts(*texts: str) -> list[dict]:
    return [{"id": c, "text": t} for c, t in zip("ABCDE", texts, strict=False)]


GOOD = Item("## **Which** city is the capital of Tamil Nadu?", opts("(A) Chennai", "B. Madurai", "Salem", "Trichy"))
FRAGMENT = Item("of the following", opts("a", "b", "c", "d"))


class Resp:
    def __init__(self, status=200, body=None):
        self.status_code, self._b = status, body or {}

    def json(self):
        return self._b

    def raise_for_status(self):
        if self.status_code >= 400:
            raise requests.HTTPError(str(self.status_code))


def ok(text: dict, p=50, c=20):
    return Resp(200, {"choices": [{"message": {"content": json.dumps(text)}}], "usage": {"prompt_tokens": p, "completion_tokens": c}})


class Ledger:
    def __init__(self, used=0, budget=1000):
        self.used, self.budget, self.log = used, budget, []

    def tokens_today(self):
        return self.used

    def daily_budget(self):
        return self.budget

    def add_tokens(self, model, prompt, completion):
        self.used += prompt + completion
        self.log.append((model, prompt, completion))


def test_content_key_ignores_case_punctuation_numbering_and_option_order():
    a = content_key("12. Which city is the Capital of TN?", ["Chennai", "Madurai"])
    b = content_key("which city is the capital of tn", {"B": "madurai.", "A": "CHENNAI"})
    assert a == b
    assert a != content_key("Which city is the capital of TN?", ["Chennai", "Salem"])


def test_content_key_keeps_tamil_and_hindi_letters_apart():
    assert content_key("தமிழ்நாடு", ["அ"]) != content_key("தமிழ்", ["அ"])
    assert content_key("भारत की राजधानी", ["दिल्ली"]) != content_key("भारत", ["दिल्ली"])


def test_prefilter_cleans_and_keeps_clean_item_without_model():
    p = prefilter(GOOD)
    assert p.decision == "keep"
    assert p.stem == "Which city is the capital of Tamil Nadu?"
    assert [o["text"] for o in p.options] == ["Chennai", "Madurai", "Salem", "Trichy"]


def test_prefilter_rejects_garbage_and_sends_fragments_to_model():
    assert prefilter(Item("�����", opts("a", "b", "c", "d"))).decision == "reject"
    assert prefilter(Item("", opts("a", "b", "c", "d"))).decision == "reject"
    assert prefilter(Item("Which is it?", opts("x", "x", "X", "x"))).reason == "identical_options"
    assert prefilter(FRAGMENT).decision == "borderline"


def test_models_parse_primary_then_up_to_five_unique_fallbacks():
    assert parse_models("p", "a,b,a,c,d,e,f,g") == ["p", "a", "b", "c", "d", "e"]
    assert parse_models(None, None) == []


def test_fallback_on_429_then_success_logs_tokens():
    calls = []

    def post(url, json, **kw):
        calls.append(json["model"])
        assert "test-key" not in str(json) and json["provider"] == {"data_collection": "deny"}
        return Resp(429) if json["model"] != "f/a" else ok({"r": []})

    led = Ledger()
    c = OpenRouterClient(ENV, led, post)
    res = c.complete("s", "u")
    assert calls == ["paid/one", "f/a"] and res.model == "f/a" and led.log == [("f/a", 50, 20)]


def test_all_models_fail_and_budget_and_unconfigured():
    c = OpenRouterClient(ENV, Ledger(), lambda *a, **k: Resp(500))
    for_reason = []
    for client in (c, OpenRouterClient(ENV, Ledger(used=1000), lambda *a, **k: ok({})), OpenRouterClient({}, None, None)):
        try:
            client.complete("s", "u")
        except LlmUnavailable as e:
            for_reason.append(e.reason)
    assert for_reason == ["all_models_failed", "budget_exhausted", "not_configured"]


def test_prompt_is_redacted():
    seen = {}

    def post(url, json, **kw):
        seen["body"] = json
        return ok({"r": []})

    OpenRouterClient(ENV, None, post).complete("sys", "mail me a@b.com or 9876543210")
    text = str(seen["body"]["messages"])
    assert "a@b.com" not in text and "9876543210" not in text and "[email]" in text and "[phone]" in text


def test_only_borderline_items_are_batched_and_verdicts_cached():
    sent = []

    def post(url, json, **kw):
        sent.append(json["messages"][1]["content"])
        return ok({"r": [{"i": 0, "k": 1, "s": "Which of the following is a river in Tamil Nadu?", "o": ["Vaigai", "Delhi", "Pune", "Agra"]}]})

    frag = Item("Which of the following\nis a river in Tamil Nadu", opts("Vaigai", "Delhi", "Pune", "Agra"))
    cache = MemoryCache()
    client = OpenRouterClient(ENV, Ledger(), post)
    out, st = process([GOOD, frag, frag], client, cache)
    assert len(sent) == 1 and st.sent == 1 and st.kept_cheap == 1
    assert out[1].stem == "Which of the following is a river in Tamil Nadu?" and out[2].stem == out[1].stem
    out2, st2 = process([frag], client, cache)
    assert len(sent) == 1 and st2.cache_hits == 1 and out2[0].decision == "keep"


def test_model_reject_and_drift_guard():
    def post(url, json, **kw):
        return ok({"r": [
            {"i": 0, "k": 0},
            {"i": 1, "k": 1, "s": "Completely different invented question text here", "o": ["z", "z", "z", "z"]},
            {"i": 7, "k": 1}, {"i": "x", "k": 1}, {"i": 1, "k": 5},
        ]})

    a = Item("of the following", opts("a", "b", "c", "d"))
    b = Item("Capital of India", opts("Delhi", "Pune", "Agra", "Goa"))
    out, st = process([a, b], OpenRouterClient(ENV, Ledger(), post))
    assert out[0].decision == "reject" and out[0].reason == "ai_rejected" and st.model_rejects == 1
    assert out[1].decision == "keep" and out[1].stem == "Capital of India"
    assert [o["text"] for o in out[1].options] == ["Delhi", "Pune", "Agra", "Goa"]


def test_garbage_json_or_no_model_keeps_item_for_a_person():
    out, st = process([FRAGMENT], OpenRouterClient(ENV, Ledger(), lambda *a, **k: Resp(200, {"choices": [{"message": {"content": "nope"}}]})))
    assert out[0].decision == "keep" and out[0].reason == "borderline_unjudged"
    out, st = process([FRAGMENT], None)
    assert out[0].reason == "borderline_unjudged" and st.calls == 0


def test_batches_of_eight():
    items = [Item(f"Unfinished stem number {i} of", opts("a", "b", "c", "d")) for i in range(9)]
    n = []
    process(items, OpenRouterClient(ENV, Ledger(), lambda url, json, **k: (n.append(1), ok({"r": []}))[1]))
    assert len(n) == 2


def test_dupindex_catches_renumbered_and_retypeset_copy():
    from app.dedupe import DupIndex

    idx = DupIndex()
    idx.add("a", "Which city is the capital of Tamil Nadu?", {"A": "Chennai", "B": "Madurai"})
    hit = idx.find("12. WHICH city is the capital of Tamil Nadu", {"A": "madurai", "B": "Chennai."})
    assert hit == ("a", 1.0)
