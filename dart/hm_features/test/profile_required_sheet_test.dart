import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

Future<void> pick(WidgetTester tester, String key, String item) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

Future<void> pumpSheet(
  WidgetTester tester,
  Future<void> Function(ProfileAnswersInput) save, {
  VoidCallback? onSignOut,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: HmTheme.light(),
      home: Scaffold(
        body: ProfileRequiredSheet(
          save: save,
          now: DateTime.utc(2026, 11, 30, 6),
          onSignOut: onSignOut,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> fillIn(WidgetTester tester, String year) async {
  await pick(tester, 'profile-dob-day', '5');
  await pick(tester, 'profile-dob-month', 'May');
  await pick(tester, 'profile-dob-year', year);
  await pick(tester, 'profile-qualification', 'HSC (12th)');
}

void main() {
  testWidgets(
    'save stays off until the date and qualification are picked, then sends them',
    (tester) async {
      ProfileAnswersInput? sent;
      await pumpSheet(tester, (a) async => sent = a);
      final save = find.byKey(const Key('profile-required-save'));
      expect(tester.widget<HmPrimaryButton>(save).onPressed, isNull);
      expect(
        find.textContaining('Add your date of birth to unlock this.'),
        findsOneWidget,
      );

      await fillIn(tester, '1995');
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(sent, isNotNull);
      expect(sent!.dateOfBirth, DateTime(1995, 5, 5));
      expect(sent!.qualification, 'hsc');
    },
  );

  testWidgets(
    'UNDER_18 from the server shows the guardian path and a sign-out button',
    (tester) async {
      var signedOut = false;
      await pumpSheet(
        tester,
        (_) async => throw const HmApiException(
          'UNDER_18',
          'HeyMey is for 18+. See you on your 18th birthday.',
        ),
        onSignOut: () => signedOut = true,
      );
      await fillIn(tester, '2011');
      await tester.tap(find.byKey(const Key('profile-required-save')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('profile-required-under-18')),
        findsOneWidget,
      );
      expect(find.text(guardianPathMessage), findsOneWidget);
      await tester.tap(find.byKey(const Key('profile-required-sign-out')));
      expect(signedOut, isTrue);
    },
  );

  testWidgets('another server error is shown and the form stays', (
    tester,
  ) async {
    await pumpSheet(tester, (_) async => throw HmApiException.network());
    await fillIn(tester, '1995');
    await tester.tap(find.byKey(const Key('profile-required-save')));
    await tester.pumpAndSettle();
    expect(find.text(HmApiException.networkMessage), findsOneWidget);
    expect(find.byKey(const Key('profile-required-save')), findsOneWidget);
  });
}
