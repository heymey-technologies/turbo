import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

// r24 sign-in: the email code verifies a new email once; then email + password, Google or a passkey.

Future<Harness> pumpSignIn(WidgetTester tester, {Harness? harness}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final h = harness ?? Harness();
  await tester.pumpWidget(h.app(const OnboardingFlow()));
  await tester.pumpAndSettle();
  h.controller.startSignIn();
  await tester.pumpAndSettle();
  return h;
}

Future<void> tap(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> type(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump();
}

void main() {
  group('sign in with email and password', () {
    testWidgets('signs in and goes straight to the app', (tester) async {
      final h = await pumpSignIn(tester);
      await type(tester, 'email-field', ' priya@example.com ');
      await type(tester, 'password-field', 'lamp lights at dawn');
      await tap(tester, 'password-sign-in');
      expect(
        h.onboarding.calls,
        contains('loginWithPassword:priya@example.com'),
      );
      expect(h.state.step, OnboardingStep.done);
      expect(h.onboarding.calls, isNot(contains('saveProfile')));
    });

    testWidgets('shows the server message for a wrong password and stays', (
      tester,
    ) async {
      final h = await pumpSignIn(tester);
      h.onboarding.signInError = const HmApiException(
        'INVALID_CREDENTIALS',
        'That email and password do not match. Check them, or reset your password.',
      );
      await type(tester, 'email-field', 'priya@example.com');
      await type(tester, 'password-field', 'nope nope');
      await tap(tester, 'password-sign-in');
      expect(
        find.text(
          'That email and password do not match. Check them, or reset your password.',
        ),
        findsOneWidget,
      );
      expect(h.state.step, OnboardingStep.signIn);
    });

    testWidgets('an empty password is caught before sending', (tester) async {
      final h = await pumpSignIn(tester);
      await type(tester, 'email-field', 'priya@example.com');
      await tap(tester, 'password-sign-in');
      expect(find.text('Please enter your password.'), findsOneWidget);
      expect(h.onboarding.calls, isEmpty);
    });

    testWidgets('offline shows a plain message', (tester) async {
      final h = await pumpSignIn(tester);
      h.onboarding.signInError = HmApiException.network();
      await type(tester, 'email-field', 'priya@example.com');
      await type(tester, 'password-field', 'lamp lights at dawn');
      await tap(tester, 'password-sign-in');
      expect(h.state.error, isNotNull);
      expect(h.state.busy, isFalse);
    });
  });

  group('first sign-up sets a password', () {
    testWidgets(
      'after the email code a new account chooses a password, then consent',
      (tester) async {
        final h = await pumpSignIn(tester);
        h.onboarding.codeNeedsPassword = true;
        h.onboarding.codeIsNewUser = false;
        // Sign-up path, reached here through the email code.
        await tap(tester, 'use-email-code');
        await type(tester, 'email-field', 'priya@example.com');
        await tap(tester, 'send-code');
        await tester.enterText(
          find.byKey(const Key('hm-code-field')),
          '123456',
        );
        await tester.pumpAndSettle();
        expect(h.state.step, OnboardingStep.createPassword);
        expect(find.text('Choose a password'), findsOneWidget);

        await type(tester, 'new-password-field', 'short');
        await type(tester, 'confirm-password-field', 'short');
        await tap(tester, 'save-password');
        expect(
          find.textContaining('Use at least 8 characters'),
          findsOneWidget,
        );
        expect(h.onboarding.savedPassword, isNull);

        await type(tester, 'new-password-field', 'lamp lights at dawn');
        await type(tester, 'confirm-password-field', 'lamp lights at dusk');
        await tap(tester, 'save-password');
        expect(find.text('The two passwords do not match.'), findsOneWidget);

        await type(tester, 'confirm-password-field', 'lamp lights at dawn');
        await tap(tester, 'save-password');
        expect(h.onboarding.savedPassword, 'lamp lights at dawn');
        // Signing in (not up) with an older account: straight in.
        expect(h.state.step, OnboardingStep.done);
      },
    );
  });

  group('forgot password', () {
    testWidgets('sends a reset code, then the code and new password sign in', (
      tester,
    ) async {
      final h = await pumpSignIn(tester);
      await type(tester, 'email-field', 'priya@example.com');
      await tap(tester, 'forgot-password');
      expect(
        h.onboarding.calls,
        contains('requestPasswordReset:priya@example.com'),
      );
      expect(h.state.step, OnboardingStep.resetPassword);
      expect(find.text('Set a new password'), findsOneWidget);

      await type(tester, 'reset-code-field', '48291');
      await type(tester, 'new-password-field', 'a brand new phrase');
      await type(tester, 'confirm-password-field', 'a brand new phrase');
      await tap(tester, 'reset-password');
      expect(
        find.text('Enter the 6-digit code from the email.'),
        findsOneWidget,
      );

      await type(tester, 'reset-code-field', '482913');
      await tap(tester, 'reset-password');
      expect(h.onboarding.resetWith, (
        'priya@example.com',
        '482913',
        'a brand new phrase',
      ));
      expect(h.state.step, OnboardingStep.done);
    });

    testWidgets('needs a valid email first', (tester) async {
      final h = await pumpSignIn(tester);
      await tap(tester, 'forgot-password');
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      expect(h.onboarding.calls, isEmpty);
    });
  });

  group('Google and passkeys', () {
    testWidgets('Continue with Google signs in an existing account', (
      tester,
    ) async {
      final h = await pumpSignIn(tester);
      await tap(tester, 'google-sign-in');
      expect(h.onboarding.calls, contains('google:google-token'));
      expect(h.state.step, OnboardingStep.done);
    });

    testWidgets('a new Google account goes through consent first', (
      tester,
    ) async {
      final h = await pumpSignIn(tester);
      h.onboarding.googleResult = (isNewUser: true, needsPassword: false);
      await tap(tester, 'google-sign-in');
      expect(h.state.step, OnboardingStep.consent);
      await tap(tester, 'consent-core_service');
      await tester.tap(find.byKey(const Key('consent-continue')));
      await tester.pump();
      await tester.pump();
      // Nothing answered yet: no profile or exams are invented; the app asks later.
      expect(h.onboarding.calls, isNot(contains('saveProfile')));
      expect(h.onboarding.calls, isNot(contains('saveExams')));
      expect(h.state.step, OnboardingStep.done);
    });

    testWidgets('closing the Google sheet changes nothing', (tester) async {
      final h = await pumpSignIn(tester);
      h.signInPlatform.googleToken = null;
      await tap(tester, 'google-sign-in');
      expect(h.state.step, OnboardingStep.signIn);
      expect(h.state.busy, isFalse);
      expect(h.state.error, isNull);
    });

    testWidgets('a platform failure shows its message', (tester) async {
      final h = await pumpSignIn(tester);
      h.signInPlatform.error = const SignInPlatformException(
        'Add a Google account to this phone first, then try again.',
      );
      await tap(tester, 'google-sign-in');
      expect(
        find.text('Add a Google account to this phone first, then try again.'),
        findsOneWidget,
      );
    });

    testWidgets('a passkey signs in', (tester) async {
      final h = await pumpSignIn(tester);
      await tap(tester, 'passkey-sign-in');
      expect(h.onboarding.calls, contains('passkey:cred-1'));
      expect(h.state.step, OnboardingStep.done);
    });

    testWidgets('options the server or the device lacks are hidden', (
      tester,
    ) async {
      final harness = Harness();
      harness.onboarding.methods = (google: false, passkey: true);
      harness.signInPlatform.supportsPasskeys = false;
      await pumpSignIn(tester, harness: harness);
      expect(find.byKey(const Key('google-sign-in')), findsNothing);
      expect(find.byKey(const Key('passkey-sign-in')), findsNothing);
    });
  });

  group('email quota used up', () {
    testWidgets('the email step explains it and offers Google and passkeys', (
      tester,
    ) async {
      final h = await pumpSignIn(tester);
      h.onboarding.requestCodeError = const HmApiException(
        'EMAIL_QUOTA_EXHAUSTED',
        'We cannot send more email codes today. Continue with Google or a passkey, or try again tomorrow.',
      );
      await tap(tester, 'use-email-code');
      await type(tester, 'email-field', 'priya@example.com');
      await tap(tester, 'send-code');
      expect(h.state.emailQuotaExhausted, isTrue);
      expect(find.byKey(const Key('email-quota-note')), findsOneWidget);
      expect(find.byKey(const Key('google-sign-in')), findsOneWidget);
      expect(find.byKey(const Key('passkey-sign-in')), findsOneWidget);
    });
  });
}
