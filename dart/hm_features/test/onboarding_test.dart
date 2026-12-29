import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

const under18 = AgeGate.under13Message;

Future<Harness> pumpFlow(WidgetTester tester, {Harness? harness}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final h = harness ?? Harness();
  await tester.pumpWidget(h.app(const OnboardingFlow()));
  await tester.pumpAndSettle();
  return h;
}

/// Plan v2 order: date of birth, then choose the exam, then only the questions that exam needs.
/// Leaves the flow on the first answers question for [main].
Future<void> toAnswers(
  WidgetTester tester,
  Harness h, {
  String main = 'tnpsc-group-4',
  DateTime? dob,
}) async {
  h.controller.submitDateOfBirth(dob ?? DateTime(2000, 1, 15));
  await tester.pumpAndSettle();
  expect(h.state.step, OnboardingStep.pickExams);
  h.controller.chooseMainExam(main);
  await tester.pumpAndSettle();
  await tapKey(tester, 'exams-continue');
  expect(h.state.step, OnboardingStep.answers);
}

/// Fills step 2 with taps only (the Tamil Nadu path asks four questions).
Future<void> answerProfile(WidgetTester tester) async {
  // One question per screen since BOLT-0121.
  for (final key in ['qualification-degree', 'community-BC', 'pstm-yes']) {
    await tapKey(tester, key);
    await tapKey(tester, 'answers-next');
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  group('AgeGate (§17.1 step 1, IST)', () {
    test('17 years 364 days is blocked; 18 today is allowed', () {
      // fixedNow = 20 Oct 2026 in IST.
      expect(AgeGate.isAdult(DateTime(2008, 10, 21), fixedNow), isFalse);
      expect(AgeGate.isAdult(DateTime(2008, 10, 20), fixedNow), isTrue);
      expect(AgeGate.isAdult(DateTime(1990, 1, 1), fixedNow), isTrue);
    });

    test('uses the IST date, not UTC: 00:30 IST is already the next day', () {
      final justAfterIstMidnight = DateTime.utc(2026, 10, 19, 19, 0);
      expect(AgeGate.istToday(justAfterIstMidnight), DateTime(2026, 10, 20));
      expect(
        AgeGate.isAdult(DateTime(2008, 10, 20), justAfterIstMidnight),
        isTrue,
      );
      final justBeforeIstMidnight = DateTime.utc(2026, 10, 19, 18, 29);
      expect(
        AgeGate.isAdult(DateTime(2008, 10, 20), justBeforeIstMidnight),
        isFalse,
      );
    });

    test('rejects dates that do not exist', () {
      expect(AgeGate.isRealDate(2001, 2, 29), isFalse);
      expect(AgeGate.isRealDate(2000, 2, 29), isTrue);
    });
  });

  group('DOB gate', () {
    testWidgets('the system Back button on the 18+ screen restarts, no trap', (
      tester,
    ) async {
      final h = await pumpFlow(tester);
      h.controller.submitDateOfBirth(DateTime(2013, 10, 21));
      await tester.pumpAndSettle();
      expect(h.state.step, OnboardingStep.under18);
      h.controller.back();
      await tester.pumpAndSettle();
      expect(h.state.step, OnboardingStep.dob);
      expect(h.state.draft.dateOfBirth, isNull);
    });

    testWidgets('under 13 shows the waitlist message and stores nothing', (
      tester,
    ) async {
      final h = await pumpFlow(tester);
      expect(find.text("Let's find your exams"), findsOneWidget);
      h.controller.submitDateOfBirth(
        DateTime(2013, 10, 21),
      ); // 12 years 364 days
      await tester.pumpAndSettle();

      expect(find.text(AgeGate.under13Message), findsOneWidget);
      expect(h.state.step, OnboardingStep.under18);
      expect(h.state.draft.dateOfBirth, isNull, reason: 'draft wiped');
      expect(h.onboarding.calls, isEmpty, reason: 'nothing sent');
      expect(h.guardian.calls, isEmpty, reason: 'no guardian email either');
      expect(await h.tokens.read(), isNull, reason: 'nothing stored');
    });

    testWidgets(
      '13 to 17 asks for a guardian email first and sends nothing yet',
      (tester) async {
        final h = await pumpFlow(tester);
        h.controller.submitDateOfBirth(
          DateTime(2008, 10, 21),
        ); // 17 years 364 days
        await tester.pumpAndSettle();

        expect(h.state.step, OnboardingStep.guardianEmail);
        expect(h.state.isMinor, isTrue);
        expect(find.byKey(const Key('guardian-email')), findsOneWidget);
        expect(h.guardian.calls, isEmpty);
        expect(await h.tokens.read(), isNull, reason: 'no account yet');
      },
    );

    testWidgets(
      'a minor goes guardian email, waiting, approval, then own sign-in with the pairing',
      (tester) async {
        final h = await pumpFlow(tester);
        h.controller.submitDateOfBirth(DateTime(2011, 3, 10));
        await tester.pumpAndSettle();
        await h.controller.submitGuardianEmail('not an email');
        expect(h.state.error, isNotNull);
        expect(h.guardian.calls, isEmpty);
        await h.controller.submitGuardianEmail('parent@example.com');
        await tester.pump();
        expect(h.state.step, OnboardingStep.guardianWait);
        expect(h.guardian.calls, ['createRequest:parent@example.com']);

        await h.controller.checkGuardianApproval();
        expect(
          h.state.step,
          OnboardingStep.guardianWait,
          reason: 'still pending',
        );
        h.guardian.status = 'approved';
        await h.controller.checkGuardianApproval();
        expect(h.state.step, OnboardingStep.pickExams);
        h.controller.back();
        expect(
          h.state.step,
          OnboardingStep.pickExams,
          reason: 'no way back once approved',
        );

        await h.controller.requestCode('kid@example.com');
        await h.controller.verifyCode('123456');
        expect(h.guardian.verifiedWith, '123456');
        expect(h.guardian.verifiedPairing, FakeGuardianRepository.pairing);
        expect(
          h.onboarding.verifiedCode,
          isNull,
          reason: 'the plain sign-in was not used',
        );
      },
    );

    testWidgets('an expired request goes back to the email step', (
      tester,
    ) async {
      final h = await pumpFlow(tester);
      h.controller.submitDateOfBirth(DateTime(2011, 3, 10));
      await tester.pumpAndSettle();
      await h.controller.submitGuardianEmail('parent@example.com');
      h.guardian.status = 'expired';
      await h.controller.checkGuardianApproval();
      expect(h.state.step, OnboardingStep.guardianEmail);
      expect(h.state.guardianPairing, isNull);
      expect(h.state.error, isNotNull);
    });

    testWidgets('a minor cannot start a guest session', (tester) async {
      final h = await pumpFlow(tester);
      h.controller.submitDateOfBirth(DateTime(2011, 3, 10));
      await tester.pumpAndSettle();
      await h.controller.tryAsGuest();
      expect(h.onboarding.calls, isNot(contains('startGuest')));
      expect(await h.tokens.read(), isNull);
    });

    testWidgets('18 today continues to choosing an exam', (tester) async {
      final h = await pumpFlow(tester);
      h.controller.submitDateOfBirth(DateTime(2008, 10, 20));
      await tester.pumpAndSettle();
      expect(find.text('What are you preparing for?'), findsOneWidget);
      expect(find.text(under18), findsNothing);
      expect(h.state.draft.dateOfBirth, DateTime(2008, 10, 20));
    });

    testWidgets(
      'a Tamil Nadu exam asks community and Tamil medium; others do not',
      (tester) async {
        final tn = await pumpFlow(tester);
        await toAnswers(tester, tn, main: 'tnpsc-group-4');
        expect(tn.state.draft.askTn, isTrue);
        await tapKey(tester, 'qualification-degree');
        await tapKey(tester, 'answers-next');
        expect(find.text('Your community'), findsOneWidget);
      },
    );

    testWidgets(
      'a central exam asks the central category (not Tamil medium) and checks the exam',
      (tester) async {
        final h = await pumpFlow(tester);
        await toAnswers(tester, h, main: 'ssc-cgl');
        expect(h.state.draft.askTn, isFalse);
        await tapKey(tester, 'qualification-degree');
        await tapKey(tester, 'answers-next');
        expect(find.text('Your category'), findsOneWidget);
        expect(find.text('OBC'), findsOneWidget);
        expect(find.byKey(const Key('community-MBC_DNC')), findsNothing);
        await tapKey(tester, 'community-BC');
        await tapKey(tester, 'answers-next');
        expect(find.text('Tamil medium'), findsNothing);
        expect(find.text('Almost there'), findsOneWidget);
        await tapKey(tester, 'answers-check');
        expect(h.state.step, OnboardingStep.result);
        expect(h.onboarding.checkedExams, ['ssc-cgl']);
        expect(h.state.draft.toInput().community, 'BC');
        expect(h.state.draft.toInput().pstm, isNull);
      },
    );

    testWidgets('Prefer not to say sends no community', (tester) async {
      final h = await pumpFlow(tester);
      await toAnswers(tester, h, main: 'ssc-cgl');
      await tapKey(tester, 'qualification-degree');
      await tapKey(tester, 'answers-next');
      await tapKey(tester, 'community-skip');
      await tapKey(tester, 'answers-next');
      await tapKey(tester, 'answers-check');
      expect(h.state.step, OnboardingStep.result);
      expect(h.state.draft.toInput().community, isNull);
    });

    testWidgets(
      'a Tamil Nadu-only community is asked again for a central exam',
      (tester) async {
        final h = await pumpFlow(tester);
        await toAnswers(tester, h);
        h.controller.setCommunity(CommunityChoice.mbcDnc);
        h.controller.back();
        await tester.pumpAndSettle();
        h.controller.chooseMainExam('ssc-cgl');
        await tester.pumpAndSettle();
        await tapKey(tester, 'exams-continue');
        expect(h.state.draft.community, isNull);
      },
    );

    testWidgets('the server UNDER_18 also shows the 18+ screen', (
      tester,
    ) async {
      final h = Harness(
        onboarding: FakeOnboardingRepository(
          eligibilityError: const HmApiException(
            'UNDER_18',
            under18,
            statusCode: 422,
          ),
        ),
      );
      await pumpFlow(tester, harness: h);
      await toAnswers(tester, h, dob: DateTime(2000, 1, 1));
      await answerProfile(tester);
      await tapKey(tester, 'answers-check');
      expect(find.text(under18), findsOneWidget);
      expect(h.state.draft.isComplete, isFalse);
    });

    testWidgets(
      'a failed check (offline) still reaches the result and goes on',
      (tester) async {
        final h = Harness(
          onboarding: FakeOnboardingRepository(
            eligibilityError: const HmApiException(
              'NETWORK',
              'You are offline.',
              statusCode: 0,
            ),
          ),
        );
        await pumpFlow(tester, harness: h);
        await toAnswers(tester, h);
        await answerProfile(tester);
        await tapKey(tester, 'answers-check');
        expect(h.state.step, OnboardingStep.result);
        expect(find.text('We could not check your exams'), findsOneWidget);
        expect(find.byKey(const Key('eligibility-empty')), findsOneWidget);
        await tapKey(tester, 'eligibility-continue');
        expect(h.state.step, OnboardingStep.mapPreview);
      },
    );

    testWidgets('an unexpected error in the check never leaves busy on', (
      tester,
    ) async {
      final h = Harness(onboarding: _ThrowingEligibilityRepository());
      await pumpFlow(tester, harness: h);
      await toAnswers(tester, h);
      await answerProfile(tester);
      await tapKey(tester, 'answers-check');
      expect(h.state.busy, isFalse);
      expect(h.state.step, OnboardingStep.result);
    });

    testWidgets('picking day, month and year with taps', (tester) async {
      final h = await pumpFlow(tester);
      Future<void> pick(String key, String item) async {
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.text(item).last);
        await tester.pumpAndSettle();
      }

      await pick('dob-day', '5');
      await pick('dob-month', 'March');
      await pick('dob-year', '2026');
      await tapKey(tester, 'dob-continue');
      // Born this year: under 18.
      expect(find.text(under18), findsOneWidget);
      expect(h.onboarding.calls, isEmpty);
    });
  });

  group('profile answers (§17.1 step 2)', () {
    testWidgets(
      'one-tap answers; degree subject only for degree/PG; body sent',
      (tester) async {
        final h = await pumpFlow(tester);
        await toAnswers(tester, h);

        HmChunkyButton button(String key) => tester.widget<HmChunkyButton>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(HmChunkyButton),
          ),
        );
        expect(
          button('answers-next').onPressed,
          isNull,
          reason: 'no answer yet',
        );

        await tester.tap(find.byKey(const Key('qualification-hsc')));
        await tester.pump();
        expect(find.byKey(const Key('degree-subject')), findsNothing);

        await tapKey(tester, 'qualification-degree');
        expect(find.byKey(const Key('degree-subject')), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('degree-subject')),
          'Mathematics',
        );
        await tapKey(tester, 'answers-next');
        await tapKey(tester, 'community-BC');
        await tapKey(tester, 'answers-next');
        await tapKey(tester, 'pstm-yes');
        await tapKey(tester, 'answers-next');
        await tester.ensureVisible(find.byKey(const Key('special-PWD')));
        await tester.tap(find.byKey(const Key('special-PWD')));
        await tester.pump();
        expect(button('answers-check').onPressed, isNotNull);

        await tapKey(tester, 'answers-check');
        final input = h.onboarding.checkedDraft!.toInput().toJson();
        expect(input, {
          'dateOfBirth': '2000-01-15',
          'qualification': 'degree',
          'degreeSubject': 'Mathematics',
          'community': 'BC',
          'pstm': true,
          'specialCategories': ['PWD'],
        });
        expect(find.text('You can write all 7 of your exams'), findsOneWidget);
        expect(h.onboarding.checkedExams, ['tnpsc-group-4']);
      },
    );
  });

  group('eligibility result (§17.1 step 3)', () {
    testWidgets('shows N, the top 5 highlighted, the disclaimer and links', (
      tester,
    ) async {
      final h = Harness();
      final result = eligibility(count: 7);
      await tester.pumpWidget(
        h.app(
          Scaffold(
            body: EligibilityResultView(
              result: result,
              onOpenLink: (e) => h.links.open(e.officialUrl),
              onShare: () => h.share.shareText(result.shareText()),
              onContinue: () {},
            ),
          ),
        ),
      );
      expect(find.text('You can write all 7 of your exams'), findsOneWidget);
      expect(
        find.text('Always confirm with the official notification.'),
        findsOneWidget,
      );
      expect(find.text('Age relaxation applied for BC.'), findsOneWidget);
      expect(find.text('You can write it'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const Key('exam-exam-6')),
        200,
      );
      expect(find.text('More exams you can write'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('official-exam-1')),
        -200,
      );
      await tester.tap(find.byKey(const Key('official-exam-1')));
      expect(h.links.opened, ['https://example.gov.in/exam-1']);

      await tester.scrollUntilVisible(find.text('Share'), 300);
      await tester.tap(find.text('Share'));
      expect(
        h.share.shared.single,
        startsWith('HeyMey shows I can write 7 exams.'),
      );
      expect(
        h.share.shared.single,
        contains('Always confirm with the official notification.'),
      );
    });

    testWidgets('one exam reads "1 exam"', (tester) async {
      final h = Harness();
      await tester.pumpWidget(
        h.app(
          Scaffold(
            body: EligibilityResultView(
              result: eligibility(count: 1),
              onOpenLink: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('You can write Exam number 1'), findsOneWidget);
    });

    testWidgets(
      'not eligible and not-yet-added exams say so plainly; Continue stays',
      (tester) async {
        final h = Harness();
        var went = 0;
        await tester.pumpWidget(
          h.app(
            Scaffold(
              body: EligibilityResultView(
                result: const EligibilityView(
                  eligibleCount: 0,
                  eligible: [],
                  notEligible: [
                    ExamFit(
                      code: 'ssc-cgl',
                      name: 'SSC CGL',
                      conductingBody: 'SSC',
                      fitRank: 1,
                      officialUrl: 'https://ssc.gov.in/',
                      reasons: [
                        'The age limit is 32 on 1 August 2026. Your age on that date: 35.',
                      ],
                      eligible: false,
                    ),
                  ],
                  unchecked: [
                    UncheckedExam(
                      code: 'tnpsc-group-4',
                      name: 'TNPSC Group 4',
                      conductingBody: 'TNPSC',
                      officialUrl: 'https://www.tnpsc.gov.in/',
                    ),
                  ],
                  disclaimer: officialConfirmLine,
                ),
                onOpenLink: (e) => h.links.open(e.officialUrl),
                onContinue: () => went++,
                onShare: () {},
              ),
            ),
          ),
        );
        expect(
          find.text('On these answers, you cannot write SSC CGL'),
          findsOneWidget,
        );
        expect(find.text('Not on these answers'), findsOneWidget);
        expect(
          find.text(
            'The age limit is 32 on 1 August 2026. Your age on that date: 35.',
          ),
          findsOneWidget,
        );
        expect(find.text('Rules not added yet'), findsOneWidget);
        expect(find.text('Share'), findsNothing);
        await tester.tap(find.byKey(const Key('official-tnpsc-group-4')));
        expect(h.links.opened, ['https://www.tnpsc.gov.in/']);
        await tester.scrollUntilVisible(
          find.byKey(const Key('eligibility-continue')),
          200,
        );
        await tester.tap(find.byKey(const Key('eligibility-continue')));
        expect(went, 1);
      },
    );

    testWidgets('only not-yet-added exams: an honest headline', (tester) async {
      final h = Harness();
      await tester.pumpWidget(
        h.app(
          const Scaffold(
            body: EligibilityResultView(
              result: EligibilityView(
                eligibleCount: 0,
                eligible: [],
                unchecked: [
                  UncheckedExam(
                    code: 'tnpsc-group-4',
                    name: 'TNPSC Group 4',
                    conductingBody: 'TNPSC',
                    officialUrl: 'https://www.tnpsc.gov.in/',
                  ),
                ],
                disclaimer: officialConfirmLine,
              ),
              onOpenLink: _noop,
            ),
          ),
        ),
      );
      expect(
        find.text('We are still adding the official rules for TNPSC Group 4'),
        findsOneWidget,
      );
      expect(find.textContaining('eligible for 0'), findsNothing);
    });
  });

  group('sign in + consent (§17.1 steps 4–8)', () {
    Future<Harness> toEmail(WidgetTester tester) async {
      final h = await pumpFlow(tester);
      h.controller.submitDateOfBirth(DateTime(2000, 1, 15));
      await tester.pumpAndSettle();
      // Main exam first; add two more, a third is refused.
      h.controller.chooseMainExam('tnpsc-group-4');
      h.controller.toggleOtherExam('tnpsc-group-2');
      h.controller.toggleOtherExam('ssc-cgl');
      h.controller.toggleOtherExam('ibps-po');
      expect(h.state.otherExams, ['tnpsc-group-2', 'ssc-cgl']);
      await tester.pumpAndSettle();
      await tapKey(tester, 'exams-continue');
      await answerProfile(tester);
      await tapKey(tester, 'answers-check');
      expect(find.text('You can write all 7 of your exams'), findsOneWidget);
      expect(h.onboarding.checkedExams, [
        'tnpsc-group-4',
        'tnpsc-group-2',
        'ssc-cgl',
      ]);
      h.controller.continueToPickExams();
      await tester.pumpAndSettle();
      expect(find.text('Your Study Map'), findsOneWidget);
      expect(find.text('Indian Polity'), findsOneWidget);
      await tapKey(tester, 'save-progress');
      await tester.enterText(
        find.byKey(const Key('email-field')),
        'priya@example.com',
      );
      await tapKey(tester, 'send-code');
      expect(h.onboarding.calls, contains('requestCode:priya@example.com'));
      return h;
    }

    testWidgets('code screen: resend locked 60 s, paste submits', (
      tester,
    ) async {
      final h = await toEmail(tester);
      expect(find.text('Enter your code'), findsOneWidget);
      expect(find.text("Didn't get it? Check spam."), findsOneWidget);
      expect(find.textContaining('Resend code in'), findsOneWidget);
      await tester.pump(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 30));
      expect(find.text('Resend code'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('hm-code-field')),
        'Code: 482 913',
      );
      await tester.pumpAndSettle();
      expect(h.onboarding.verifiedCode, '482913');
      expect(find.text('Your data, your choice'), findsOneWidget);
    });

    testWidgets(
      'consent: nothing pre-ticked, required item gates, then saves',
      (tester) async {
        final h = await toEmail(tester);
        await tester.enterText(
          find.byKey(const Key('hm-code-field')),
          '123456',
        );
        await tester.pumpAndSettle();

        for (final p in ['core_service', 'offers_email', 'product_research']) {
          final box = tester.widget<CheckboxListTile>(
            find.byKey(Key('consent-$p')),
          );
          expect(box.value, isFalse, reason: '$p must not be pre-ticked');
        }
        expect(find.text('Optional choices'), findsOneWidget);
        expect(
          find.text(
            'You can change these choices any time in Profile. '
            'Questions or complaints: grievance@heymey.app.',
          ),
          findsOneWidget,
        );
        expect(find.text('Save my choices and continue'), findsOneWidget);
        expect(find.text('Agree and continue'), findsNothing);
        await tapKey(tester, 'consent-privacy');
        expect(h.links.opened, ['https://heymey.app/privacy']);
        HmChunkyButton agree() => tester.widget<HmChunkyButton>(
          find.descendant(
            of: find.byKey(const Key('consent-continue')),
            matching: find.byType(HmChunkyButton),
          ),
        );
        expect(agree().onPressed, isNull);

        await tapKey(tester, 'consent-product_research');
        expect(
          agree().onPressed,
          isNull,
          reason: 'optional alone is not enough',
        );
        await tapKey(tester, 'consent-core_service');
        expect(agree().onPressed, isNotNull);

        expect(
          h.container.read(sessionProvider),
          isNot(SessionStatus.signedIn),
        );
        await tester.tap(find.byKey(const Key('consent-continue')));
        await tester.pump();
        await tester.pump();

        expect(h.onboarding.recordedVersion, 'v1');
        expect(h.onboarding.recordedConsents, {
          'core_service': true,
          'offers_email': false,
          'product_research': true,
        });
        expect(
          h.onboarding.calls.sublist(
            h.onboarding.calls.indexOf('recordConsents'),
          ),
          ['recordConsents', 'saveExams', 'saveProfile'],
        );
        expect(h.onboarding.savedExams!.$1, 'tnpsc-group-4');
        expect(h.onboarding.savedExams!.$2, ['tnpsc-group-2', 'ssc-cgl']);
        expect(
          h.onboarding.savedDraft!.qualification,
          QualificationChoice.degree,
        );
        expect(h.state.step, OnboardingStep.done);
        expect(h.container.read(sessionProvider), SessionStatus.signedIn);
      },
    );

    testWidgets(
      'free plan: more than one exam keeps the main exam and still finishes',
      (tester) async {
        final h = await toEmail(tester);
        h.onboarding.saveExamsLimitReached = true;
        await tester.enterText(
          find.byKey(const Key('hm-code-field')),
          '123456',
        );
        await tester.pumpAndSettle();
        await tapKey(tester, 'consent-core_service');
        await tester.tap(find.byKey(const Key('consent-continue')));
        await tester.pump();
        await tester.pump();

        expect(h.onboarding.savedExams!.$2, isEmpty);
        expect(h.state.error, isNull);
        expect(h.state.step, OnboardingStep.done);
      },
    );

    testWidgets('a wrong code shows the server message', (tester) async {
      final h = await toEmail(tester);
      h.onboarding.verifyError = const HmApiException(
        'OTP_INVALID',
        'That code is not right. Please check your email and try again.',
      );
      await tester.enterText(find.byKey(const Key('hm-code-field')), '000000');
      await tester.pumpAndSettle();
      expect(
        find.text(
          'That code is not right. Please check your email and try again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'Try it now: a guest session after the 18+ check, then consent saves the answers',
      (tester) async {
        final h = await pumpFlow(tester);
        await toAnswers(tester, h);
        await answerProfile(tester);
        await tapKey(tester, 'answers-check');
        h.controller.continueToPickExams();
        await tester.pumpAndSettle();
        await tapKey(tester, 'save-progress');
        await tapKey(tester, 'try-as-guest');

        expect(h.onboarding.calls, contains('startGuest'));
        expect(h.onboarding.calls, isNot(contains('verifyCode')));
        expect(h.state.step, OnboardingStep.consent);

        await tapKey(tester, 'consent-core_service');
        await tester.tap(find.byKey(const Key('consent-continue')));
        await tester.pump();
        await tester.pump();
        expect(h.onboarding.calls, containsAll(['saveProfile', 'saveExams']));
        expect(h.state.step, OnboardingStep.done);
      },
    );

    testWidgets('Try it now is never offered before the 18+ check', (
      tester,
    ) async {
      final h = await pumpFlow(tester);
      await h.controller.tryAsGuest();
      expect(h.onboarding.calls, isNot(contains('startGuest')));
      await tester.tap(find.text('I already have an account'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('try-as-guest')), findsNothing);
    });

    testWidgets('"I already have an account" signs in without onboarding', (
      tester,
    ) async {
      final h = await pumpFlow(tester);
      await tester.tap(find.text('I already have an account'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in'), findsWidgets);
      // An account from before passwords: the email code path is still there.
      h.onboarding.codeIsNewUser = false;
      await tapKey(tester, 'use-email-code');
      await tester.enterText(
        find.byKey(const Key('email-field')),
        'priya@example.com',
      );
      await tapKey(tester, 'send-code');
      await tester.enterText(find.byKey(const Key('hm-code-field')), '123456');
      await tester.pump();
      await tester.pump();
      expect(h.state.step, OnboardingStep.done);
      expect(h.onboarding.calls, isNot(contains('saveProfile')));
      expect(h.container.read(sessionProvider), SessionStatus.signedIn);
    });

    testWidgets('an invalid email is caught before sending', (tester) async {
      final h = await pumpFlow(tester);
      h.controller.startSignIn();
      h.controller.useEmailCode();
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('email-field')),
        'not-an-email',
      );
      await tapKey(tester, 'send-code');
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      expect(h.onboarding.calls, isEmpty);
    });
  });
}

void _noop(ExamFit _) {}

/// Throws a non-API error, like a platform fault or a cancelled request.
class _ThrowingEligibilityRepository extends FakeOnboardingRepository {
  @override
  Future<EligibilityView> checkEligibility(
    ProfileDraft draft, {
    List<String> examCodes = const [],
  }) async => throw StateError('boom');
}
