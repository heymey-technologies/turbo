import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../alerts/application/alerts_controller.dart'
    show alertsRepositoryProvider;
import '../../shell/shell_chrome.dart' show badgesProvider;
import '../../alerts/domain/alert_models.dart' show AlertSettingsView;
import '../domain/social_models.dart';

/// The in-app inbox (r22): new followers and, later, other things worth telling a learner.
@immutable
class NoticesState {
  const NoticesState({
    this.items = const [],
    this.nextCursor,
    this.unread = 0,
    this.loadingMore = false,
  });

  final List<NoticeView> items;
  final String? nextCursor;
  final int unread;
  final bool loadingMore;

  bool get hasMore => nextCursor != null;
}

class NoticesController extends AsyncNotifier<NoticesState> {
  @override
  Future<NoticesState> build() async {
    final page = NoticePageView.fromJson(
      await ref.read(hmApiProvider).listMyNotices(),
    );
    return NoticesState(
      items: page.items,
      nextCursor: page.nextCursor,
      unread: page.unread,
    );
  }

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || cur.loadingMore) return;
    state = AsyncData(
      NoticesState(
        items: cur.items,
        nextCursor: cur.nextCursor,
        unread: cur.unread,
        loadingMore: true,
      ),
    );
    try {
      final page = NoticePageView.fromJson(
        await ref.read(hmApiProvider).listMyNotices(cursor: cur.nextCursor),
      );
      if (!ref.mounted) return;
      state = AsyncData(
        NoticesState(
          items: [...cur.items, ...page.items],
          nextCursor: page.nextCursor,
          unread: page.unread,
        ),
      );
    } on Object {
      if (ref.mounted) {
        state = AsyncData(
          NoticesState(
            items: cur.items,
            nextCursor: cur.nextCursor,
            unread: cur.unread,
          ),
        );
      }
    }
  }

  /// The learner has seen the inbox: mark it read on the server and clear the badge. Never throws; the next poll
  /// brings the server's count back if this did not reach it.
  Future<void> markAllRead() async {
    final cur = state.value;
    if (cur == null || cur.unread == 0) return;
    try {
      await ref.read(hmApiProvider).markNoticesRead();
      if (ref.mounted) {
        state = AsyncData(
          NoticesState(
            items: [for (final n in cur.items) n.asRead()],
            nextCursor: cur.nextCursor,
          ),
        );
        unawaited(ref.read(badgesProvider.notifier).refresh());
      }
    } on Object {
      // Keep the unread dots; the learner can open the inbox again.
    }
  }
}

final noticesProvider =
    AsyncNotifierProvider.autoDispose<NoticesController, NoticesState>(
      NoticesController.new,
    );

// ------------------------------------------------------------------ local notification while the app is open

/// Shows a notification on the phone itself. Used only while the app is in the foreground: with the app closed the
/// push does this job. Never throws; a phone without support or permission simply shows nothing.
abstract interface class LocalNotifier {
  Future<void> show({
    required int id,
    required String title,
    required String body,
  });
}

class NoopLocalNotifier implements LocalNotifier {
  const NoopLocalNotifier();

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {}
}

/// Android: a plain system notification through the "app.heymey/notify" channel (MainActivity).
class MethodChannelLocalNotifier implements LocalNotifier {
  const MethodChannelLocalNotifier();

  static const _channel = MethodChannel('app.heymey/notify');

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<bool>('show', {
        'id': id,
        'title': title,
        'body': body,
      });
    } on MissingPluginException {
      // No native side on this platform.
    } on PlatformException {
      // Permission refused or notifications off: the inbox still has it.
    }
  }
}

final localNotifierProvider = Provider<LocalNotifier>(
  (ref) => const MethodChannelLocalNotifier(),
);

/// Turns a new unread inbox row into a local notification while the app is open. The first look only records what is
/// already there (those arrived while the app was closed, and the push covered them); after that each unread row is
/// shown once. Honours the "New followers" switch in Alert settings.
class NoticeAlerter {
  NoticeAlerter(this._ref);

  final Ref _ref;
  final _seen = <String>{};
  var _primed = false;

  /// Nothing was unread at the first look, so everything that arrives from now on is new.
  void primeEmpty() => _primed = true;

  Future<void> check() async {
    try {
      final page = NoticePageView.fromJson(
        await _ref.read(hmApiProvider).listMyNotices(),
      );
      final fresh = [
        for (final n in page.items)
          if (!n.read && !_seen.contains(n.id)) n,
      ];
      final wasPrimed = _primed;
      _primed = true;
      for (final n in fresh) {
        _seen.add(n.id);
      }
      if (!wasPrimed || fresh.isEmpty) return;
      final settings = await _ref.read(alertsRepositoryProvider).settings();
      if (!settings.socialAlerts ||
          _inQuietHours(settings, _ref.read(nowProvider)())) {
        return;
      }
      final notifier = _ref.read(localNotifierProvider);
      for (final n in fresh.reversed) {
        await notifier.show(
          id: n.id.hashCode & 0x7fffffff,
          title: n.title,
          body: n.body,
        );
      }
    } on Object {
      // Best effort: the inbox and the badge still show it.
    }
  }
}

/// The clock, so tests can pin the time of day.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Quiet hours are in India time (the same window the server uses for pushes). A window that crosses midnight
/// (22:00 to 07:00) is handled; start equal to end means no window.
bool _inQuietHours(AlertSettingsView s, DateTime now) {
  if (!s.quietEnabled || s.quietStartMinute == s.quietEndMinute) return false;
  final ist = now.toUtc().add(const Duration(hours: 5, minutes: 30));
  final minute = ist.hour * 60 + ist.minute;
  return s.quietStartMinute < s.quietEndMinute
      ? minute >= s.quietStartMinute && minute < s.quietEndMinute
      : minute >= s.quietStartMinute || minute < s.quietEndMinute;
}

final noticeAlerterProvider = Provider<NoticeAlerter>(NoticeAlerter.new);
