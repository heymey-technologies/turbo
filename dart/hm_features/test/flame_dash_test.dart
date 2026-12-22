import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';
import 'package:hm_games/hm_games.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

Map<String, dynamic> _stateJson({
  String status = 'ready',
  bool asleep = false,
  bool optIn = false,
  bool trail = false,
  Map<String, dynamic>? result,
  List<Map<String, dynamic>> board = const [],
}) => {
  'day': '2026-12-04',
  'examCode': 'tnpsc-group-4',
  'asleep': asleep,
  'status': status,
  'rules': {
    'durationSeconds': 60,
    'correctPoints': 100,
    'comboBonusPerStep': 10,
    'comboStepsMax': 5,
    'speedBonusMax': 40,
  },
  'finishPoints': 10,
  'result': result,
  'boardOptIn': optIn,
  'flameTrailToday': trail,
  'board': board,
};

Map<String, dynamic> _resultJson({
  bool notCounted = false,
  bool practice = false,
  List<Map<String, dynamic>> board = const [],
}) => {
  'practice': practice,
  'score': 640,
  'correctCount': 5,
  'totalGates': 12,
  'accuracyPercent': 42,
  'bestCombo': 3,
  'pointsAwarded': notCounted || practice ? 0 : 10,
  'notCounted': notCounted,
  'review': [
    {
      'gate': 0,
      'prompt': 'Capital of Tamil Nadu?',
      'chosenLane': 'b',
      'correct': false,
      'correctText': 'Chennai',
      'explanationMarkdown': 'Chennai is the capital.',
    },
    {
      'gate': 1,
      'prompt': 'Largest state by area?',
      'chosenLane': null,
      'correct': false,
      'correctText': 'Rajasthan',
      'explanationMarkdown': '',
    },
    {
      'gate': 2,
      'prompt': 'National animal?',
      'chosenLane': 'a',
      'correct': true,
      'correctText': 'Tiger',
      'explanationMarkdown': '',
    },
  ],
  'board': board,
};

Map<String, dynamic> _courseJson({bool practice = false}) => {
  'digest': 'abcdef0123456789',
  'practice': practice,
  'startedAt': '2026-11-25T04:30:00.000Z',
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
};

class FakeDash implements FlameDashRepository {
  Map<String, dynamic> state_ = _stateJson();
  Object? stateError;
  Object? submitError;
  final started = <bool>[];
  final sent = <List<DashChoice>>[];
  final boardCalls = <bool>[];

  @override
  Future<DashStateView> state(String examCode) async {
    final e = stateError;
    if (e != null) throw e;
    return DashStateView.fromJson(state_);
  }

  @override
  Future<DashCourse> start(String examCode, {bool practice = false}) async {
    started.add(practice);
    return DashCourse.fromJson(_courseJson(practice: practice));
  }

  @override
  Future<DashResultView> submit(
    String examCode,
    DashCourse course,
    List<DashChoice> choices,
  ) async {
    final e = submitError;
    if (e != null) {
      submitError = null;
      throw e;
    }
    sent.add(choices);
    return DashResultView.fromJson(_resultJson(practice: course.practice));
  }

  @override
  Future<bool> setBoard({required bool optIn}) async {
    boardCalls.add(optIn);
    state_ = _stateJson(optIn: optIn);
    return optIn;
  }
}

