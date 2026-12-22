import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import 'progress_controller.dart';

/// Today's daily chest status (contract `ChestState.status`).
enum ChestStatus { ready, opened, studyFirst }

/// One line of the chest's public odds.
@immutable
class ChestPrizeView {
  const ChestPrizeView({required this.points, required this.chancePercent});

  final int points;
  final double chancePercent;

  /// "50%" or "2.5%".
  String get chanceLabel {
    final whole = chancePercent == chancePercent.roundToDouble();
    return '${whole ? chancePercent.round() : chancePercent.toStringAsFixed(1)}%';
  }
}

/// `GET /v1/me/chest` and `POST /v1/me/chest/open` (plan v2 section 5). The server decides the
/// status and draws the prize; the app only shows it.
@immutable
class ChestView {
  const ChestView({
    required this.day,
    required this.status,
    required this.rewardPoints,
    required this.odds,
  });

  factory ChestView.fromJson(Map<String, dynamic> j) => ChestView(
    day: j['day'] as String,
    status: switch (j['status'] as String) {
      'ready' => ChestStatus.ready,
      'opened' => ChestStatus.opened,
      _ => ChestStatus.studyFirst,
    },
    rewardPoints: j['rewardPoints'] as int?,
    odds: [
      for (final o in (j['odds'] as List).cast<Map<String, dynamic>>())
        ChestPrizeView(
          points: o['points'] as int,
          chancePercent: (o['chancePercent'] as num).toDouble(),
        ),
    ],
  );

  final String day;
  final ChestStatus status;
  final int? rewardPoints;
  final List<ChestPrizeView> odds;
}

final chestProvider = FutureProvider.autoDispose<ChestView>(
  (ref) async => ChestView.fromJson(await ref.watch(hmApiProvider).getChest()),
);

/// Opens today's chest on the server. Overridden in tests.
final chestOpenerProvider = Provider<Future<ChestView> Function()>(
  (ref) =>
      () async => ChestView.fromJson(await ref.read(hmApiProvider).openChest()),
);

/// Opens the chest, then refreshes the chest and the Points balance.
Future<ChestView> openTodaysChest(WidgetRef ref) async {
  final v = await ref.read(chestOpenerProvider)();
  ref
    ..invalidate(chestProvider)
    ..invalidate(myProgressProvider);
  return v;
}
