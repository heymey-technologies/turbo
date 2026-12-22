// Onboarding error honesty: only a real network problem says "offline". A bug on our side says so and is reported.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

class _ThrowsOnVerify extends FakeOnboardingRepository {
  _ThrowsOnVerify(this.error);
  final Object error;

  @override
  Future<SignInResult> verifyCode(String email, String code) async =>
      throw error;
}

class _Recorder implements ErrorReporter {
  final sources = <String>[];
  final errors = <Object>[];

  @override
  void report(Object error, StackTrace? stack, {required String source}) {
    errors.add(error);
    sources.add(source);
  }
}

void main() {
  late _Recorder recorder;
  late ErrorReporter previous;

  setUp(() {
    previous = ErrorReporting.reporter;
    recorder = _Recorder();
    ErrorReporting.reporter = recorder;
  });
  tearDown(() => ErrorReporting.reporter = previous);

  test(
    'a parse bug while verifying the code is not shown as offline and is reported',
    () async {
      final h = Harness(
        onboarding: _ThrowsOnVerify(const FormatException('bad json')),
      );
      addTearDown(h.container.dispose);
      h.controller.continueToSave();
      await h.controller.requestCode('asha@example.com');
      await h.controller.verifyCode('123456');
      expect(h.state.busy, isFalse);
      expect(h.state.error, isNot(contains('internet')));
      expect(h.state.error, contains('Something went wrong on our side'));
      expect(recorder.sources, ['onboarding']);
      expect(recorder.errors.single, isA<FormatException>());
    },
  );

  test(
    'a timeout is still reported to the learner as a connection problem',
    () async {
      final h = Harness(onboarding: _ThrowsOnVerify(TimeoutException('slow')));
      addTearDown(h.container.dispose);
      h.controller.continueToSave();
      await h.controller.requestCode('asha@example.com');
      await h.controller.verifyCode('123456');
      expect(h.state.error, contains('Check your internet'));
      expect(recorder.errors, isEmpty);
    },
  );

  test(
    'a real network error keeps its own message and is not reported',
    () async {
      final h = Harness(onboarding: _ThrowsOnVerify(HmApiException.network()));
      addTearDown(h.container.dispose);
      h.controller.continueToSave();
      await h.controller.requestCode('asha@example.com');
      await h.controller.verifyCode('123456');
      expect(h.state.error, HmApiException.networkMessage);
      expect(recorder.errors, isEmpty);
    },
  );
}
