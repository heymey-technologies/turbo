import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/application/profile_controller.dart';
import '../../readiness/application/readiness_providers.dart';
import '../../readiness/domain/readiness_models.dart';
import '../../stats/study_stats_screen.dart';

/// The learner's own numbers on the Pro screen (release 2.1, item 12). Each one is null when it could not load,
/// so the screen shows what it has and never a made-up figure.
@immutable
class ProProgress {
  const ProProgress({
    this.lampsLit,
    this.lampsTotal,
    this.focusSecondsThisMonth,
    this.studyDaysThisMonth,
    this.mocksDone,
    this.accountDays,
    this.readinessLabel,
    this.lockedReadinessBars,
  });

  final int? lampsLit;
  final int? lampsTotal;
  final int? focusSecondsThisMonth;
  final int? studyDaysThisMonth;
  final int? mocksDone;

  /// Days since the account was made.
  final int? accountDays;

  /// The readiness label for the main exam (there is no overall percentage).
  final ReadinessLabelView? readinessLabel;

  /// Readiness bars hidden on the free plan; Pro shows them.
  final int? lockedReadinessBars;

  /// True when there is any real study to point to.
  bool get hasStudy =>
      (lampsLit ?? 0) > 0 ||
      (mocksDone ?? 0) > 0 ||
      (focusSecondsThisMonth ?? 0) > 0;
}

Future<T?> _orNull<T>(Future<T> f) async {
  try {
    return await f;
  } on Object {
    return null;
  }
}

final proProgressProvider = FutureProvider.autoDispose<ProProgress>((
  ref,
) async {
  final now = DateTime.now();
  final (me, lamps, focus, mocks, ready) = await (
    _orNull(ref.watch(meProvider.future)),
    _orNull(ref.watch(lampCountsProvider.future)),
    _orNull(ref.watch(focusTimeStatsProvider.future)),
    _orNull(ref.watch(mockTrendStatsProvider.future)),
    _orNull(ref.watch(readinessProvider.future)),
  ).wait;
  final created = me?.createdAt;
  return ProProgress(
    lampsLit: lamps?.lit,
    lampsTotal: lamps?.total,
    focusSecondsThisMonth: focus?.monthDays.fold<int>(
      0,
      (sum, d) => sum + d.seconds,
    ),
    studyDaysThisMonth: focus?.monthStudyDays,
    mocksDone: mocks?.scores.length,
    accountDays: created == null ? null : now.difference(created).inDays,
    readinessLabel: ready == null || ready.noEvidence ? null : ready.label,
    lockedReadinessBars: ready?.bars.where((b) => b.locked).length,
  );
});
