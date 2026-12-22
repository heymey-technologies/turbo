import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';

class _Spy implements ErrorReporter {
  final seen = <String>[];
  @override
  void report(Object error, StackTrace? stack, {required String source}) =>
      seen.add('$source:${error.runtimeType}');
}

class _Broken implements ErrorReporter {
  @override
  void report(Object error, StackTrace? stack, {required String source}) =>
      throw StateError('reporter down');
}

void main() {
  late FlutterExceptionHandler? savedFlutter;
  late ErrorReporter savedReporter;
  setUp(() {
    savedFlutter = FlutterError.onError;
    savedReporter = ErrorReporting.reporter;
  });
  tearDown(() {
    FlutterError.onError = savedFlutter;
    ErrorReporting.reporter = savedReporter;
    PlatformDispatcher.instance.onError = null;
  });

  test('framework and platform errors reach the reporter', () {
    final spy = _Spy();
    ErrorReporting.reporter = spy;
    ErrorReporting.install();
    FlutterError.onError!(
      FlutterErrorDetails(
        exception: ArgumentError('x'),
        stack: StackTrace.empty,
      ),
    );
    expect(
      PlatformDispatcher.instance.onError!(StateError('y'), StackTrace.empty),
      isTrue,
    );
    expect(spy.seen, ['flutter:ArgumentError', 'platform:StateError']);
  });

  test(
    'an uncaught async error in a guarded zone is reported, not fatal',
    () async {
      final spy = _Spy();
      ErrorReporting.reporter = spy;
      ErrorReporting.runGuarded(() {
        unawaited(Future<void>.error(const FormatException('boom')));
      });
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(spy.seen, ['zone:FormatException']);
    },
  );

  test('a broken reporter cannot cause a second crash', () {
    ErrorReporting.reporter = _Broken();
    ErrorReporting.install();
    expect(
      () => FlutterError.onError!(const FlutterErrorDetails(exception: 'x')),
      returnsNormally,
    );
  });
}
