import 'dart:async';

import 'package:flutter/foundation.dart';

/// Where uncaught errors go. The default only writes a short line to the debug log. A crash service such as
/// Sentry plugs in later by setting [ErrorReporting.reporter]; it must strip personal data before sending.
abstract interface class ErrorReporter {
  /// [source] says where it came from: `flutter`, `platform` or `zone`.
  void report(Object error, StackTrace? stack, {required String source});
}

/// Logs the error type only. Messages can carry personal data, so they are never written.
class LogErrorReporter implements ErrorReporter {
  const LogErrorReporter();

  @override
  void report(Object error, StackTrace? stack, {required String source}) {
    debugPrint('[hm-error] $source ${error.runtimeType}');
    if (kDebugMode && stack != null) debugPrint('$stack');
  }
}

abstract final class ErrorReporting {
  /// Replace this to send errors to a crash service. No endpoint or key lives in this repo.
  static ErrorReporter reporter = const LogErrorReporter();

  static void _send(Object error, StackTrace? stack, String source) {
    try {
      reporter.report(error, stack, source: source);
    } on Object {
      // A broken reporter must never cause a second crash.
    }
  }

  /// For an error a screen caught and turned into a message: it is still a bug, so it must not vanish.
  /// [source] names the place, for example `onboarding`.
  static void report(
    Object error,
    StackTrace? stack, {
    required String source,
  }) => _send(error, stack, source);

  /// Routes Flutter framework errors and platform-dispatcher errors to [reporter]. Returns the previous
  /// `FlutterError.onError` so tests can restore it.
  static FlutterExceptionHandler? install() {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if (kDebugMode) FlutterError.presentError(details);
      _send(details.exception, details.stack, 'flutter');
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _send(error, stack, 'platform');
      return true;
    };
    return previous;
  }

  /// Runs [body] in a guarded zone so an error nobody caught is reported, not fatal.
  static void runGuarded(void Function() body) {
    runZonedGuarded(body, (error, stack) => _send(error, stack, 'zone'));
  }
}
