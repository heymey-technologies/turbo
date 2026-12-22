import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';
import 'package:hm_features/src/expo/presentation/expo_hero_tile.dart';

import 'support/fakes.dart';

/// Test stand-in for the Expo API. Option `a` is right on every question.
class FakeExpoRepository implements ExpoRepository {
  FakeExpoRepository({
    this.stickerCode = 'HM-7K2Q',
    this.failSubmitOnce = false,
    this.passed = false,
    this.posted = false,
    this.failShareOnce = false,
  });

  /// The code the server would issue once both checklist steps are done.
  final String? stickerCode;
  bool failSubmitOnce;
  bool passed;
  bool posted;
  bool failShareOnce;
  final shares = <(String?, String)>[];
  var checklistCalls = 0;
  final submits = <(String, List<ExpoAnswer>, String)>[];
  var _keys = 0;
  var lastScreenCaptures = 0;

  @override
  Future<ExpoChallenge> fetchChallenge() async => ExpoChallenge(
    challengeId: 'challenge-1',
    secondsPerQuestion: 20,
    questions: [
      for (var i = 1; i <= 10; i++)
        ExpoQuestion(
          id: 'q$i',
          stem: 'Question stem $i',
          options: const [
            ExpoOption(id: 'a', text: 'Option A'),
            ExpoOption(id: 'b', text: 'Option B'),
          ],
        ),
    ],
  );

  @override
  Future<ExpoResult> submit(
    String challengeId,
    List<ExpoAnswer> answers, {
    required String idempotencyKey,
    int leftApp = 0,
    int screenCaptures = 0,
  }) async {
    submits.add((challengeId, answers, idempotencyKey));
    lastScreenCaptures = screenCaptures;
    if (failSubmitOnce) {
      failSubmitOnce = false;
      throw HmApiException.network();
    }
    final score = answers.where((a) => a.optionId == 'a').length;
    passed = passed || score >= 6;
    return ExpoResult(
      score: score,
      total: answers.length,
      stickerCode: passed && posted ? stickerCode : null,
      stickerWithheld: !passed
          ? 'low_score'
          : posted
          ? null
          : 'needs_post',
      results: [
        for (final a in answers)
          ExpoQuestionResult(
            questionId: a.questionId,
            correct: a.optionId == 'a',
            correctOptionId: 'a',
            explanation: 'Explanation for ${a.questionId}.',
          ),
      ],
    );
  }

  @override
  Future<StickerCode> myStickerCode() async =>
      StickerCode(code: passed && posted ? stickerCode : null, redeemed: false);

  ExpoChecklist _list() => ExpoChecklist(
    challengeDone: passed,
    challengeDetail: passed ? 'Passed with 8/10.' : '',
    postDone: posted,
    postDetail: posted ? 'Posted on your feed.' : '',
    score: passed ? 8 : null,
    total: passed ? 10 : null,
    postBody: posted
        ? 'I scored 8/10 in the HeyMey Expo Challenge at CODISSIA.'
        : null,
    shareText: passed
        ? 'I scored 8/10 in the HeyMey Expo Challenge at CODISSIA. '
              'Preparing for TNPSC Group 4.'
        : null,
    stickerCode: passed && posted ? stickerCode : null,
  );

  @override
  Future<ExpoChecklist> checklist() async {
    checklistCalls++;
    return _list();
  }

  @override
  Future<ExpoChecklist> shareResult({
    String? line,
    required String idempotencyKey,
  }) async {
    shares.add((line, idempotencyKey));
    if (failShareOnce) {
      failShareOnce = false;
      throw HmApiException.network();
    }
    posted = true;
    return _list();
  }

  @override
  String newIdempotencyKey() => 'key-${++_keys}';
}

Future<Harness> pumpExpo(WidgetTester tester, FakeExpoRepository repo) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final h = Harness(extra: [expoRepositoryProvider.overrideWithValue(repo)]);
  await tester.pumpWidget(h.app(const ExpoChallengeScreen()));
  await tester.pump();
  expect(find.byKey(const Key('expo-rules')), findsOneWidget);
  await tester.tap(find.byKey(const Key('expo-start')));
  await tester.pump();
  await tester.pump();
  return h;
}

Future<void> pick(WidgetTester tester, String optionId) async {
  await tester.tap(find.byKey(Key('expo-option-$optionId')));
  await tester.pump();
  expect(find.text('Answer locked in.'), findsOneWidget);
  await tester.pump(expoFeedbackPause);
  await tester.pump();
}

