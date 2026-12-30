import 'package:flutter_test/flutter_test.dart';
import 'package:heymey_mobile/src/diagnostics/sentry_reporter.dart';
import 'package:hm_core/hm_core.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  tearDown(() => ErrorReporting.reporter = const LogErrorReporter());

  test('without a DSN, or on the web, nothing starts', () {
    var started = 0;
    Future<void> init(_) async => started++;
    expect(startCrashReporting(init: init), isFalse);
    expect(
      startCrashReporting(dsn: 'https://k@s.test/1', web: true, init: init),
      isFalse,
    );
    expect(started, 0);
    expect(ErrorReporting.reporter, isA<LogErrorReporter>());
  });

  test('a Sentry that fails to start never throws', () async {
    expect(
      startCrashReporting(
        dsn: 'https://k@s.test/1',
        web: false,
        init: (_) async => throw StateError('no network'),
      ),
      isTrue,
    );
    ErrorReporting.report(StateError('x'), StackTrace.current, source: 'test');
    await Future<void>.delayed(Duration.zero);
  });

  test('only error reports are switched on', () {
    final o = SentryFlutterOptions();
    configureSentry(o, dsn: 'https://k@s.test/1', version: '1.2.3', build: 45);
    expect(o.release, '1.2.3+45');
    expect(o.sendDefaultPii, isFalse);
    expect(o.maxBreadcrumbs, 0);
    expect(o.tracesSampleRate, isNull);
    expect(o.isTracingEnabled(), isFalse);
    expect(o.attachScreenshot, isFalse);
    expect(o.attachViewHierarchy, isFalse);
    expect(o.enableAutoSessionTracking, isFalse);
    expect(o.replay.sessionSampleRate, isNull);
    expect(o.replay.onErrorSampleRate, isNull);
    expect(o.beforeBreadcrumb!(Breadcrumb(message: 'x'), Hint()), isNull);
  });

  test('a captured error leaves without personal data', () async {
    SentryEvent? sent;
    await Sentry.init((o) {
      o
        ..dsn = 'https://k@s.test/1'
        // ignore: invalid_use_of_internal_member
        ..automatedTestMode = true
        ..beforeSend = (event, _) {
          sent = scrubEvent(event);
          return null;
        };
    });
    addTearDown(Sentry.close);
    await Sentry.configureScope((s) async {
      await s.setUser(SentryUser(id: 'u1', email: 'kavi@example.com'));
      await s.setContexts('account', {'name': 'Kavi'});
      await s.addBreadcrumb(Breadcrumb(message: 'GET /v1/people/77'));
    });
    await Sentry.captureException(
      Exception('kavi@example.com 9876543210 code 482913'),
      stackTrace: StackTrace.current,
    );
    final json = sent!.toJson().toString();
    for (final secret in [
      'kavi',
      'Kavi',
      '9876543210',
      '482913',
      '/v1/people',
    ]) {
      expect(json, isNot(contains(secret)));
    }
    expect(sent!.user, isNull);
    expect(sent!.breadcrumbs, isNull);
    expect(sent!.exceptions!.single.type, '_Exception');
    expect(sent!.exceptions!.single.stackTrace, isNotNull);
  });

  test('messages are scrubbed too', () {
    final e = scrubEvent(
      SentryEvent(
        message: SentryMessage('sent 482913 to a@b.test', params: ['a@b.test']),
        serverName: 'my-phone',
      ),
    );
    expect(e.message!.formatted, 'sent [number] to [email]');
    expect(e.message!.params, isNull);
    expect(e.serverName, isNull);
  });
}
