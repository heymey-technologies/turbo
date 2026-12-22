import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../engage/application/analytics.dart';
import '../../limits/limits_models.dart';
import '../../limits/limits_providers.dart';
import '../../limits/pro_promo.dart';
import '../../limits/pro_upsell.dart' show gameActiveProvider;
import '../../profile/application/profile_controller.dart';
import '../../stats/study_stats_screen.dart';
import '../domain/earned_moment.dart';

/// The Desk flag that switches the whole feature. Off means nothing here shows and the older quiet Pro tile
/// stays as it was. The server must list it in the public app config (see `docs/growth/pro-conversion.md`).
const proNudgesFlag = 'growth.pro_nudges';

/// Whether the Desk flag is on. Missing or unreachable means off, so a fault can never switch nudges on.
final proNudgesEnabledProvider = FutureProvider<bool>((ref) async {
  try {
    final j = await ref.watch(hmApiProvider).appVersion();
    final flags = j['flags'];
    return flags is Map && flags[proNudgesFlag] == true;
  } on Object {
    return false;
  }
});

const _storeKey = 'hm.pro_nudge.v1';
const _maxDays = 60;
const _seenFor = Duration(days: 7);

/// What is kept on this phone: when a nudge last showed, "Not now" taps, shown triggers, study days and the
/// locked things the learner saw. No personal data, nothing leaves the device.
class ProNudgeData {
  const ProNudgeData({
    this.lastShownAt,
    this.lastDismissedAt,
    this.dismissCount = 0,
    this.shown = const {},
    this.days = const [],
    this.seen = const {},
  });

  final DateTime? lastShownAt;
  final DateTime? lastDismissedAt;
  final int dismissCount;
  final Set<EarnedTrigger> shown;

  /// India days (`2026-12-08`) on which the learner opened Today, newest last.
  final List<String> days;
  final Map<EarnedTrigger, DateTime> seen;

  ProNudgeData copyWith({
    DateTime? lastShownAt,
    DateTime? lastDismissedAt,
    int? dismissCount,
    Set<EarnedTrigger>? shown,
    List<String>? days,
    Map<EarnedTrigger, DateTime>? seen,
  }) => ProNudgeData(
    lastShownAt: lastShownAt ?? this.lastShownAt,
    lastDismissedAt: lastDismissedAt ?? this.lastDismissedAt,
    dismissCount: dismissCount ?? this.dismissCount,
    shown: shown ?? this.shown,
    days: days ?? this.days,
    seen: seen ?? this.seen,
  );

  Map<String, Object?> toJson() => {
    'lastShownAt': lastShownAt?.toUtc().toIso8601String(),
    'lastDismissedAt': lastDismissedAt?.toUtc().toIso8601String(),
    'dismissCount': dismissCount,
    'shown': [for (final t in shown) t.name],
    'days': days,
    'seen': {
      for (final e in seen.entries)
        e.key.name: e.value.toUtc().toIso8601String(),
    },
  };

  static EarnedTrigger? _trigger(Object? n) {
    for (final t in EarnedTrigger.values) {
      if (t.name == n) return t;
    }
    return null;
  }

  static ProNudgeData fromJson(Object? j) {
    if (j is! Map) return const ProNudgeData();
    final seen = <EarnedTrigger, DateTime>{};
    final rawSeen = j['seen'];
    if (rawSeen is Map) {
      for (final e in rawSeen.entries) {
        final t = _trigger(e.key);
        final at = DateTime.tryParse('${e.value}');
        if (t != null && at != null) seen[t] = at;
      }
    }
    return ProNudgeData(
      lastShownAt: DateTime.tryParse('${j['lastShownAt']}'),
      lastDismissedAt: DateTime.tryParse('${j['lastDismissedAt']}'),
      dismissCount: (j['dismissCount'] as num?)?.toInt() ?? 0,
      shown: {for (final n in (j['shown'] as List? ?? const [])) ?_trigger(n)},
      days: [for (final d in (j['days'] as List? ?? const [])) '$d'],
      seen: seen,
    );
  }
}

/// Reads and writes [ProNudgeData]. A storage failure never blocks a screen; the nudge just does not show.
class ProNudgeController extends AsyncNotifier<ProNudgeData> {
  @override
  Future<ProNudgeData> build() async {
    try {
      final raw = await ref.read(secureKeyValueProvider).read(_storeKey);
      return raw == null
          ? const ProNudgeData()
          : ProNudgeData.fromJson(jsonDecode(raw));
    } on Object {
      return const ProNudgeData();
    }
  }

  Future<void> _save(ProNudgeData d) async {
    state = AsyncData(d);
    try {
      await ref
          .read(secureKeyValueProvider)
          .write(_storeKey, jsonEncode(d.toJson()));
    } on Object {
      // Kept in memory for this run.
    }
  }

  /// Counts today as a study day, once.
  Future<void> markActiveToday() async {
    final d = await future;
    final today = istDayOf(ref.read(clockProvider)());
    if (d.days.contains(today)) return;
    final days = [...d.days, today];
    await _save(
      d.copyWith(
        days: days.length > _maxDays
            ? days.sublist(days.length - _maxDays)
            : days,
      ),
    );
  }

