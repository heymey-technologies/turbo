import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hm_core/hm_core.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Crash reporting through Sentry. It starts only when the build carries `--dart-define=SENTRY_DSN=...`; without it
/// nothing is sent and errors go to the log as before. Crashes on the Android side go through `CrashReports.kt`,
/// under the same rules.
///
/// This is error monitoring, not analytics: a report holds the error, its stack trace, the app version, the phone
/// model and the Android version. No account, no ids, no breadcrumbs, no screenshots.
const _dsn = String.fromEnvironment('SENTRY_DSN');
const _version = String.fromEnvironment('APP_VERSION', defaultValue: '0.0.0');
const _build = int.fromEnvironment('APP_BUILD');

/// Returns true when crash reporting was started.
bool startCrashReporting({
  String dsn = _dsn,
  bool web = kIsWeb,
  Future<void> Function(FlutterOptionsConfiguration configure) init =
      SentryFlutter.init,
}) {
  if (dsn.isEmpty || web) return false;
  // The first frame does not wait for this; errors before it is ready wait inside the reporter.
  ErrorReporting.reporter = SentryReporter(
    init((o) => configureSentry(o, dsn: dsn)),
  );
  return true;
}

class SentryReporter implements ErrorReporter {
  SentryReporter(Future<void> ready)
    : _ready = ready.then((_) => true, onError: (Object _) => false);

  final Future<bool> _ready;

  @override
  void report(Object error, StackTrace? stack, {required String source}) {
    const LogErrorReporter().report(error, stack, source: source);
    unawaited(_capture(error, stack, source));
  }

  // Sentry's own Flutter hooks may have seen the same error; it drops the second copy.
  Future<void> _capture(Object error, StackTrace? stack, String source) async {
    try {
      if (!await _ready) return;
      await Sentry.captureException(
        error,
        stackTrace: stack,
        withScope: (scope) => scope.setTag('source', source),
      );
    } on Object {
      // Reporting an error must never cause another one.
    }
  }
}

/// Everything Sentry can collect beyond the error itself is switched off here.
void configureSentry(
  SentryFlutterOptions o, {
  required String dsn,
  String version = _version,
  int build = _build,
}) {
  o
    ..dsn = dsn
    ..release = '$version+$build'
    ..dist = '$build'
    ..environment = kReleaseMode ? 'production' : 'debug'
    // Android's half is started by CrashReports.kt, because its scrubbing cannot be set from Dart.
    ..autoInitializeNativeSdk = false
    ..sendDefaultPii = false
    ..maxBreadcrumbs = 0
    ..beforeBreadcrumb = ((_, _) => null)
    ..enableAutoNativeBreadcrumbs = false
    ..enableUserInteractionBreadcrumbs = false
    ..enableUserInteractionTracing = false
    ..enableAutoPerformanceTracing = false
    ..enableFramesTracking = false
    ..enableAutoSessionTracking = false
    ..tracesSampleRate = null
    ..captureFailedRequests = false
    ..attachScreenshot = false
    ..attachViewHierarchy = false
    ..sendClientReports = false
    ..reportPackages = false
    ..beforeSend = ((event, _) => scrubEvent(event));
  o.replay
    ..sessionSampleRate = null
    ..onErrorSampleRate = null;
}

/// What a report may say about the phone and the app. Anything else (accounts, widget text, screens) is dropped.
const _allowedContexts = {'device', 'os', 'app', 'runtimes', 'trace'};

/// The last step before a report leaves the phone.
SentryEvent scrubEvent(SentryEvent event) {
  event
    ..user = null
    ..request = null
    ..breadcrumbs = null
    ..serverName = null
    ..transaction = null
    ..culprit = null
    // ignore: deprecated_member_use
    ..extra = null;
  event.contexts.keys
      .where((k) => !_allowedContexts.contains(k))
      .toList()
      .forEach(event.contexts.remove);
  event.contexts.device
    ?..name = null
    ..deviceUniqueIdentifier = null;
  // A hash that stays the same for one install, so it could tie reports to a person.
  event.contexts.app?.deviceAppHash = null;
  final message = event.message;
  if (message != null) {
    event.message = SentryMessage(scrubText(message.formatted));
  }
  for (final e in event.exceptions ?? const <SentryException>[]) {
    final value = e.value;
    if (value != null) e.value = scrubText(value);
    e.mechanism
      ?..description = null
      ..data = {};
  }
  return event;
}
