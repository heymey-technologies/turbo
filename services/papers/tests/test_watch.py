"""Page watcher: sources.yaml rules, link fingerprints and change detection. No network, no database."""

from __future__ import annotations

from pathlib import Path

import pytest
import yaml

from app import watch
from app.crawler import PoliteSession
from app.registry import SEED

FIX = Path(__file__).parent / "fixtures"
BASE = "https://www.example-body.gov.in/papers/"


class FakeState:
    def __init__(self) -> None:
        self.data: dict[str, dict] = {}

    def watch_get(self, page_id: str) -> dict | None:
        return self.data.get(page_id)

    def watch_put(self, page_id: str, value: dict) -> None:
        self.data[page_id] = value


class FakeResponse:
    def __init__(self, text: str, status: int = 200) -> None:
        self.text, self.status_code = text, status


class FakeSession(PoliteSession):
    def __init__(self, body: str, status: int = 200, allow: bool = True) -> None:
        super().__init__({"www.example-body.gov.in"})
        self.body, self.status, self._allow = body, status, allow

    def allowed(self, url: str) -> bool:
        return self._allow

    def get(self, url: str, **kw):  # type: ignore[override]
        return FakeResponse(self.body, self.status)


def page(**kw) -> watch.Page:
    base: dict = dict(id="demo", exams=("tnpsc-group-4",), source="tnpsc", url=BASE, kind="papers", rate_limit_seconds=2.0)
    base.update(kw)
    return watch.Page(**base)


def html(name: str) -> str:
    return (FIX / name).read_text(encoding="utf8")


def nap(_s: float) -> None:
    return None


def test_sources_file_is_valid_and_official_only():
    pages = watch.load_pages()
    assert len(pages) >= 15
    names = {s.name for s in SEED}
    for p in pages:
        assert p.rate_limit_seconds >= 1
        assert not watch.FORBIDDEN.search(p.url)
        assert p.source == "" or p.source in names, p.id
    # Hosts that refuse automated clients are never listed (not worked around).
    banned = ("upsc.gov.in", "neet.nta.nic.in", "jeemain.nta.nic.in")
    assert not [p.id for p in pages if any(h in p.url for h in banned)]


@pytest.mark.parametrize(
    "mutate,message",
    [
        (lambda p: p.update(url="http://x.gov.in/a"), "https"),
        (lambda p: p.update(url="https://www.youtube.com/watch"), "allowed"),
        (lambda p: p.update(rate_limit_seconds=0.5), "rate_limit"),
        (lambda p: p.update(kind="blog"), "kind"),
        (lambda p: p.update(exams=[]), "exam"),
    ],
)
def test_bad_entries_fail_loudly(tmp_path, mutate, message):
    entry = {"id": "x", "exams": ["ctet"], "source": "", "url": "https://ctet.nic.in/a", "kind": "papers", "rate_limit_seconds": 2}
    mutate(entry)
    f = tmp_path / "s.yaml"
    f.write_text(yaml.safe_dump({"version": 1, "pages": [entry]}), encoding="utf8")
    with pytest.raises(ValueError, match=message):
        watch.load_pages(f)


def test_document_links_are_absolute_deduplicated_and_ignore_chrome():
    links = watch.document_links(html("watch_index_v1.html"), BASE)
    assert [u for u, _t in links] == [
        "https://www.example-body.gov.in/files/g4_2024_key.pdf",
        "https://www.example-body.gov.in/files/g4_2024_qp.pdf",
    ]
    noisy = html("watch_index_v1.html").replace("Visitors today: 120", "Visitors today: 9999")
    assert watch.fingerprint(links) == watch.fingerprint(watch.document_links(noisy, BASE))


def test_first_seen_then_unchanged_then_changed_lists_the_new_file():
    state = FakeState()
    sleeps: list[float] = []
    r1 = watch.check_page(page(), FakeSession(html("watch_index_v1.html")), state, sleep=sleeps.append)
    assert r1.status == "first_seen" and r1.links == 2
    r2 = watch.check_page(page(), FakeSession(html("watch_index_v1.html")), state, sleep=sleeps.append)
    assert r2.status == "unchanged"
    r3 = watch.check_page(page(), FakeSession(html("watch_index_v2.html")), state, sleep=sleeps.append)
    assert r3.status == "changed" and r3.added == ["https://www.example-body.gov.in/files/g4_2025_qp.pdf"]
    # The page's own rate limit is honoured on top of the session's 1.2 s gap.
    assert sleeps and all(abs(s - 0.8) < 1e-9 for s in sleeps)


def test_unreachable_pages_are_recorded_and_never_overwrite_state():
    state = FakeState()
    watch.check_page(page(), FakeSession(html("watch_index_v1.html")), state, sleep=nap)
    before = dict(state.data["demo"])
    blocked = watch.check_page(page(), FakeSession("", allow=False), state, sleep=nap)
    forbidden = watch.check_page(page(), FakeSession("denied", status=403), state, sleep=nap)
    assert blocked.status == "unreachable" and forbidden.status == "unreachable" and forbidden.reason == "http_403"
    assert state.data["demo"] == before


def test_baseline_hash_from_the_file_counts_as_previous():
    links = watch.document_links(html("watch_index_v1.html"), BASE)
    same = watch.check_page(page(last_seen_hash=watch.fingerprint(links)), FakeSession(html("watch_index_v1.html")), FakeState(), sleep=nap)
    assert same.status == "unchanged"


def test_run_watch_queues_the_source_once_and_tells_desk_once():
    state = FakeState()
    bodies = {"a": html("watch_index_v1.html"), "b": html("watch_index_v1.html")}
    pages = [page(id="a"), page(id="b", source="")]
    queued: list[tuple[str, str]] = []
    notes: list[tuple] = []

    def queue(sid: str, key: str) -> bool:
        queued.append((sid, key))
        return True

    def notify(*a) -> None:
        notes.append(a)

    def run() -> dict:
        return watch.run_watch(pages, lambda p: FakeSession(bodies[p.id]), state, queue_crawl=queue, notify=notify, day="20261204", sleep=nap)

    first = run()
    assert first["first_seen"] == 2 and not queued and not notes
    bodies["a"] = bodies["b"] = html("watch_index_v2.html")
    second = run()
    assert second["changed"] == 2 and second["queued"] == 1  # page "b" has no crawler source: Desk notice only
    assert len(queued) == 1 and queued[0][0] == "tnpsc" and queued[0][1].startswith("crawl:tnpsc:watch:")
    assert len(notes) == 1 and notes[0][0] == "papers-watch:20261204" and notes[0][3] == 2
