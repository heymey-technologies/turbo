import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import 'alerts_controller.dart' show alertsRepositoryProvider;
import 'push_messages.dart';

/// Push on this phone: its token, and the messages that arrive. The app plugs in Firebase when the build carries
/// Firebase values (apps/mobile, `firebase_push.dart`); every other build uses [NoopPushTokenSource].
abstract interface class PushTokenSource {
  /// `android` or `ios` (contract `RegisterPushTokenBody.platform`).
  String get platform;

  /// Whether this build can receive pushes at all.
  bool get available;

  /// The current token, or null when push is not available or the phone does not allow notifications.
  Future<String?> token();

  /// New tokens, when the phone replaces the old one.
  Stream<String> get refreshes;

  /// Throws this phone's token away, so nothing meant for the last account reaches it. Never throws.
  Future<void> forget();

  /// The push whose tap started the app, once.
  Future<PushMessage?> takeLaunchMessage();

  /// Pushes tapped while the app was running in the background.
  Stream<PushMessage> get opened;

  /// Pushes that arrive while the app is open. The phone shows nothing for these.
  Stream<PushMessage> get foreground;
}

class NoopPushTokenSource implements PushTokenSource {
  const NoopPushTokenSource();

  @override
  String get platform =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  @override
  bool get available => false;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get refreshes => const Stream.empty();

  @override
  Future<void> forget() async {}

  @override
  Future<PushMessage?> takeLaunchMessage() async => null;

  @override
  Stream<PushMessage> get opened => const Stream.empty();

  @override
  Stream<PushMessage> get foreground => const Stream.empty();
}

final pushTokenSourceProvider = Provider<PushTokenSource>(
  (ref) => const NoopPushTokenSource(),
);

/// Registers this device's push token after sign-in (U-notifications client: after the consent step).
class PushRegistrar {
  PushRegistrar(this._ref);

  final Ref _ref;

  /// Removes this phone's token before logout. Never throws: signing out must always work.
  Future<void> unregister() async {
    try {
      await _ref.read(pushUnregisterProvider)();
    } on Object {
      // The server also drops tokens that stop working.
    }
  }

  /// Returns true when a token was sent. Never throws: push is optional.
  Future<bool> registerIfAvailable() async {
    try {
      return await register(
        await _ref.read(pushTokenSourceProvider).token() ?? '',
      );
    } on Object {
      return false;
    }
  }

  /// Sends [token] to the server for the signed-in account. Returns true when it was sent; never throws.
  Future<bool> register(String token) async {
    if (token.isEmpty) return false;
    try {
      final deviceId = await _ref.read(deviceIdStoreProvider).deviceId();
      await _ref
          .read(alertsRepositoryProvider)
          .registerPushToken(
            deviceId: deviceId,
            platform: _ref.read(pushTokenSourceProvider).platform,
            token: token,
          );
      return true;
    } on Object {
      return false;
    }
  }
}

final pushUnregisterProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    final deviceId = await ref.read(deviceIdStoreProvider).deviceId();
    await ref.read(hmApiProvider).deletePushToken(deviceId);
  },
);

final pushRegistrarProvider = Provider<PushRegistrar>(PushRegistrar.new);
