import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'onboarding_test.dart' show tapKey, toAnswers;
import 'support/fakes.dart';

/// The optional picture question on the last answers page. It picks the default avatar only; the answer itself
/// never leaves the device.
void main() {
  group('AvatarChoice', () {
    test('female and male pick from their own group; unsaid picks none', () {
      final f = AvatarChoice.female.defaultAvatarKey('seed-1')!;
      final m = AvatarChoice.male.defaultAvatarKey('seed-1')!;
      expect(HmAvatars.byKey(f)!.group, 'female');
      expect(HmAvatars.byKey(m)!.group, 'male');
      expect(AvatarChoice.unsaid.defaultAvatarKey('seed-1'), isNull);
      expect(AvatarChoice.male.defaultAvatarKey('seed-1'), m, reason: 'stable');
    });

    test('labels match the founder brief', () {
      expect(AvatarChoice.values.map((a) => a.label), [
        'Male',
        'Female',
        'Prefer not to say',
      ]);
    });
  });

  group('controller', () {
    test('choosing sets a key; changing to unsaid clears it', () {
      final h = Harness();
      h.controller.setAvatarChoice(AvatarChoice.male);
      expect(h.state.avatarChoice, AvatarChoice.male);
      expect(h.state.avatarKey, startsWith('m_'));
      h.controller.setAvatarChoice(AvatarChoice.female);
      expect(h.state.avatarKey, startsWith('f_'));
      h.controller.setAvatarChoice(AvatarChoice.unsaid);
      expect(h.state.avatarChoice, AvatarChoice.unsaid);
      expect(h.state.avatarKey, isNull);
    });

    test('the answer is not part of the eligibility input', () {
      final h = Harness();
      h.controller.submitDateOfBirth(DateTime(2000, 1, 15));
      h.controller.chooseMainExam('ssc-cgl');
      h.controller.setQualification(QualificationChoice.degree);
      h.controller.setAvatarChoice(AvatarChoice.female);
      final json = h.state.draft.toInput().toJson();
      expect(json.keys, isNot(contains('gender')));
      expect(json.toString(), isNot(contains('female')));
    });
  });

  group('flow', () {
    Future<Harness> toLastPage(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final h = Harness();
      await tester.pumpWidget(h.app(const OnboardingFlow()));
      await tester.pumpAndSettle();
      await toAnswers(tester, h, main: 'ssc-cgl');
      await tapKey(tester, 'qualification-degree');
      await tapKey(tester, 'answers-next');
      await tapKey(tester, 'community-skip');
      await tapKey(tester, 'answers-next');
      return h;
    }

    testWidgets('the question is optional and has three choices', (
      tester,
    ) async {
      final h = await toLastPage(tester);
      expect(find.text('Your profile picture'), findsOneWidget);
      for (final a in AvatarChoice.values) {
        expect(find.byKey(Key('picture-${a.name}')), findsOneWidget);
      }
      final check = tester.widget<HmChunkyButton>(
        find.descendant(
          of: find.byKey(const Key('answers-check')),
          matching: find.byType(HmChunkyButton),
        ),
      );
      expect(check.onPressed, isNotNull, reason: 'no answer is needed');
      expect(h.state.avatarChoice, isNull);
    });

    testWidgets('tapping Male shows a male picture', (tester) async {
      final h = await toLastPage(tester);
      await tapKey(tester, 'picture-male');
      expect(h.state.avatarKey, startsWith('m_'));
      final preview = tester.widget<HmAvatar>(
        find.byKey(const Key('picture-preview')),
      );
      expect(preview.avatarKey, h.state.avatarKey);
      expect(find.text('This is your first picture.'), findsOneWidget);
      await tapKey(tester, 'picture-unsaid');
      expect(find.text('You will see your first letter.'), findsOneWidget);
    });
  });

  group('saving after consent', () {
    Future<Harness> atConsent(WidgetTester tester) async {
      final h = Harness();
      h.controller.submitDateOfBirth(DateTime(2000, 1, 15));
      h.controller.chooseMainExam('ssc-cgl');
      h.controller.setQualification(QualificationChoice.degree);
      await h.controller.tryAsGuest();
      expect(h.state.step, OnboardingStep.consent);
      h.controller.setConsent('core_service', true);
      return h;
    }

    testWidgets('a chosen picture is saved last, once', (tester) async {
      final h = await atConsent(tester);
      h.controller.setAvatarChoice(AvatarChoice.female);
      final key = h.state.avatarKey!;
      await h.controller.acceptConsents();
      expect(h.onboarding.calls.last, 'saveAvatar');
      expect(h.onboarding.savedAvatar, key);
      expect(h.state.step, OnboardingStep.done);
    });

    testWidgets('Prefer not to say saves nothing', (tester) async {
      final h = await atConsent(tester);
      h.controller.setAvatarChoice(AvatarChoice.unsaid);
      await h.controller.acceptConsents();
      expect(h.onboarding.calls, isNot(contains('saveAvatar')));
      expect(h.state.step, OnboardingStep.done);
    });

    testWidgets('a failed picture save never blocks sign-up', (tester) async {
      final h = await atConsent(tester);
      h.onboarding.saveAvatarError = Exception('offline');
      h.controller.setAvatarChoice(AvatarChoice.male);
      await h.controller.acceptConsents();
      expect(h.state.step, OnboardingStep.done);
      expect(h.state.error, isNull);
    });
  });

  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
      testWidgets('picture question golden ($name$suffix)', (tester) async {
        tester.view.physicalSize = Size(412, scale > 1 ? 4200 : 2000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final h = Harness();
        await tester.pumpWidget(
          h.app(
            Builder(
              builder: (c) => MediaQuery(
                data: MediaQuery.of(
                  c,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: const OnboardingFlow(),
              ),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        await toAnswers(tester, h, main: 'ssc-cgl');
        await tapKey(tester, 'qualification-degree');
        await tapKey(tester, 'answers-next');
        await tapKey(tester, 'community-skip');
        await tapKey(tester, 'answers-next');
        await tapKey(tester, 'picture-unsaid');
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/onboarding_picture_$name$suffix.png'),
        );
      });
    }
  }
}
