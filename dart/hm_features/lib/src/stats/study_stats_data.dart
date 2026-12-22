// Study statistics (Phase 5): parsed, honest numbers for the stats screen. Every value comes from the server;
// nothing is estimated or filled in. Empty lists mean "nothing yet", never a made-up zero streak.
import 'package:flutter/foundation.dart';

int _int(Object? v) => v is num ? v.toInt() : 0;

/// Focus time for this week and this month, from `GET /v1/focus/stats`.
@immutable
class FocusTimeStats {
  const FocusTimeStats({
    required this.weekSeconds,
    required this.dailyGoalMinutes,
    required this.weekDays,
    required this.monthDays,
    required this.monthSubjects,
    required this.monthHours,
    required this.monthSessions,
  });

  final int weekSeconds;
  final int dailyGoalMinutes;

  /// Seven entries, Monday first.
  final List<({DateTime day, int seconds})> weekDays;
  final List<({DateTime day, int seconds})> monthDays;
  final List<({String subject, int seconds})> monthSubjects;

  /// 24 entries: focus seconds by the India-time hour sessions started.
  final List<int> monthHours;
  final int monthSessions;

  int get weekGoalSeconds => dailyGoalMinutes * 7 * 60;
  bool get weekGoalMet => weekSeconds > 0 && weekSeconds >= weekGoalSeconds;
  int get monthStudyDays => monthDays.where((d) => d.seconds > 0).length;

  static List<({DateTime day, int seconds})> _days(Object? raw) => [
    for (final d in (raw as List? ?? const []))
      if (d is Map && DateTime.tryParse('${d['day']}') != null)
        (day: DateTime.parse('${d['day']}'), seconds: _int(d['focusSeconds'])),
  ];

  factory FocusTimeStats.fromJson(
    Map<String, dynamic> week,
    Map<String, dynamic> month,
  ) {
    final goal = _int(week['goalMinutes']);
    final hours = [
      for (final h in (month['hours'] as List? ?? const [])) _int(h),
    ];
    return FocusTimeStats(
      weekSeconds: _int(week['focusSeconds']),
      dailyGoalMinutes: goal == 0 ? 600 : goal,
      weekDays: _days(week['days']),
      monthDays: _days(month['days']),
      monthSubjects: [
        for (final s in (month['subjects'] as List? ?? const []))
          if (s is Map && _int(s['focusSeconds']) > 0)
            (subject: '${s['subject']}', seconds: _int(s['focusSeconds'])),
      ],
      monthHours: hours.length == 24 ? hours : List.filled(24, 0),
      monthSessions: _int(month['sessions']),
    );
  }
}

/// A named part of the day and the hours it covers (India time, start inclusive).
typedef DayPart = ({String name, int from, int to});

const dayParts = <DayPart>[
  (name: 'Early morning', from: 4, to: 8),
  (name: 'Morning', from: 8, to: 12),
  (name: 'Afternoon', from: 12, to: 16),
  (name: 'Evening', from: 16, to: 20),
  (name: 'Night', from: 20, to: 28),
];

/// The part of the day with the most focus time this month, or null when there is none.
({DayPart part, int seconds})? bestDayPart(List<int> hours) {
  ({DayPart part, int seconds})? best;
  for (final p in dayParts) {
    var sum = 0;
    for (var h = p.from; h < p.to; h++) {
      sum += hours.length == 24 ? hours[h % 24] : 0;
    }
    if (sum > 0 && (best == null || sum > best.seconds)) {
      best = (part: p, seconds: sum);
    }
  }
  return best;
}

/// Practice answers per week, from `GET /v1/me/practice/trend`.
@immutable
class PracticeTrendStats {
  const PracticeTrendStats({
    required this.weeks,
    required this.totalAnswered,
    required this.totalCorrect,
    this.limitedToWeeks,
  });

  /// Set when the free plan shows only the latest weeks. Null: the full history.
  final int? limitedToWeeks;
  final List<({DateTime weekStart, int answered, int? accuracyPct})> weeks;
  final int totalAnswered;
  final int totalCorrect;

  int? get thisWeekAccuracy => weeks.isEmpty ? null : weeks.last.accuracyPct;
  int get thisWeekAnswered => weeks.isEmpty ? 0 : weeks.last.answered;

  factory PracticeTrendStats.fromJson(Map<String, dynamic> j) =>
      PracticeTrendStats(
        weeks: [
          for (final w in (j['weeks'] as List? ?? const []))
            if (w is Map && DateTime.tryParse('${w['weekStart']}') != null)
              (
                weekStart: DateTime.parse('${w['weekStart']}'),
                answered: _int(w['answered']),
                accuracyPct: w['accuracyPct'] is num
                    ? (w['accuracyPct'] as num).toInt()
                    : null,
              ),
        ],
        totalAnswered: _int(j['totalAnswered']),
        totalCorrect: _int(j['totalCorrect']),
        limitedToWeeks: j['limitedToWeeks'] is num
            ? (j['limitedToWeeks'] as num).toInt()
            : null,
      );
}

/// Submitted mocks with a score, oldest first (at most the last 8), from `GET /v1/me/mock-attempts`.
@immutable
class MockTrendStats {
  const MockTrendStats(this.scores);
  final List<({String title, double score, DateTime at})> scores;

  factory MockTrendStats.fromJson(Map<String, dynamic> j) {
    final all = [
      for (final a in (j['items'] as List? ?? const []))
        if (a is Map &&
            a['status'] == 'submitted' &&
            double.tryParse('${a['scoreDisplay']}') != null)
          (
            title: '${a['title']}',
            score: double.parse('${a['scoreDisplay']}'),
            at: DateTime.tryParse('${a['startedAt']}') ?? DateTime(2000),
          ),
    ]..sort((a, b) => a.at.compareTo(b.at));
    return MockTrendStats(all.length > 8 ? all.sublist(all.length - 8) : all);
  }
}

/// Lamps on the Study Map of the main exam.
@immutable
class LampCounts {
  const LampCounts({
    required this.lit,
    required this.gold,
    required this.total,
  });
  final int lit;
  final int gold;
  final int total;
}

/// "4h 05m" style for tiles.
String studyHours(int seconds) {
  final m = seconds ~/ 60;
  if (m < 60) return '${m}m';
  return '${m ~/ 60}h ${(m % 60).toString().padLeft(2, '0')}m';
}

/// "1.5" or "142" for a mock score.
String scoreText(double s) =>
    s == s.roundToDouble() ? s.toStringAsFixed(0) : s.toStringAsFixed(1);
