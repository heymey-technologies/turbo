import 'package:flutter/foundation.dart';

/// Flame Dash course as the server sends it. There is no right lane here on purpose: the server keeps it and scores
/// the run. The client only records which lane was tapped and when.
@immutable
class DashLane {
  const DashLane({required this.id, required this.text});

  factory DashLane.fromJson(Map<String, dynamic> j) =>
      DashLane(id: j['id'] as String, text: j['text'] as String);

  final String id;
  final String text;
}

@immutable
class DashGate {
  const DashGate({
    required this.index,
    required this.prompt,
    required this.lanes,
    required this.opensAtMs,
    required this.closesAtMs,
  });

  factory DashGate.fromJson(Map<String, dynamic> j) => DashGate(
    index: j['index'] as int,
    prompt: j['prompt'] as String,
    lanes: [
      for (final l in (j['lanes'] as List).cast<Map<String, dynamic>>())
        DashLane.fromJson(l),
    ],
    opensAtMs: j['opensAtMs'] as int,
    closesAtMs: j['closesAtMs'] as int,
  );

  final int index;
  final String prompt;
  final List<DashLane> lanes;
  final int opensAtMs;
  final int closesAtMs;
}

@immutable
class DashCourse {
  const DashCourse({
    required this.digest,
    required this.practice,
    required this.startedAt,
    required this.durationMs,
    required this.gates,
  });

  factory DashCourse.fromJson(Map<String, dynamic> j) => DashCourse(
    digest: j['digest'] as String,
    practice: j['practice'] as bool,
    startedAt: DateTime.parse(j['startedAt'] as String),
    durationMs: j['durationMs'] as int,
    gates: [
      for (final g in (j['gates'] as List).cast<Map<String, dynamic>>())
        DashGate.fromJson(g),
    ],
  );

  final String digest;
  final bool practice;
  final DateTime startedAt;
  final int durationMs;
  final List<DashGate> gates;
}

/// One tap: gate index, lane id and the time in the run, in milliseconds.
@immutable
class DashChoice {
  const DashChoice({
    required this.gate,
    required this.lane,
    required this.atMs,
  });

  final int gate;
  final String lane;
  final int atMs;

  Map<String, Object> toJson() => {'gate': gate, 'lane': lane, 'atMs': atMs};
}

/// The run clock and the taps. Pure: no timers, no widgets, so it is easy to test. Time comes in as elapsed
/// milliseconds; the player widget feeds it from a ticker.
class DashRun {
  DashRun(this.course);

  /// Taps are not accepted this soon after a gate opens (the server would not count them either).
  static const minReactionMs = 250;

  final DashCourse course;
  final Map<int, DashChoice> _choices = {};

  List<DashChoice> get choices =>
      _choices.values.toList()..sort((a, b) => a.gate.compareTo(b.gate));

  /// The gate whose window is open at [elapsedMs], or null during the countdown, between runs and after the last gate.
  DashGate? gateAt(int elapsedMs) {
    for (final g in course.gates) {
      if (elapsedMs >= g.opensAtMs && elapsedMs < g.closesAtMs) return g;
    }
    return null;
  }

  bool isFinished(int elapsedMs) => elapsedMs >= course.durationMs;

  /// True while the 3-2-1 countdown shows (before the first gate opens).
  bool inCountdown(int elapsedMs) =>
      course.gates.isNotEmpty && elapsedMs < course.gates.first.opensAtMs;

  /// The big number of the countdown: 3, 2, 1.
  int countdownNumber(int elapsedMs) {
    final left = course.gates.first.opensAtMs - elapsedMs;
    return (left / 1000).ceil().clamp(1, 3);
  }

  String? laneChosen(int gate) => _choices[gate]?.lane;

  /// Record a tap on [laneId] at [elapsedMs]. Returns false when it is not accepted: no open gate, already answered,
  /// too soon after the gate opened, or an unknown lane.
  bool choose(String laneId, int elapsedMs) {
    final g = gateAt(elapsedMs);
    if (g == null || _choices.containsKey(g.index)) return false;
    if (elapsedMs < g.opensAtMs + minReactionMs) return false;
    if (!g.lanes.any((l) => l.id == laneId)) return false;
    _choices[g.index] = DashChoice(
      gate: g.index,
      lane: laneId,
      atMs: elapsedMs,
    );
    return true;
  }

  /// How many gates have a tap. The server knows which were right; during the run the flame only shows "locked in".
  int get answeredCount => _choices.length;
}
