import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/plan_fakes.dart';

class _Device extends UnsupportedNotifications {
  _Device(this.now, {this.after = NotifyPermission.granted});

  NotifyPermission now;
  final NotifyPermission after;
  var asked = 0;
  var openedSettings = 0;

  @override
  Future<NotifyPermission> permission() async => now;

  @override
  Future<NotifyPermission> request() async {
    asked++;
    return now = after;
  }

  @override
  Future<bool> openSettings() async {
    openedSettings++;
    return true;
  }
}

class _Source extends NoopPushTokenSource {
  @override
  bool get available => true;

  @override
  String get platform => 'android';

  @override
  Future<String?> token() async => 'tok';
}

void main() {
  group('safePushRoute', () {
    test('known screens pass, without their query', () {
      for (final r in ['/today', '/alerts', '/reports', '/relight']) {
        expect(safePushRoute(r), r);
      }
      expect(safePushRoute('/today?from=push'), '/today');
      expect(safePushRoute('/lesson/t-polity-1'), '/lesson/t-polity-1');
      expect(safePushRoute('/check/t1/relight'), '/check/t1/relight');
      expect(safePushRoute('/reports/r_1#x'), '/reports/r_1');
    });

    test('names the server uses for a screen are translated', () {
      expect(safePushRoute('/topic/t1'), '/lesson/t1');
      expect(safePushRoute('/exam-hall/attempts/a1'), '/exam-hall');
      expect(safePushRoute('/notifications'), '/notices');
      expect(safePushRoute('/follow-requests'), '/notices');
      expect(safePushRoute('/post/p1?comment=c1'), '/notices');
      expect(safePushRoute('/squad/s1/requests'), '/notices');
      expect(safePushRoute('/practice?quick=1'), '/map');
    });

    test('everything else is refused', () {
      for (final r in [
        null,
        '',
        'today',
        'https://evil.test/today',
        '//evil.test/today',
        '/unknown',
        '/staff',
        '/start',
        '/lesson/',
        '/lesson/../staff',
        '/lesson/a/b',
        '/lesson/%2e%2e',
        '/check/t1/other',
        '/today/x',
        'javascript:alert(1)',
        '/today\n/staff',
        '/lesson/t1\n',
      ]) {
        expect(safePushRoute(r), isNull, reason: '$r');
      }
    });
  });

  group('PushMessage', () {
    PushMessage msg(String key, {String? route, String? notice}) =>
        PushMessage.fromData({
          'templateKey': key,
          'route': ?route,
          'noticeId': ?notice,
        }, title: 'Title');

    test('opens the screen of its kind; an unsafe route never wins', () {
      expect(msg('exam_alert:42').target, '/alerts');
      expect(msg('social.new_follower').target, '/notices');
      expect(msg('readiness.sunday_report').target, '/reports');
      expect(msg('study.reminder').target, '/today');
      expect(msg('nudge.recall_due', route: '/relight').target, '/relight');
      expect(
        msg('nudge.lit_check_pending', route: '/topic/t1').target,
        '/check/t1/lit',
      );
      expect(msg('nudge.x', route: 'https://evil.test').target, '/today');
      expect(PushMessage.fromData(const {'route': 7}).target, '/today');
    });

    test('says nothing for what the inbox or the learner already covers', () {
      expect(msg('exam_alert:42').toast, isNotNull);
      expect(msg('readiness.sunday_report').toast, isNotNull);
      expect(msg('study.reminder').toast, isNull);
      expect(msg('social.new_follower').toast, isNull);
      expect(msg('nudge.recall_due', notice: 'n1').toast, isNull);
    });
  });

  test('a new token is sent; an empty one and a failure are not', () async {
    final f = PlanFakes();
    final r = f
        .harness(more: [pushTokenSourceProvider.overrideWithValue(_Source())])
        .container
        .read(pushRegistrarProvider);
    expect(await r.register('tok-2'), isTrue);
    expect(await r.register(''), isFalse);
    expect(f.alerts.tokens, ['android:tok-2']);
  });

  test(
    'logout removes the token on the server first; a failure is ignored',
    () async {
      var removed = 0;
      PushRegistrar registrar(Future<void> Function() remove) => PlanFakes()
          .harness(more: [pushUnregisterProvider.overrideWithValue(remove)])
          .container
          .read(pushRegistrarProvider);
      await registrar(() async => removed++).unregister();
      expect(removed, 1);
      await registrar(() async => throw StateError('offline')).unregister();
    },
  );

  group('PushPermissionCard', () {
    Future<PlanFakes> pump(
      WidgetTester tester,
      _Device device, {
      PushTokenSource? source,
      double text = 1,
    }) async {
      tester.view.physicalSize = const Size(360, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final f = PlanFakes();
      await tester.pumpWidget(
        f
            .harness(
              more: [
                pushTokenSourceProvider.overrideWithValue(source ?? _Source()),
                deviceNotificationsProvider.overrideWithValue(device),
              ],
            )
            .app(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(text)),
                  child: const AlertSettingsScreen(),
                ),
              ),
            ),
      );
      await tester.pumpAndSettle();
      return f;
    }

    final card = find.byKey(const Key('alerts-permission'));
    final act = find.byKey(const Key('alerts-permission-act'));

    testWidgets('never shows in a build without push', (tester) async {
      await pump(
        tester,
        _Device(NotifyPermission.prompt),
        source: const NoopPushTokenSource(),
      );
      expect(card, findsNothing);
      expect(find.byKey(const Key('alerts-exam')), findsOneWidget);
    });

    testWidgets('allowed already: nothing to ask', (tester) async {
      await pump(tester, _Device(NotifyPermission.granted));
      expect(card, findsNothing);
    });

    testWidgets('asks on tap, then registers this phone and goes away', (
      tester,
    ) async {
      final device = _Device(NotifyPermission.prompt);
      final f = await pump(tester, device);
      expect(device.asked, 0);
      await tester.tap(act);
      await tester.pumpAndSettle();
      expect(device.asked, 1);
      expect(card, findsNothing);
      expect(f.alerts.tokens, ['android:tok']);
    });

    testWidgets('a refusal registers nothing and points to the settings', (
      tester,
    ) async {
      final f = await pump(
        tester,
        _Device(NotifyPermission.prompt, after: NotifyPermission.denied),
      );
      await tester.tap(act);
      await tester.pumpAndSettle();
      expect(find.text('Open phone settings'), findsOneWidget);
      expect(f.alerts.tokens, isEmpty);
    });

    testWidgets('refused for good: opens the phone settings', (tester) async {
      final device = _Device(NotifyPermission.denied);
      final f = await pump(tester, device);
      await tester.tap(act);
      await tester.pumpAndSettle();
      expect(device.openedSettings, 1);
      expect(device.asked, 0);
      expect(f.alerts.tokens, isEmpty);
      // The learner allowed it there and came back.
      device.now = NotifyPermission.granted;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(f.alerts.tokens, ['android:tok']);
    });

    testWidgets('fits at 200% text', (tester) async {
      await pump(tester, _Device(NotifyPermission.denied), text: 2);
      expect(card, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
