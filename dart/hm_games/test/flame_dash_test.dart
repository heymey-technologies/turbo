import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_games/hm_games.dart';
import 'package:material_ui/material_ui.dart';

DashCourse _course() => DashCourse.fromJson({
  'digest': 'abcdef0123456789',
  'practice': false,
  'startedAt': '2026-12-04T06:30:00.000Z',
  'durationMs': 60000,
  'gates': [
    for (var i = 0; i < 12; i++)
      {
        'index': i,
        'prompt': 'Question $i?',
        'lanes': [
          {'id': 'a', 'text': 'First $i'},
          {'id': 'b', 'text': 'Second $i'},
        ],
        'opensAtMs': 3000 + i * 4583,
        'closesAtMs': 3000 + (i + 1) * 4583,
      },
  ],
});

Widget _app(Widget child, {bool calm = false, bool textBig = false}) => HmModes(
  calm: calm,
  child: MaterialApp(
    theme: HmTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textBig ? 2.0 : 1.0)),
      child: Scaffold(body: child),
    ),
  ),
);

void main() {
  group('DashRun', () {
    test('only accepts a tap in an open gate, after the reaction minimum', () {
      final run = DashRun(_course());
      expect(run.inCountdown(1000), isTrue);
      expect(run.countdownNumber(0), 3);
      expect(run.countdownNumber(2500), 1);
      expect(run.choose('a', 1000), isFalse, reason: 'countdown');
      expect(run.choose('a', 3100), isFalse, reason: 'too soon after open');
      expect(run.choose('z', 3500), isFalse, reason: 'unknown lane');
      expect(run.choose('a', 3500), isTrue);
      expect(run.choose('b', 3600), isFalse, reason: 'already answered');
      expect(run.choose('b', 60000), isFalse, reason: 'after the last gate');
      expect(run.answeredCount, 1);
      expect(run.laneChosen(0), 'a');
      expect(run.choices.single.toJson(), {
        'gate': 0,
        'lane': 'a',
        'atMs': 3500,
      });
      expect(run.isFinished(59999), isFalse);
      expect(run.isFinished(60000), isTrue);
      expect(run.gateAt(3000 + 4583 * 12), isNull);
    });

    test('keeps choices in gate order', () {
      final run = DashRun(_course());
      run.choose('b', 3000 + 4583 + 400);
      run.choose('a', 3500);
      expect(run.choices.map((c) => c.gate), [0, 1]);
    });
  });

  group('FlameDashPlayer', () {
    testWidgets(
      'counts down 3-2-1, shows a gate, locks a tap and hands every tap back at 60 s',
      (tester) async {
        List<DashChoice>? done;
        final haptics = <bool>[];
        await tester.pumpWidget(
          _app(
            FlameDashPlayer(
              course: _course(),
              onFinished: (c) => done = c,
              haptic: haptics.add,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byKey(const Key('dash-countdown')), findsOneWidget);
        expect(find.byKey(const Key('dash-canvas')), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 3500));
        expect(find.byKey(const Key('dash-prompt')), findsOneWidget);
        expect(find.text('Question 0?'), findsOneWidget);
        await tester.tap(find.byKey(const Key('lane-b')));
        await tester.pump();
        expect(find.text('1 of 12 locked in'), findsOneWidget);
        expect(haptics, [false]);
        await tester.tap(find.byKey(const Key('lane-a')));
        await tester.pump();
        expect(haptics, hasLength(1), reason: 'a gate takes one tap');
        await tester.pump(const Duration(seconds: 60));
        expect(done, isNotNull);
        expect(done!.single.lane, 'b');
        expect(find.text('0 s'), findsOneWidget);
      },
    );

    testWidgets('Calm Mode is a still, tap-based version with no canvas', (
      tester,
    ) async {
      List<DashChoice>? done;
      await tester.pumpWidget(
        _app(
          FlameDashPlayer(
            course: _course(),
            onFinished: (c) => done = c,
            haptic: (_) {},
          ),
          calm: true,
        ),
      );
      expect(find.byKey(const Key('dash-canvas')), findsNothing);
      await tester.pump(const Duration(milliseconds: 3600));
      expect(find.byKey(const Key('lane-a')), findsOneWidget);
      await tester.tap(find.byKey(const Key('lane-a')));
      await tester.pump(const Duration(seconds: 61));
      expect(done?.single.lane, 'a');
    });

    testWidgets('restores a run already in progress and finishes on time', (
      tester,
    ) async {
      List<DashChoice>? done;
      await tester.pumpWidget(
        _app(
          FlameDashPlayer(
            course: _course(),
            startOffsetMs: 20000,
            onFinished: (c) => done = c,
            haptic: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byKey(const Key('dash-countdown')), findsNothing);
      await tester.pump(const Duration(seconds: 41));
      expect(done, isEmpty);
    });

    testWidgets(
      'stacks lanes at 200% text and every lane is a labelled button',
      (tester) async {
        tester.view.physicalSize = const Size(400, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final sem = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            FlameDashPlayer(
              course: _course(),
              startOffsetMs: 3600,
              onFinished: (_) {},
              haptic: (_) {},
            ),
            textBig: true,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('First 0'), findsOneWidget);
        sem.dispose();
        await tester.pump(const Duration(seconds: 61));
      },
    );
  });
}
