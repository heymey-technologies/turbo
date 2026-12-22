import 'package:flutter/foundation.dart';

/// One capped feature from `GET /v1/me/limits` (contract `FeatureLimit`). `limit == null` means no cap.
@immutable
class FeatureLimitView {
  const FeatureLimitView({
    required this.feature,
    required this.limit,
    required this.used,
    required this.period,
    required this.reached,
    this.resetsAt,
    this.proFeature = true,
  });

  factory FeatureLimitView.fromJson(Map<String, dynamic> j) => FeatureLimitView(
    feature: j['feature'] as String,
    limit: (j['limit'] as num?)?.toInt(),
    used: (j['used'] as num?)?.toInt() ?? 0,
    period: j['period'] as String? ?? 'day',
    reached: j['reached'] as bool? ?? false,
    resetsAt: j['resetsAt'] == null
        ? null
        : DateTime.tryParse('${j['resetsAt']}'),
    proFeature: j['proFeature'] as bool? ?? true,
  );

  /// From the `details` of a `LIMIT_REACHED` error: { feature, limit, used, resetsAt, proFeature }.
  factory FeatureLimitView.fromError(Map<String, Object?> d) =>
      FeatureLimitView(
        feature: '${d['feature']}',
        limit: (d['limit'] as num?)?.toInt(),
        used: (d['used'] as num?)?.toInt() ?? 0,
        period: d['resetsAt'] == null ? 'total' : 'day',
        reached: true,
        resetsAt: d['resetsAt'] == null
            ? null
            : DateTime.tryParse('${d['resetsAt']}'),
        proFeature: d['proFeature'] as bool? ?? true,
      );

  final String feature;
  final int? limit;
  final int used;
  final String period;
  final bool reached;
  final DateTime? resetsAt;
  final bool proFeature;
}

@immutable
class MyLimitsView {
  const MyLimitsView({
    required this.pro,
    required this.level,
    required this.levelGate,
    required this.limits,
  });

  factory MyLimitsView.fromJson(Map<String, dynamic> j) => MyLimitsView(
    pro: j['pro'] as bool? ?? false,
    level: (j['level'] as num?)?.toInt() ?? 1,
    levelGate: (j['levelGate'] as num?)?.toInt() ?? 10,
    limits: [
      for (final l in (j['limits'] as List? ?? const []))
        FeatureLimitView.fromJson(Map<String, dynamic>.from(l as Map)),
    ],
  );

  final bool pro;
  final int level;
  final int levelGate;
  final List<FeatureLimitView> limits;

  FeatureLimitView? of(String feature) {
    for (final l in limits) {
      if (l.feature == feature) return l;
    }
    return null;
  }
}

/// The Asia/Kolkata calendar day of `at` ("2026-12-04"). The sheet is shown once per IST day, like the server's day.
String istDayOf(DateTime at) {
  final ist = at.toUtc().add(const Duration(hours: 5, minutes: 30));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${ist.year}-${two(ist.month)}-${two(ist.day)}';
}

/// True when the Pro sheet may open: not in the middle of a question, and not already shown today for this feature.
bool shouldShowProSheet({
  required String? shownOnIstDay,
  required DateTime now,
  bool midQuestion = false,
}) => !midQuestion && shownOnIstDay != istDayOf(now);

/// Plain, honest words for limits. No timers, no pressure, no numbers the server did not send.
abstract final class LimitsCopy {
  static const notNow = 'Not now';
  static const seePro = 'See Pro';

  /// "12 of 15 today", "1 of 1 this week". Null when there is no cap, so Pro shows nothing.
  static String? usageLine(FeatureLimitView? l) {
    final cap = l?.limit;
    if (l == null || cap == null) return null;
    final when = switch (l.period) {
      'day' => ' today',
      'week' => ' this week',
      _ => '',
    };
    final shown = l.used > cap ? cap : l.used;
    return '$shown of $cap$when';
  }

  static String sheetTitle(FeatureLimitView l) => switch (l.feature) {
    'practice' => "You've used today's practice.",
    'mocks' => "You've used this week's free full mock.",
    'mistakes' => 'Older mistakes are kept for you.',
    'ai_doubt' => "You've used today's AI doubt help.",
    'tracks' => 'The free plan follows one exam.',
    'listen' => 'Listen is part of Pro.',
    'squad_size' => 'This squad is full on the free plan.',
    'pyq_years' => 'Older paper years are in Pro.',
    _ => "You've used what the free plan includes.",
  };

  static String sheetBody(FeatureLimitView l) {
    if (l.feature == 'listen') {
      return 'Reading every lesson stays free. Pro adds Listen, so you can hear a lesson read aloud. '
          'Your Study Map, focus timer and plan stay open either way.';
    }
    final opens = switch (l.period) {
      'day' => 'More open tomorrow at 12 AM.',
      'week' => 'It opens again on Monday.',
      _ => 'Nothing you have earned is taken away.',
    };
    return '$opens Pro removes the limit. Your Study Map, lessons, '
        'focus timer and plan stay open either way.';
  }

  /// Said before the limit is reached, so it never comes as a surprise.
  static String? levelGateBanner({
    required bool pro,
    required int level,
    required int levelGate,
    required FeatureLimitView? practice,
  }) {
    final cap = practice?.limit;
    if (pro || cap == null) return null;
    final from = levelGate + 1;
    if (level > levelGate) {
      return 'From level $from, the free plan includes $cap '
          'practice questions a day. Pro has no limit.';
    }
    return 'Up to level $levelGate, the free plan includes $cap '
        'practice questions a day. From level $from a smaller daily amount applies.';
  }

  static String mistakesNote(FeatureLimitView l) =>
      'Your latest ${l.limit} mistakes are open. Older ones are kept, '
      'and Pro opens all of them.';
}
