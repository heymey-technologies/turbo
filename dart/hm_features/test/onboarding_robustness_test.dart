// Onboarding robustness: no double network calls, no stale answers after Back, and the guest's invite code.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

class _ReferralApi implements HmApi {
  final claimed = <String>[];

  @override
  Future<Map<String, dynamic>> claimReferral(String code) async {
    claimed.add(code);
    return {};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('requestCode', () {
    test('a second tap while the first is running sends nothing', () async {
      final repo = FakeOnboardingRepository()
        ..requestCodeGate = Completer<void>();
      final h = Harness(onboarding: repo);
      addTearDown(h.container.dispose);
      h.controller.continueToSave();
      final first = h.controller.requestCode('asha@example.com');
      final second = h.controller.requestCode('asha@example.com');
      repo.requestCodeGate!.complete();
      await Future.wait([first, second]);
      expect(repo.calls.where((c) => c.startsWith('requestCode:')), [
        'requestCode:asha@example.com',
      ]);
      expect(h.state.step, OnboardingStep.code);
      expect(h.state.busy, isFalse);
    });

    test(
      'an answer that arrives after Back does not change the step',
      () async {
        final repo = FakeOnboardingRepository()
          ..requestCodeGate = Completer<void>();
        final h = Harness(onboarding: repo);
        addTearDown(h.container.dispose);
        h.controller.continueToSave();
        expect(h.state.step, OnboardingStep.email);
        final pending = h.controller.requestCode('asha@example.com');
        h.controller.back();
        expect(h.state.step, isNot(OnboardingStep.email));
        final stepAfterBack = h.state.step;
        repo.requestCodeGate!.complete();
        await pending;
        expect(h.state.step, stepAfterBack);
        expect(h.state.busy, isFalse);
      },
    );

    test('an answer that arrives after a restart is dropped', () async {
      final repo = FakeOnboardingRepository()
        ..requestCodeGate = Completer<void>();
      final h = Harness(onboarding: repo);
      addTearDown(h.container.dispose);
      h.controller.continueToSave();
      final pending = h.controller.requestCode('asha@example.com');
      h.controller.restart();
      repo.requestCodeGate!.complete();
      await pending;
      expect(h.state.step, OnboardingStep.dob);
      expect(h.state.email, isEmpty);
    });

    test('a failure that arrives after Back shows no error', () async {
      final repo = FakeOnboardingRepository()
        ..requestCodeGate = Completer<void>()
        ..requestCodeError = const HmApiException('SERVER', 'Try later.');
      final h = Harness(onboarding: repo);
      addTearDown(h.container.dispose);
      h.controller.continueToSave();
      final pending = h.controller.requestCode('asha@example.com');
      h.controller.back();
      repo.requestCodeGate!.complete();
      await pending;
      expect(h.state.error, isNull);
    });
  });

  group('guest invite code', () {
    test(
      'is claimed once after the guest saves progress with an email',
      () async {
        final store = MemoryKeyValue()
          ..values[PendingInviteCode.key] = 'FRIEND1';
        final api = _ReferralApi();
        final container = ProviderContainer(
          overrides: [
            profileRepositoryProvider.overrideWithValue(
              FakeProfileRepository(),
            ),
            secureKeyValueProvider.overrideWithValue(store),
            hmApiProvider.overrideWithValue(api),
          ],
          retry: (_, _) => null,
        );
        addTearDown(container.dispose);
        container.listen(saveProgressProvider, (_, _) {});
        final c = container.read(saveProgressProvider.notifier);
        await c.sendCode('asha@example.com');
        await c.confirm('123456');
        expect(
          container.read(saveProgressProvider).step,
          SaveProgressStep.done,
        );
        expect(api.claimed, ['FRIEND1']);
        expect(store.values.containsKey(PendingInviteCode.key), isFalse);
      },
    );

    test('nothing is claimed when no code was kept', () async {
      final api = _ReferralApi();
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          secureKeyValueProvider.overrideWithValue(MemoryKeyValue()),
          hmApiProvider.overrideWithValue(api),
        ],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      container.listen(saveProgressProvider, (_, _) {});
      final c = container.read(saveProgressProvider.notifier);
      await c.sendCode('asha@example.com');
      await c.confirm('123456');
      expect(api.claimed, isEmpty);
    });
  });
}