  /// A screen calls this when the learner actually saw a locked thing, for example older paper years.
  Future<void> recordSeen(EarnedTrigger t) async {
    final d = await future;
    await _save(d.copyWith(seen: {...d.seen, t: ref.read(clockProvider)()}));
  }

  /// The card is on screen. This uses today's one nudge and marks the trigger as told.
  Future<void> markShown(EarnedTrigger t) async {
    final d = await future;
    await _save(
      d.copyWith(
        lastShownAt: ref.read(clockProvider)(),
        shown: {
          ...d.shown,
          t,
          if (t == EarnedTrigger.lamp5) EarnedTrigger.lamp3,
        },
      ),
    );
  }

  /// "Not now": remembered, one tap, no questions.
  Future<void> dismiss() async {
    final d = await future;
    final now = ref.read(clockProvider)();
    final h = _history(d, null);
    await _save(
      d.copyWith(lastDismissedAt: now, dismissCount: nextDismissCount(h, now)),
    );
  }
}

final proNudgeDataProvider =
    AsyncNotifierProvider<ProNudgeController, ProNudgeData>(
      ProNudgeController.new,
    );

NudgeHistory _history(ProNudgeData d, DateTime? installedAt) => NudgeHistory(
  installedAt: installedAt,
  lastShownAt: d.lastShownAt,
  lastDismissedAt: d.lastDismissedAt,
  dismissCount: d.dismissCount,
  shown: d.shown,
);

/// Records a locked thing the learner saw, for the earned-moment engine. Never throws.
void recordEarnedSeen(WidgetRef ref, EarnedTrigger t) {
  try {
    unawaited(ref.read(proNudgeDataProvider.notifier).recordSeen(t));
  } on Object {
    // A nudge helper must never break a screen.
  }
}

/// The nudge to show on Today right now, or null. Waits for the flag, the profile and the plan.
final proNudgeMomentProvider = FutureProvider.autoDispose<EarnedMoment?>((
  ref,
) async {
  if (!await ref.watch(proNudgesEnabledProvider.future)) return null;
  final me = await ref.watch(meProvider.future);
  final data = await ref.watch(proNudgeDataProvider.future);
  final eligible = ref.watch(proPromoEligibleProvider);
  final now = ref.read(clockProvider)();
  final ctx = NudgeContext(
    flagOn: true,
    isPro: false,
    isMinor: me.isMinor,
    isGuest: me.isGuest,
    calmMode: me.calmMode,
    inQuietActivity: ref.watch(gameActiveProvider),
  );
  // Not eligible means Pro, a guest, an under-18 account or a plan still loading: no nudge.
  if (!eligible) return null;
  final history = _history(data, me.createdAt);
  // Cheap caps first: no network call for someone who is quiet anyway.
  if (!nudgeCapsAllow(ctx: ctx, history: history, now: now)) return null;

  final limits = await _orNull(ref.watch(myLimitsProvider.future));
  final lamps = await _orNull(ref.watch(lampCountsProvider.future));
  final mocks = await _orNull(ref.watch(mockTrendStatsProvider.future));
  final reached = <String>{
    for (final l in limits?.limits ?? const <FeatureLimitView>[])
      if (l.limit != null && l.reached && l.proFeature) l.feature,
  };
  final seen = <EarnedTrigger>{
    for (final e in data.seen.entries)
      if (now.difference(e.value) <= _seenFor) e.key,
  };
  final signals = EarnedSignals(
    activeDays: data.days.length,
    lampsLit: lamps?.lit ?? 0,
    reachedLimits: reached,
    seenLocked: seen,
    firstMockDone: (mocks?.scores.length ?? 0) > 0,
    practiceCap: limits?.of('practice')?.limit,
    mistakesCap: limits?.of('mistakes')?.limit,
  );
  return pickEarnedMoment(
    ctx: ctx,
    signals: signals,
    history: history,
    now: now,
  );
});

Future<T?> _orNull<T>(Future<T> f) async {
  try {
    return await f;
  } on Object {
    return null;
  }
}

/// Plain analytics names. Sent only after consent, by the shared client, with no personal data.
abstract final class ProNudgeEv {
  static const shown = 'pro_nudge_shown';
  static const opened = 'pro_nudge_opened';
  static const dismissed = 'pro_nudge_dismissed';
  static const downsellShown = 'pro_downsell_shown';
  static const downsellTaken = 'pro_downsell_taken';
  static const downsellKept = 'pro_downsell_kept';
}

/// Records one nudge event through the consent-gated analytics client (no-op without consent or for minors).
void trackNudge(WidgetRef ref, String name, [String? kind]) =>
    track(ref, name, {'kind': ?kind});

/// Whether the one-time downsell step was already shown in this app session, so it never repeats a loop.
class DownsellShown extends Notifier<bool> {
  @override
  bool build() => false;

  void mark() => state = true;
}

final downsellShownProvider = NotifierProvider<DownsellShown, bool>(
  DownsellShown.new,
);
