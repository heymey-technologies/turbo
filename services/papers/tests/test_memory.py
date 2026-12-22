from app import memory

STATUS = "Name:\tpython\nVmPeak:\t  900000 kB\nVmRSS:\t  409600 kB\nThreads:\t3\n"


def test_rss_is_read_from_proc_status_in_mb():
    assert memory.rss_mb(STATUS) == 400.0


def test_rss_is_none_without_a_vmrss_line():
    assert memory.rss_mb("Name:\tpython\n") is None


def test_soft_limit_has_a_floor_and_survives_bad_input(monkeypatch):
    monkeypatch.setenv("PAPERS_MEMORY_SOFT_MB", "10")
    assert memory.soft_limit_mb() == 150
    monkeypatch.setenv("PAPERS_MEMORY_SOFT_MB", "lots")
    assert memory.soft_limit_mb() == 380


def test_over_limit_only_when_still_high_after_release(monkeypatch):
    seen = iter([500.0, 450.0])
    monkeypatch.setattr(memory, "rss_mb", lambda status_text=None: next(seen))
    monkeypatch.setattr(memory, "release", lambda: None)
    assert memory.over_limit(400) is True
    seen = iter([500.0, 300.0])
    monkeypatch.setattr(memory, "rss_mb", lambda status_text=None: next(seen))
    assert memory.over_limit(400) is False


def test_under_limit_does_not_release(monkeypatch):
    monkeypatch.setattr(memory, "rss_mb", lambda status_text=None: 100.0)
    monkeypatch.setattr(memory, "release", lambda: (_ for _ in ()).throw(AssertionError("no release needed")))
    assert memory.over_limit(400) is False
