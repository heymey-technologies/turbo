import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notification permission as the phone reports it.
enum NotifyPermission {
  granted,
  denied,

  /// Not asked yet (Android 13+): the explainer may ask.
  prompt,

  /// No notifications on this platform (web, desktop, tests).
  unsupported,
}

/// Notifications on this phone (release 2.3, engagement step 6): the permission, the daily study reminder and
/// the route of a tapped notification.
abstract interface class DeviceNotifications {
  Future<NotifyPermission> permission();

  /// Shows the system prompt. Call only from the explainer, after the learner tapped "Turn on".
  Future<NotifyPermission> request();

  /// Opens the phone's notification settings for this app (after a refusal).
  Future<bool> openSettings();

  /// Schedules (or moves) the daily reminder to [minuteOfDay] India time. False when it could not.
  Future<bool> scheduleDaily({
    required int minuteOfDay,
    required String title,
    required String body,
    required String route,
  });

  Future<void> cancelDaily();

  /// The route of the notification that opened the app, once. Null when the app was opened normally.
  Future<String?> takeLaunchRoute();

  /// Routes of notifications tapped while the app is running.
  Stream<String> get taps;
}

class UnsupportedNotifications implements DeviceNotifications {
  const UnsupportedNotifications();

  @override
  Future<NotifyPermission> permission() async => NotifyPermission.unsupported;

  @override
  Future<NotifyPermission> request() async => NotifyPermission.unsupported;

  @override
  Future<bool> openSettings() async => false;

  @override
  Future<bool> scheduleDaily({
    required int minuteOfDay,
    required String title,
    required String body,
    required String route,
  }) async => false;

  @override
  Future<void> cancelDaily() async {}

  @override
  Future<String?> takeLaunchRoute() async => null;

  @override
  Stream<String> get taps => const Stream.empty();
}

/// Android, over the "app.heymey/notify" channel (MainActivity, ReminderReceiver).
class AndroidNotifications implements DeviceNotifications {
  AndroidNotifications() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'tap' && call.arguments is String) {
        _taps.add(call.arguments as String);
      }
      return null;
    });
  }

  static const _channel = MethodChannel('app.heymey/notify');
  final _taps = StreamController<String>.broadcast();

  Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static NotifyPermission _parse(String? v) => switch (v) {
    'granted' => NotifyPermission.granted,
    'denied' => NotifyPermission.denied,
    'prompt' => NotifyPermission.prompt,
    _ => NotifyPermission.unsupported,
  };

  @override
  Future<NotifyPermission> permission() async =>
      _parse(await _call<String>('permission'));

  @override
  Future<NotifyPermission> request() async =>
      _parse(await _call<String>('request'));

  @override
  Future<bool> openSettings() async =>
      await _call<bool>('openSettings') ?? false;

  @override
  Future<bool> scheduleDaily({
    required int minuteOfDay,
    required String title,
    required String body,
    required String route,
  }) async =>
      await _call<bool>('scheduleDaily', {
        'minute': minuteOfDay,
        'title': title,
        'body': body,
        'route': route,
      }) ??
      false;

  @override
  Future<void> cancelDaily() async => _call<bool>('cancelDaily');

  @override
  Future<String?> takeLaunchRoute() => _call<String>('takeLaunchRoute');

  @override
  Stream<String> get taps => _taps.stream;
}

final deviceNotificationsProvider = Provider<DeviceNotifications>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? AndroidNotifications()
      : const UnsupportedNotifications(),
);

/// The reminder's words. Plain and specific; no guilt, no streak talk.
const reminderTitle = 'Time for your study session';
const reminderBody = 'Your next step is ready. Even 2 minutes counts.';

/// "7:30 pm" for a minute of the day.
String formatReminderTime(int minute) {
  final h = minute ~/ 60;
  final m = minute % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'am' : 'pm'}';
}

/// True for routes a notification may open: app paths only, never a web link.
bool isSafeRoute(String route) =>
    route.startsWith('/') && !route.startsWith('//') && !route.contains('://');
