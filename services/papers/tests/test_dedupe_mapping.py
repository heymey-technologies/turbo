from app.dedupe import DupIndex, stem_hash
from app.mapping import Topic, TopicMapper

OPTS = {"A": "Cauvery", "B": "Vaigai", "C": "Palar", "D": "Bhavani"}


def test_exact_duplicate_ignores_option_order_and_case():
    assert stem_hash("Which river is the longest in Tamil Nadu?", OPTS) == stem_hash(
        "which river is the LONGEST in tamil nadu", {"A": "Palar", "B": "Bhavani", "C": "Cauvery", "D": "Vaigai"}
    )


def test_near_duplicate_and_unrelated():
    idx = DupIndex()
    idx.add("q1", "Which river is the longest river that flows only inside Tamil Nadu state?", OPTS)
    assert idx.find("Which river is the longest river that flows only inside Tamil Nadu state ?", OPTS)[0] == "q1"
    near = idx.find("Which river is the longest river that flows only inside the Tamil Nadu state?", OPTS)
    assert near and near[1] >= 0.75
    assert idx.find("Who wrote Silappathikaram and in which century did the author live?", {"A": "x", "B": "y"}) is None
    assert idx.find("Which river is the longest river that flows only inside Tamil Nadu state?", OPTS, skip="q1") is None


TOPICS = [
    Topic("t1", "polity.preamble", "Preamble of the Constitution"),
    Topic("t2", "polity.rights", "Fundamental Rights"),
    Topic("t3", "geo.rivers", "Rivers of Tamil Nadu"),
    Topic("t4", "hist.sangam", "Sangam Age literature"),
]


def test_high_confidence_match_only():
    m = TopicMapper(TOPICS)
    topic, conf = m.map("The Preamble of the Constitution of India begins with which words?", {"A": "We the people"})
    assert topic and topic.id == "t1" and conf >= 0.6
    topic, conf = m.map("Which river flows through Madurai?", {"A": "Vaigai", "B": "Palar"})
    assert topic is None  # one shared word is not enough
    topic, _ = m.map("What is two plus two?", {"A": "4"})
    assert topic is None


def test_no_topics_means_unmapped():
    assert TopicMapper([]).map("anything here at all", {}) == (None, 0.0)