void main() {
  testWidgets(
    'Expo Challenge: answer, time out, score, then the checklist and the code',
    (tester) async {
      final repo = FakeExpoRepository();
      await pumpExpo(tester, repo);

      expect(find.text('Question 1 of 10'), findsOneWidget);
      expect(find.byKey(const Key('expo-timer-bar')), findsOneWidget);
      await pick(tester, 'a');

      // Question 2: let the 20 s bar run out.
      expect(find.text('Question 2 of 10'), findsOneWidget);
      await tester.pump(const Duration(seconds: 19));
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pump();
      expect(find.text("Time's up. On to the next one."), findsOneWidget);
      await tester.pump(expoFeedbackPause);
      await tester.pump();

      for (var i = 3; i <= 10; i++) {
        expect(find.text('Question $i of 10'), findsOneWidget);
        await pick(tester, i <= 7 ? 'a' : 'b');
      }
      await tester.pumpAndSettle();

      expect(repo.submits, hasLength(1));
      final answers = repo.submits.single.$2;
      expect(answers, hasLength(10));
      expect(answers[1].optionId, isNull);
      expect(answers[0].optionId, 'a');
      // q1 and q3 to q7 were right: a pass, so the next step is the post.
      expect(find.text('You got 6 of 10'), findsOneWidget);
      expect(find.text('Explanation for q1.'), findsOneWidget);
      expect(find.byKey(const Key('expo-collect-sticker')), findsNothing);

      await tester.tap(find.byKey(const Key('expo-next-checklist')));
      await tester.pumpAndSettle();
      expect(find.text('Passed 8/10'), findsOneWidget);
      expect(find.byKey(const Key('checklist-code')), findsNothing);

      await tester.tap(find.byKey(const Key('checklist-post')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('I scored 8/10 in the HeyMey Expo Challenge'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('composer-line')),
        ' Group 4 in June ',
      );
      await tester.tap(find.byKey(const Key('composer-send')));
      await tester.pumpAndSettle();

      expect(repo.shares.single.$1, 'Group 4 in June');
      expect(find.text('2 of 2 steps done'), findsOneWidget);
      expect(find.text('HM-7K2Q'), findsOneWidget);
      expect(find.text('Show this to the staff'), findsOneWidget);
    },
  );

  testWidgets('a failed submit retries with the same Idempotency-Key', (
    tester,
  ) async {
    final repo = FakeExpoRepository(failSubmitOnce: true);
    await pumpExpo(tester, repo);
    for (var i = 1; i <= 10; i++) {
      await pick(tester, 'a');
    }
    await tester.pumpAndSettle();
    expect(find.text('Send again'), findsOneWidget);

    await tester.tap(find.text('Send again'));
    await tester.pumpAndSettle();
    expect(repo.submits, hasLength(2));
    expect(repo.submits[0].$3, repo.submits[1].$3);
    expect(find.text('You got 10 of 10'), findsOneWidget);
  });

  testWidgets('a low score shows no checklist button', (tester) async {
    final repo = FakeExpoRepository();
    await pumpExpo(tester, repo);
    for (var i = 1; i <= 10; i++) {
      await pick(tester, 'b');
    }
    await tester.pumpAndSettle();
    expect(find.text('You got 0 of 10'), findsOneWidget);
    expect(find.byKey(const Key('expo-next-checklist')), findsNothing);
    expect(find.byKey(const Key('expo-no-sticker')), findsOneWidget);
  });

  Future<void> pumpChecklist(
    WidgetTester tester,
    FakeExpoRepository repo,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = Harness(extra: [expoRepositoryProvider.overrideWithValue(repo)]);
    await tester.pumpWidget(h.app(const ExpoChecklistScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('checklist before the challenge: start, post step locked', (
    tester,
  ) async {
    final repo = FakeExpoRepository();
    await pumpChecklist(tester, repo);
    expect(find.text('0 of 2 steps done'), findsOneWidget);
    expect(find.byKey(const Key('checklist-start')), findsOneWidget);
    expect(find.byKey(const Key('checklist-post')), findsNothing);
    expect(find.text('Unlocks after you pass the challenge.'), findsOneWidget);
    expect(find.byKey(const Key('checklist-code')), findsNothing);
  });

  testWidgets('"I already posted" asks the server again', (tester) async {
    final repo = FakeExpoRepository(passed: true);
    await pumpChecklist(tester, repo);
    expect(find.text('1 of 2 steps done'), findsOneWidget);
    final before = repo.checklistCalls;
    repo.posted = true; // the user posted from the feed in the meantime
    await tester.tap(find.byKey(const Key('checklist-recheck')));
    await tester.pumpAndSettle();
    expect(repo.checklistCalls, greaterThan(before));
    expect(find.text('HM-7K2Q'), findsOneWidget);
  });

  testWidgets('a failed post shows the error and retries with the same key', (
    tester,
  ) async {
    final repo = FakeExpoRepository(passed: true, failShareOnce: true);
    await pumpChecklist(tester, repo);
    await tester.tap(find.byKey(const Key('checklist-post')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('composer-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('composer-error')), findsOneWidget);
    await tester.tap(find.byKey(const Key('composer-send')));
    await tester.pumpAndSettle();
    expect(repo.shares, hasLength(2));
    expect(repo.shares[0].$2, repo.shares[1].$2);
    expect(repo.shares[1].$1, isNull);
    expect(find.text('HM-7K2Q'), findsOneWidget);
  });

  testWidgets('Today tile shows checklist progress, then invites', (
    tester,
  ) async {
    final repo = FakeExpoRepository(passed: true);
    final h = Harness(extra: [expoRepositoryProvider.overrideWithValue(repo)]);
    var opened = 0;
    await tester.pumpWidget(
      h.app(Scaffold(body: ExpoEntryTile(onOpen: () => opened++))),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 done'), findsOneWidget);
    expect(find.text('Post'), findsOneWidget);
    await tester.tap(find.byKey(const Key('today-expo-hero')));
    await tester.pumpAndSettle();
    expect(
      opened,
      0,
    ); // passed: the tile opens the checklist, not the challenge
    expect(find.byType(ExpoChecklistScreen), findsOneWidget);
  });

  testWidgets('Today tile invites friends once the code is earned', (
    tester,
  ) async {
    final repo = FakeExpoRepository(passed: true, posted: true);
    final h = Harness(extra: [expoRepositoryProvider.overrideWithValue(repo)]);
    await tester.pumpWidget(
      h.app(Scaffold(body: ExpoEntryTile(onOpen: () {}))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('today-invite')), findsOneWidget);
  });

  testWidgets('sticker screen without a code explains how to get one', (
    tester,
  ) async {
    final repo = FakeExpoRepository(stickerCode: null);
    final h = Harness(extra: [expoRepositoryProvider.overrideWithValue(repo)]);
    await tester.pumpWidget(h.app(const StickerScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sticker-none')), findsOneWidget);
  });

  test('parses the contract JSON', () {
    final c = ExpoJson.challenge({
      'challengeId': 'c1',
      'secondsPerQuestion': 20,
      'questions': [
        {
          'id': 'q1',
          'stem': 'Stem',
          'options': [
            {'id': 'o1', 'text': 'One'},
          ],
        },
      ],
    });
    expect(c.questions.single.options.single.text, 'One');
    final r = ExpoJson.result({
      'score': 1,
      'total': 1,
      'stickerCode': null,
      'results': [
        {
          'questionId': 'q1',
          'correct': true,
          'correctOptionId': 'o1',
          'explanation': 'Why',
        },
      ],
    });
    expect(r.stickerCode, isNull);
    expect(r.results.single.correct, isTrue);
    expect(
      ExpoJson.sticker({'code': 'HM-7K2Q', 'redeemed': true}).redeemed,
      isTrue,
    );
    final l = parseExpoChecklist({
      'steps': [
        {'key': 'challenge', 'done': true, 'detail': 'Passed with 8/10.'},
        {'key': 'post', 'done': false, 'detail': 'Share your result.'},
      ],
      'challenge': {'score': 8, 'total': 10, 'passMark': 6},
      'post': null,
      'shareText': 'I scored 8/10.',
      'stickerCode': null,
      'redeemed': false,
    });
    expect(l.challengeDone, isTrue);
    expect(l.postDone, isFalse);
    expect(l.stepsDone, 1);
    expect(l.score, 8);
    expect(l.shareText, 'I scored 8/10.');
    expect(parseExpoChecklist(const {}).stepsDone, 0);
  });
}
