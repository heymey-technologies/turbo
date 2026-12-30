// The token API is the one the server sends to (`token` in fcm-sender.ts). Its replacement, registration by
// installation id, needs a different server field and turns tokens off, so both sides would have to move together.
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:hm_features/hm_features.dart';

/// Push through Firebase Cloud Messaging. Off unless the build carries all four `--dart-define=FIREBASE_*` values,
/// so no google-services.json and no Gradle plugin are needed. `android/app/build.gradle.kts` reads the same four, for
/// the messages Android handles while the app is closed. No Firebase Analytics, no advertising id.
PushTokenSource pushTokenSourceFromEnvironment() => pushTokenSourceFor(
  apiKey: const String.fromEnvironment('FIREBASE_API_KEY'),
  appId: const String.fromEnvironment('FIREBASE_APP_ID'),
  senderId: const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
  projectId: const String.fromEnvironment('FIREBASE_PROJECT_ID'),
);

@visibleForTesting
PushTokenSource pushTokenSourceFor({
  required String apiKey,
  required String appId,
  required String senderId,
  required String projectId,
  bool web = kIsWeb,
}) {
  // Android only for now: iPhone needs an APNs key, and the web app has no service worker for it.
  final supported = !web && defaultTargetPlatform == TargetPlatform.android;
  final complete = ![apiKey, appId, senderId, projectId].contains('');
  if (!supported || !complete) return const NoopPushTokenSource();
  return FirebasePushSource(
    FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
    ),
  );
}

class FirebasePushSource implements PushTokenSource {
  FirebasePushSource(this._options);

  final FirebaseOptions _options;

  /// Null when Firebase cannot start on this phone (no Play services, wrong values): push is then simply off.
  late final Future<FirebaseMessaging?> _messaging = _start();

  Future<FirebaseMessaging?> _start() async {
    try {
      await Firebase.initializeApp(options: _options);
      return FirebaseMessaging.instance;
    } on Object {
      return null;
    }
  }

  /// Token work runs one step at a time, so a sign-out can never delete the token of the next sign-in.
  Future<void> _last = Future.value();

  Future<T?> _inTurn<T>(Future<T?> Function(FirebaseMessaging m) step) {
    final result = _last.then((_) async {
      final m = await _messaging;
      if (m == null) return null;
      try {
        return await step(m).timeout(const Duration(seconds: 20));
      } on Object {
        return null;
      }
    });
    _last = result;
    return result;
  }

  Stream<T> _stream<T>(Stream<T> Function(FirebaseMessaging m) of) async* {
    final m = await _messaging;
    if (m != null) yield* of(m);
  }

  @override
  String get platform => 'android';

  @override
  bool get available => true;

  @override
  Future<String?> token() => _inTurn((m) async {
    // No token leaves the phone until the learner allows notifications.
    final s = await m.getNotificationSettings();
    if (s.authorizationStatus != AuthorizationStatus.authorized) return null;
    return m.getToken();
  });

  @override
  Stream<String> get refreshes => _stream((m) => m.onTokenRefresh);

  @override
  Future<void> forget() => _inTurn<void>((m) async {
    await m.getInitialMessage(); // A tap meant for the last account.
    await m.deleteToken();
  });

  @override
  Future<PushMessage?> takeLaunchMessage() async {
    try {
      final m = await (await _messaging)?.getInitialMessage();
      return m == null ? null : _read(m);
    } on Object {
      return null;
    }
  }

  @override
  Stream<PushMessage> get opened =>
      _stream((_) => FirebaseMessaging.onMessageOpenedApp).map(_read);

  @override
  Stream<PushMessage> get foreground =>
      _stream((_) => FirebaseMessaging.onMessage).map(_read);

  static PushMessage _read(RemoteMessage m) => PushMessage.fromData(
    m.data,
    title: m.notification?.title,
    body: m.notification?.body,
  );
}
