import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

Map<String, dynamic> lookup({
  bool challenge = true,
  bool post = true,
  bool redeemed = false,
}) => {
  'code': 'HM-7KQX',
  'redeemed': redeemed,
  'redeemedAt': null,
  'challengeDone': challenge,
  'challengeScore': challenge ? {'score': 8, 'total': 10} : null,
  'postDone': post,
  'post': post
      ? {
          'displayName': 'Kavi',
          'body': 'I scored 8/10 in the HeyMey Expo Challenge at CODISSIA.',
          'createdAt': '2026-12-09T05:00:00.000Z',
        }
      : null,
};

Future<List<String>> pumpScreen(
  WidgetTester tester, {
  Future<void> Function(String)? redeem,
  Future<Map<String, dynamic>> Function(String)? find,
}) async {
  final calls = <String>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        stickerCodeRedeemerProvider.overrideWithValue((code) {
          calls.add(code);
          return (redeem ?? (_) async {})(code);
        }),
        stickerCodeLookupProvider.overrideWithValue(
          find ?? (_) async => lookup(),
        ),
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: const StickerCodesScreen(),
      ),
    ),
  );
  return calls;
}

Future<void> check(WidgetTester tester, String code) async {
  await tester.enterText(find.byKey(const Key('sticker-code-input')), code);
  await tester.tap(find.byKey(const Key('sticker-code-redeem')));
  await tester.pumpAndSettle();
}

Future<void> confirm(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('sticker-code-confirm')));
  await tester.tap(find.byKey(const Key('sticker-code-confirm')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lookup shows both ticks and the post, and redeems nothing', (
    tester,
  ) async {
    final calls = await pumpScreen(tester);
    await check(tester, ' hm-7kqx ');
    expect(find.byKey(const Key('lookup-challenge')), findsOneWidget);
    expect(find.text('Passed the Expo Challenge (8/10)'), findsOneWidget);
    expect(find.text('Posted on the HeyMey feed'), findsOneWidget);
    expect(find.text('Kavi wrote:'), findsOneWidget);
    expect(find.byKey(const Key('lookup-post-body')), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('a valid code says Give a sticker after confirming', (
    tester,
  ) async {
    final calls = await pumpScreen(tester);
    await check(tester, ' hm-7kqx ');
    await confirm(tester);
    expect(calls, ['hm-7kqx']);
    expect(find.text('Give a sticker'), findsOneWidget);
  });

  testWidgets('a code with a step missing cannot be confirmed', (tester) async {
    await pumpScreen(tester, find: (_) async => lookup(post: false));
    await check(tester, 'HM-7KQX');
    expect(find.text('No qualifying feed post yet'), findsOneWidget);
    final button = tester.widget<DeskButton>(
      find.byKey(const Key('sticker-code-confirm')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a used code says why there is no sticker', (tester) async {
    await pumpScreen(
      tester,
      redeem: (_) async => throw const HmApiException(
        'STICKER_CODE_ALREADY_REDEEMED',
        'This sticker code was already used.',
        statusCode: 409,
      ),
    );
    await check(tester, 'HM-7KQX');
    await confirm(tester);
    expect(find.text('Give a sticker'), findsNothing);
    expect(
      find.text('No sticker. This code was already used for a sticker.'),
      findsOneWidget,
    );
  });

  testWidgets('an unknown code says it does not exist', (tester) async {
    await pumpScreen(
      tester,
      find: (_) async => throw const HmApiException(
        'STICKER_CODE_NOT_FOUND',
        'This sticker code is not valid.',
        statusCode: 404,
      ),
    );
    await check(tester, 'HM-2222');
    expect(find.textContaining('does not exist'), findsOneWidget);
  });
}
