import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  List<Override> overrides,
) async {
  tester.view.physicalSize = const Size(1400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides,
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Desk feed: empty says so', (tester) async {
    await _pump(tester, const DeskFeedScreen(), [
      deskFeedProvider.overrideWith(
        (_) async => {
          'items': <Object>[],
          'nextCursor': null,
          'guidelines': <String>[],
        },
      ),
    ]);
    expect(find.text('No posts yet.'), findsOneWidget);
  });

  testWidgets(
    'Desk feed: posts show the display name; hidden ones have no Hide button',
    (tester) async {
      Map<String, Object?> post(String id, bool hidden) => {
        'id': id,
        'kind': 'doubt',
        'body': 'body $id',
        'trackCode': null,
        'authorName': 'Kavi',
        'likeCount': 2,
        'commentCount': 1,
        'hidden': hidden,
        'createdAt': '2026-11-30T10:00:00Z',
      };
      await _pump(tester, const DeskFeedScreen(), [
        deskFeedProvider.overrideWith(
          (_) async => {
            'items': [post('a', false), post('b', true)],
            'nextCursor': null,
            'guidelines': ['Be kind: no insults, bullying or harassment.'],
          },
        ),
      ]);
      expect(find.text('Kavi'), findsNWidgets(2));
      expect(find.text('Hidden'), findsOneWidget);
      expect(find.byKey(const Key('desk-post-a-hide')), findsOneWidget);
      expect(find.byKey(const Key('desk-post-b-hide')), findsNothing);
      await tester.tap(find.byKey(const Key('desk-post-a-hide')));
      await tester.pumpAndSettle();
      expect(
        find.text('Hide content: reason shown to the user'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Growth: a card that failed says so, the rest still show', (
    tester,
  ) async {
    await _pump(tester, const GrowthScreen(), [
      deskGrowthEngagementProvider(
        30,
      ).overrideWith((_) async => {'cards': <Object>[]}),
      deskGrowthInsightsProvider(30).overrideWith(
        (_) async => {
          'range': 30,
          'days': ['2026-11-29', '2026-11-30'],
          'generatedAt': '2026-11-30T10:00:00Z',
          'cards': [
            {
              'key': 'signups',
              'ok': true,
              'reason': null,
              'data': {
                'series': [3, 4],
                'total': 7,
              },
            },
            {
              'key': 'mocks',
              'ok': false,
              'reason': 'These numbers could not be read just now.',
              'data': null,
            },
            {
              'key': 'activation',
              'ok': true,
              'reason': null,
              'data': {'signups': 0, 'activated': 0, 'ratePct': null},
            },
          ],
        },
      ),
    ]);
    expect(find.byKey(const Key('growth-signups')), findsOneWidget);
    expect(find.byType(GrowthBars), findsOneWidget);
    expect(
      find.text('These numbers could not be read just now.'),
      findsOneWidget,
    );
    expect(find.text('Nothing yet in this range.'), findsWidgets);
    expect(find.byKey(const Key('growth-range-90')), findsOneWidget);
  });

  testWidgets('Growth: engagement cards show rates, dashes and empty states', (
    tester,
  ) async {
    await _pump(tester, const GrowthScreen(), [
      deskGrowthInsightsProvider(30).overrideWith(
        (_) async => {'range': 30, 'days': <String>[], 'cards': <Object>[]},
      ),
      deskGrowthEngagementProvider(30).overrideWith(
        (_) async => {
          'cards': [
            {
              'key': 'engagement_retention',
              'ok': true,
              'reason': null,
              'data': {'d1': 0.4, 'd3': null, 'd7': null, 'd30': null},
            },
            {
              'key': 'engagement_notifications',
              'ok': true,
              'reason': null,
              'data': {
                'templates': [
                  {
                    'templateKey': 'nudge.recall_due',
                    'sent': 20,
                    'opened': 5,
                    'openRate': 0.25,
                  },
                ],
              },
            },
            {
              'key': 'engagement_features',
              'ok': false,
              'reason': 'These numbers could not be read just now.',
              'data': null,
            },
          ],
        },
      ),
    ]);
    await tester.scrollUntilVisible(
      find.byKey(const Key('growth-engagement_retention')),
      300,
    );
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('5 of 20 (25%)'), findsOneWidget);
    expect(
      find.text('These numbers could not be read just now.'),
      findsOneWidget,
    );
  });
}
