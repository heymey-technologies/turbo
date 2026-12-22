import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    List<Map<String, Object?>> items,
  ) async {
    tester.view.physicalSize = const Size(1400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          modSummaryProvider.overrideWith(
            (_) async => {
              'waiting': items.length,
              'autoFlagged': 0,
              'actionedToday': 2,
              'appealsOpen': 1,
            },
          ),
          modCasesProvider.overrideWith(
            (_) async => {
              'items': items,
              'total': items.length,
              'guidelines': ['Be kind: no insults, bullying or harassment.'],
            },
          ),
        ],
        child: MaterialApp(
          theme: HmTheme.dark(),
          home: const Scaffold(body: ModerationScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an empty queue says all clear', (tester) async {
    await pump(tester, []);
    expect(find.text('All clear. Nothing waiting.'), findsOneWidget);
  });

  testWidgets('a case shows its content, reasons and quick actions', (
    tester,
  ) async {
    await pump(tester, [
      {
        'id': '0193a000-0000-7000-8000-000000000077',
        'targetKind': 'chat_message',
        'snapshot': 'reported words',
        'context': null,
        'squadName': 'Group 4 squad',
        'status': 'waiting',
        'autoFlagged': false,
        'reporterCount': 3,
        'reasons': ['harassment'],
        'action': null,
        'reasonShown': null,
        'internalNote': null,
        'decidedAt': null,
        'createdAt': '2026-11-29T10:00:00Z',
        'targetUserId': null,
      },
    ]);
    expect(find.text('reported words'), findsOneWidget);
    expect(find.text('Harassment'), findsOneWidget);
    expect(find.text('3 reporters'), findsOneWidget);
    // Warning asks for the guideline reason before acting.
    await tester.tap(
      find.byKey(const Key('case-0193a000-0000-7000-8000-000000000077-warn')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Warn: reason shown to the user'), findsOneWidget);
    final apply = tester.widget<FilledButton>(
      find.byKey(const Key('reason-confirm')),
    );
    expect(apply.onPressed, isNull);
  });

  testWidgets('a feed case is labelled as a feed post and can be filtered', (
    tester,
  ) async {
    await pump(tester, [
      {
        'id': '0193a000-0000-7000-8000-000000000078',
        'targetKind': 'post',
        'snapshot': 'a reported post',
        'context': null,
        'squadName': null,
        'status': 'waiting',
        'autoFlagged': false,
        'reporterCount': 1,
        'reasons': ['spam'],
        'action': null,
        'reasonShown': null,
        'internalNote': null,
        'decidedAt': null,
        'createdAt': '2026-11-29T10:00:00Z',
        'targetUserId': null,
      },
    ]);
    expect(find.text('Feed post'), findsOneWidget);
    expect(find.text('Hide content'), findsOneWidget);
    expect(find.byKey(const Key('mod-scope-feed')), findsOneWidget);
  });
}