void main() {
  Harness harness(FakeDash dash, {bool storySeen = true}) {
    final h = Harness(
      now: DateTime.utc(2026, 11, 25, 4, 30),
      extra: [
        flameDashRepositoryProvider.overrideWithValue(dash),
        mainExamCodeProvider.overrideWith((ref) async => 'tnpsc-group-4'),
      ],
    );
    if (storySeen) {
      h.container
          .read(secureKeyValueProvider)
          .write('hm-story-flame-dash', '1');
    }
    return h;
  }

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> open(
    WidgetTester tester,
    FakeDash dash, {
    double textScale = 1,
  }) async {
    phone(tester);
    await tester.pumpWidget(
      harness(dash).app(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: const FlameDashScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows the rules, what is awarded and the board toggle before the first run',
    (tester) async {
      final dash = FakeDash();
      await open(tester, dash);
      expect(find.byKey(const Key('dash-rules')), findsOneWidget);
      expect(find.textContaining('Skill only'), findsOneWidget);
      expect(find.textContaining('earn 10 Points'), findsOneWidget);
      expect(find.textContaining('scores 100'), findsOneWidget);
      expect(find.textContaining('There is no public board'), findsOneWidget);
      expect(
        find.textContaining(
          RegExp('casino|jackpot|lost|streak', caseSensitive: false),
        ),
        findsNothing,
      );
      expect(find.text('Start my run'), findsOneWidget);
    },
  );

  testWidgets('the friends board toggle saves the choice', (tester) async {
    final dash = FakeDash();
    await open(tester, dash);
    await tester.tap(find.byKey(const Key('dash-board-toggle')));
    await tester.pumpAndSettle();
    expect(dash.boardCalls, [true]);
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const Key('dash-board-toggle')))
          .value,
      isTrue,
    );
  });

  testWidgets('says so kindly when there are not enough questions', (
    tester,
  ) async {
    final dash = FakeDash()
      ..state_ = _stateJson(status: 'not_enough_questions');
    await open(tester, dash);
    expect(
      find.textContaining('not enough questions for your exam yet'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('dash-start')), findsNothing);
  });

  testWidgets('says games are sleeping', (tester) async {
    final dash = FakeDash()..state_ = _stateJson(asleep: true);
    await open(tester, dash);
    expect(find.textContaining('Games are sleeping'), findsOneWidget);
    expect(find.byKey(const Key('dash-start')), findsNothing);
  });

  testWidgets('shows no flame trail line unless it was earned', (tester) async {
    await open(tester, FakeDash());
    expect(find.byKey(const Key('dash-trail')), findsNothing);
  });

  testWidgets(
    'shows the flame trail line when yesterday topped the friends board',
    (tester) async {
      await open(tester, FakeDash()..state_ = _stateJson(trail: true));
      expect(find.byKey(const Key('dash-trail')), findsOneWidget);
    },
  );

  testWidgets('a failed load explains and retries', (tester) async {
    final dash = FakeDash()..stateError = HmApiException.network();
    await open(tester, dash);
    expect(find.text('Try again'), findsOneWidget);
    dash.stateError = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dash-rules')), findsOneWidget);
  });

  testWidgets(
    'plays a run, sends every tap, then shows the review with the right answers',
    (tester) async {
      final dash = FakeDash();
      await open(tester, dash);
      await tester.tap(find.byKey(const Key('dash-start')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(dash.started, [false]);
      expect(find.byKey(const Key('dash-countdown')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 3600));
      await tester.tap(find.byKey(const Key('lane-b')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(dash.sent.single.single.lane, 'b');
      expect(find.byKey(const Key('dash-result')), findsOneWidget);
      expect(find.text('640'), findsOneWidget);
      expect(find.textContaining('+10 Points'), findsOneWidget);
      expect(find.textContaining('The right answer: Chennai'), findsOneWidget);
      expect(
        find.textContaining('No answer. The right answer: Rajasthan'),
        findsOneWidget,
      );
      expect(find.textContaining('Right: Tiger'), findsOneWidget);
      expect(find.textContaining('Chennai is the capital.'), findsOneWidget);
      expect(
        find.textContaining('A new course opens tomorrow'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('dash-board-empty')), findsOneWidget);
    },
  );

  testWidgets(
    'keeps the run on the phone when sending fails and sends it again on retry',
    (tester) async {
      final dash = FakeDash()..submitError = HmApiException.network();
      await open(tester, dash);
      await tester.tap(find.byKey(const Key('dash-start')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 3600));
      await tester.tap(find.byKey(const Key('lane-a')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(find.text('Your run is saved on this phone'), findsOneWidget);
      await tester.tap(find.text('Send my run again'));
      await tester.pumpAndSettle();
      expect(dash.sent.single.single.lane, 'a');
      expect(find.byKey(const Key('dash-result')), findsOneWidget);
    },
  );

  testWidgets(
    'after the scored run: result, a not-counted run explained, practice earns nothing',
    (tester) async {
      final dash = FakeDash()
        ..state_ = _stateJson(
          status: 'played',
          optIn: true,
          result: _resultJson(
            notCounted: true,
            board: [
              {'displayName': 'Me', 'score': 0, 'isMe': true},
            ],
          ),
        );
      await open(tester, dash);
      expect(find.textContaining('could not be counted'), findsOneWidget);
      expect(find.text('Me (you)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('dash-practice')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('dash-practice')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(dash.started, [true]);
      expect(find.byKey(const Key('dash-player')), findsOneWidget);
      await tester.pump(const Duration(seconds: 61));
      await tester.pumpAndSettle();
      expect(find.textContaining('Practice: not recorded'), findsOneWidget);
    },
  );

  testWidgets('the one-time story card explains the game on the first visit', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(
      harness(FakeDash(), storySeen: false).app(const FlameDashScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Meet Flame Dash'), findsOneWidget);
  });

  testWidgets(
    'the hub and Today card opens the game with no network call of its own',
    (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(FakeDash()).app(const Scaffold(body: FlameDashCard())),
      );
      expect(find.text('Flame Dash'), findsOneWidget);
      await tester.tap(find.byKey(const Key('play-flame-dash')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dash-rules')), findsOneWidget);
    },
  );

  testWidgets('the rules screen fits at 200% text', (tester) async {
    await open(tester, FakeDash(), textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the result screen fits at 200% text', (tester) async {
    final dash = FakeDash()
      ..state_ = _stateJson(status: 'played', result: _resultJson());
    await open(tester, dash, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('dash-result')), findsOneWidget);
  });
}
