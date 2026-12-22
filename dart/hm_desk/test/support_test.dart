import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

const id = '0193a000-0000-7000-8000-000000000042';

void main() {
  testWidgets('inbox shows live counts, filters and ticket rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1500, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          supportSummaryProvider.overrideWith(
            (_) async => {
              'open': 3,
              'waitingOnUs': 2,
              'waitingOnUser': 1,
              'solvedThisWeek': 7,
              'mine': 0,
              'unassigned': 3,
              'byCategory': {'billing': 1},
              'medianFirstReplyMinutes': 18,
            },
          ),
          supportInboxProvider.overrideWith(
            (_) async => {
              'total': 1,
              'items': [
                {
                  'id': id,
                  'number': 1405,
                  'subject': 'Question typos in Unit 3',
                  'category': 'content_mistake',
                  'priority': 'normal',
                  'status': 'waiting_on_us',
                  'assigneeId': null,
                  'userName': 'Kumar',
                  'createdAt': '2026-11-29T09:00:00Z',
                  'updatedAt': '2026-11-29T09:00:00Z',
                },
              ],
            },
          ),
        ],
        child: MaterialApp(
          theme: HmTheme.dark(),
          home: const Scaffold(body: SupportScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('18m'), findsOneWidget);
    expect(find.text('#1405  Question typos in Unit 3'), findsOneWidget);
    expect(find.text('Pick a ticket to preview it.'), findsOneWidget);
    // Bulk actions are off until a ticket is ticked.
    final close = tester.widget<OutlinedButton>(
      find.byKey(const Key('support-bulk-close')),
    );
    expect(close.onPressed, isNull);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(find.text('1 selected'), findsOneWidget);
  });

  test('saved replies fill the display name', () {
    expect(fillReply('Hi {display_name}, done.', 'Kumar'), 'Hi Kumar, done.');
  });
}
