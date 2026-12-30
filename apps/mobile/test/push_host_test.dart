import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heymey_mobile/main.dart';
import 'package:heymey_mobile/src/push/firebase_push.dart';
import 'package:heymey_mobile/src/router.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';

class _Source extends NoopPushTokenSource {
  final refreshed = StreamController<String>.broadcast();
  final tapped = StreamController<PushMessage>.broadcast();
  final arrived = StreamController<PushMessage>.broadcast();
  PushMessage? launch;
  var forgotten = 0;

  @override
  bool get available => true;
  @override
  String get platform => 'android';
  @override
  Future<String?> token() async => 'first';
  @override
  Stream<String> get refreshes => refreshed.stream;
  @override
  Stream<PushMessage> get opened => tapped.stream;
  @override
  Stream<PushMessage> get foreground => arrived.stream;
  @override
  Future<void> forget() async => forgotten++;
  @override
  Future<PushMessage?> takeLaunchMessage() async {
    final m = launch;
    launch = null;
    return m;
  }
}

class _Device extends UnsupportedNotifications {
  String? launch;
  final tapped = StreamController<String>.broadcast();
  @override
  Stream<String> get taps => tapped.stream;
  @override
  Future<String?> takeLaunchRoute() async {
    final r = launch;
    launch = null;
    return r;
  }
}

class _Alerts implements AlertsRepository {
  final tokens = <String>[];
  @override
  Future<void> registerPushToken({
    required String deviceId,
    required String platform,
    required String token,
  }) async => tokens.add('$platform:$token');
  @override
  dynamic noSuchMethod(Invocation i) => throw const HmApiException('X', 'x');
}

class _Mock extends ExamHallController {
  _Mock(this._phase);
  final ExamPhase _phase;
  @override
  ExamHallState build() => ExamHallState(phase: _phase);
  @override
  Future<void> checkResume() async {}
}

void main() {
  late _Source source;
  late _Device device;
  late _Alerts alerts;
  setUp(() {
    source = _Source();
    device = _Device();
    alerts = _Alerts();
  });

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    bool signedIn = true,
    ExamPhase? mock,
  }) async {
    // Not a first visit, so the "How HeyMey works" guide does not open over Today.
    final keys = MemoryKeyValue()..values[GuideKeys.seen] = '1';
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          tokenStoreProvider.overrideWithValue(
            MemoryTokenStore(
              signedIn
                  ? StoredTokens(
                      accessToken: 'a',
                      refreshToken: 'r-aaaaaaaaaaaaaaaaaaa',
                      accessTokenExpiresAt: DateTime.utc(2099),
                    )
                  : null,
            ),
          ),
          secureKeyValueProvider.overrideWithValue(keys),
          pushTokenSourceProvider.overrideWithValue(source),
          deviceNotificationsProvider.overrideWithValue(device),
          alertsRepositoryProvider.overrideWithValue(alerts),
          if (mock != null)
            examHallControllerProvider.overrideWith(() => _Mock(mock)),
        ],
        child: const HeyMeyApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(HeyMeyApp)));
  }

  String path(ProviderContainer c) => c
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .last
      .matchedLocation;

  testWidgets('signed in: registers, then follows token changes', (
    tester,
  ) async {
    await pump(tester);
    expect(alerts.tokens, ['android:first']);
    source.refreshed.add('second');
    await tester.pumpAndSettle();
    expect(alerts.tokens, ['android:first', 'android:second']);
    expect(source.forgotten, 0);
  });

  testWidgets('signed out: no token is asked for and any old one is dropped', (
    tester,
  ) async {
    await pump(tester, signedIn: false);
    expect(alerts.tokens, isEmpty);
    expect(source.forgotten, 1);
  });

  testWidgets('the session ends: the token goes and later pushes are ignored', (
    tester,
  ) async {
    final c = await pump(tester);
    c.read(sessionProvider.notifier).markSignedOut();
    await tester.pumpAndSettle();
    expect(source.forgotten, 1);
    source.refreshed.add('late');
    source.tapped.add(const PushMessage(route: '/relight'));
    await tester.pumpAndSettle();
    expect(alerts.tokens, ['android:first']);
    expect(path(c), '/start');
  });

  testWidgets('a push that started the app opens its screen', (tester) async {
    source.launch = const PushMessage(route: '/relight');
    expect(path(await pump(tester)), '/relight');
  });

  testWidgets('a notification the app drew opens its screen on a cold start', (
    tester,
  ) async {
    device.launch = '/reports?from=push';
    expect(path(await pump(tester)), '/reports');
  });

  testWidgets('taps switch tabs, open screens, and refuse unknown routes', (
    tester,
  ) async {
    final c = await pump(tester);
    source.tapped.add(const PushMessage(templateKey: 'exam_alert:1'));
    await tester.pumpAndSettle();
    expect(path(c), '/alerts');
    device.tapped.add('/staff');
    device.tapped.add('https://evil.test');
    await tester.pumpAndSettle();
    expect(path(c), '/alerts');
    device.tapped.add('/relight');
    await tester.pumpAndSettle();
    expect(path(c), '/relight');
  });

  testWidgets('an exam alert while the app is open is a toast with Open', (
    tester,
  ) async {
    final c = await pump(tester);
    source.arrived.add(const PushMessage(templateKey: 'exam_alert:1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('New official news about one of your exams.'),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('hm-toast-info')),
        matching: find.text('Open'),
      ),
    );
    await tester.pumpAndSettle();
    expect(path(c), '/alerts');
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('a running mock is not interrupted and not left', (tester) async {
    final c = await pump(tester, mock: ExamPhase.starting);
    unawaited(c.read(routerProvider).push('/exam-hall'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    source.arrived.add(const PushMessage(templateKey: 'exam_alert:1'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('New official news about one of your exams.'),
      findsNothing,
    );
    source.tapped.add(const PushMessage(templateKey: 'exam_alert:1'));
    source.tapped.add(const PushMessage(route: '/relight'));
    await tester.pump(const Duration(seconds: 1));
    expect(path(c), '/exam-hall');
  });

  testWidgets('from a screen above the tabs, a tap on a tab alert works', (
    tester,
  ) async {
    final c = await pump(tester);
    unawaited(c.read(routerProvider).push('/exam-hall'));
    await tester.pumpAndSettle();
    source.tapped.add(const PushMessage(templateKey: 'exam_alert:1'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(path(c), '/alerts');
  });

  test(
    'Firebase stays off unless all four values are set, and off Android',
    () {
      PushTokenSource make({String project = 'p', bool web = false}) =>
          pushTokenSourceFor(
            apiKey: 'k',
            appId: 'a',
            senderId: 's',
            projectId: project,
            web: web,
          );
      expect(pushTokenSourceFromEnvironment(), isA<NoopPushTokenSource>());
      expect(make(project: ''), isA<NoopPushTokenSource>());
      expect(make(web: true), isA<NoopPushTokenSource>());
      expect(make(), isA<FirebasePushSource>());
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      expect(make(), isA<NoopPushTokenSource>());
    },
  );
}
