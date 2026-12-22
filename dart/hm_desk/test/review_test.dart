import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

Future<void> pump(WidgetTester tester, Map<String, dynamic> queue) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        reviewSummaryProvider.overrideWith(
          (_) async => {
            'questionsWaiting': 2,
            'lessonsWaiting': 0,
            'verifiedThisWeek': 5,
            'rejectedTotal': 1,
            'reportsOpen': 3,
          },
        ),
        reviewQueueProvider.overrideWith((_) async => queue),
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: const Scaffold(body: ReviewScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('queue shows live counts and rows', (tester) async {
    await pump(tester, {
      'total': 1,
      'items': [
        {
          'id': '0193a000-0000-7000-8000-00000000abcd',
          'kind': 'question',
          'preview': 'In which year did the Battle of Adyar take place?',
          'topicId': '0193a000-0000-7000-8000-000000000001',
          'topicLabel': 'Group 4 · History',
          'sourceKind': 'textbook',
          'status': 'in_review',
          'createdAt': '2026-11-28T10:00:00Z',
        },
      ],
    });
    expect(find.text('Review queue'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Q-00ABCD'), findsOneWidget);
    expect(find.text('In review'), findsOneWidget);
    expect(find.text('Showing 1–1 of 1 items'), findsOneWidget);
  });

  testWidgets('an empty queue says all clear and disables Start', (
    tester,
  ) async {
    await pump(tester, {'total': 0, 'items': <Object>[]});
    expect(find.text('All clear. Nothing waiting for review.'), findsOneWidget);
    final start = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('review-start')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(start.onPressed, isNull);
  });

  test('short ids use the last six hex digits', () {
    expect(
      shortId('lesson', '0193a000-0000-7000-8000-00000000abcd'),
      'L-00ABCD',
    );
  });
}
