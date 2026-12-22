import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import 'progress_controller.dart';

/// The trophy catalogue with my real progress (r22). Everything comes from the server's database; the app holds no
/// list of trophies of its own.
@immutable
class TrophyItemView {
  const TrophyItemView({
    required this.code,
    required this.title,
    required this.description,
    required this.hint,
    required this.tier,
    required this.rewardPoints,
    required this.celebrated,
    this.current,
    this.target,
    this.unlockedAt,
  });

  factory TrophyItemView.fromJson(Map<String, dynamic> j) {
    final progress = j['progress'];
    return TrophyItemView(
      code: j['code'] as String,
      title: j['title'] as String,
      description: j['description'] as String,
      hint: j['hint'] as String,
      tier: j['tier'] as String,
      rewardPoints: (j['rewardPoints'] as num?)?.toInt() ?? 0,
      celebrated: j['celebrated'] == true,
      current: progress is Map ? (progress['current'] as num).toInt() : null,
      target: progress is Map ? (progress['target'] as num).toInt() : null,
      unlockedAt: j['unlockedAt'] == null
          ? null
          : DateTime.parse(j['unlockedAt'] as String),
    );
  }

  final String code;
  final String title;
  final String description;
  final String hint;

  /// bronze | silver | gold
  final String tier;

  /// Points paid once on unlock. 0 means a badge only.
  final int rewardPoints;
  final bool celebrated;

  /// Null for trophies awarded for a single event (no bar to draw).
  final int? current;
  final int? target;
  final DateTime? unlockedAt;

  bool get unlocked => unlockedAt != null;
  bool get hasProgress => current != null && target != null;

  /// 0..1 for the bar.
  double get fraction => hasProgress && target! > 0
      ? (current! / target!).clamp(0, 1).toDouble()
      : 0;
}

@immutable
class TrophyListView {
  const TrophyListView({required this.items});

  factory TrophyListView.fromJson(Map<String, dynamic> j) => TrophyListView(
    items: [
      for (final t in (j['items'] as List? ?? const []))
        TrophyItemView.fromJson(Map<String, dynamic>.from(t as Map)),
    ],
  );

  final List<TrophyItemView> items;

  int get unlockedCount => items.where((t) => t.unlocked).length;
}

final trophyListProvider = FutureProvider.autoDispose<TrophyListView>(
  (ref) async =>
      TrophyListView.fromJson(await ref.watch(hmApiProvider).listMyTrophies()),
);

/// How often the app re-reads progress while open, to notice trophies unlocked by activity that happened elsewhere
/// (a follower, a post, a mock finished on another screen).
const trophyCheckEvery = Duration(minutes: 5);

/// Finds trophies the app has not celebrated yet and tells the server they were shown. [onUnlocked] gets the titles,
/// in the order they were earned, and should show the celebration. Marking happens only after it was handed over, so
/// a crash never loses a celebration and a repeat never shows one twice.
class TrophyCelebrator {
  TrophyCelebrator(this._ref);

  final Ref _ref;
  var _busy = false;

  Future<void> check(
    Future<void> Function(List<String> titles) onUnlocked,
  ) async {
    if (_busy) return;
    _busy = true;
    try {
      final p = await _ref.read(hmApiProvider).getMyProgress();
      final fresh = [
        for (final t in (p['trophies'] as List? ?? const []))
          if ((t as Map)['celebrated'] == false) t['title'] as String,
      ];
      if (fresh.isEmpty) return;
      await onUnlocked(fresh);
      await _ref.read(hmApiProvider).markTrophiesSeen();
      _ref
        ..invalidate(myProgressProvider)
        ..invalidate(trophyListProvider);
    } on Object {
      // Best effort: the Trophies screen shows everything unlocked anyway.
    } finally {
      _busy = false;
    }
  }
}

final trophyCelebratorProvider = Provider<TrophyCelebrator>(
  TrophyCelebrator.new,
);
