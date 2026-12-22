import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

/// Plan v2 screens: the exam picker, Invite friends, Rankings and the stall Sticker checklist.
void main() {
  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('TrackPicker', () {
    /// Wired to the real onboarding controller, so the limit on extra exams is the one users get.
    Future<Harness> pumpPicker(
      WidgetTester tester, {
      bool onlyForMinors = false,
    }) async {
      bigScreen(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.app(
          Scaffold(
            body: SingleChildScrollView(
              child: Consumer(
                builder: (context, ref, _) {
                  final s = ref.watch(onboardingControllerProvider);
                  final c = ref.read(onboardingControllerProvider.notifier);
                  return TrackPicker(
                    main: s.mainExam,
                    others: s.otherExams,
                    onMain: c.chooseMainExam,
                    onToggleOther: c.toggleOtherExam,
                    onClearMain: c.clearMainExam,
                    onlyForMinors: onlyForMinors,
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return h;
    }

    test('groups come from the exam data; search matches every word', () {
      final g4 = sampleTracks.first;
      expect(groupsOf(g4), {'State exams'});
      expect(groupsOf(sampleTracks[3]), {'Banking'});
      expect(groupsOf(sampleTracks[5]), {'Professional'});
      List<String> codes(List<TrackView> l) => [for (final t in l) t.code];
      expect(codes(filterExams(sampleTracks, query: 'tnpsc group 4')), [
        'tnpsc-group-4',
      ]);
      expect(codes(filterExams(sampleTracks, query: 'banking')), ['ibps-po']);
      expect(
        codes(
          filterExams(
            sampleTracks,
            filters: const ExamFilters(qualification: 'hsc'),
          ),
        ),
        ['tnpsc-group-4', 'neet-ug', 'ca-foundation'],
      );
      expect(
        codes(
          filterExams(
            sampleTracks,
            group: 'State exams',
            filters: const ExamFilters(fullOnly: true),
          ),
        ),
        ['tnpsc-group-4'],
      );
      expect(
        codes(
          filterExams(sampleTracks, filters: const ExamFilters(level: 'state')),
        ),
        ['tnpsc-group-4', 'tnpsc-group-2'],
      );
    });

    testWidgets('shows every exam under its body, with group chips', (
      tester,
    ) async {
      await pumpPicker(tester);
      expect(find.byKey(const Key('group-all')), findsOneWidget);
      expect(find.byKey(const Key('group-State exams')), findsOneWidget);
      expect(find.byKey(const Key('group-Banking')), findsOneWidget);
      expect(
        find.byKey(const Key('group-School')),
        findsNothing,
        reason: 'no school exam in the catalogue',
      );
      expect(find.byKey(const Key('track-tnpsc-group-4')), findsOneWidget);
      expect(find.byKey(const Key('track-ca-foundation')), findsOneWidget);
      expect(find.text('6 exams'), findsOneWidget);
      expect(find.text('TNPSC'), findsOneWidget, reason: 'body heading');
    });

    testWidgets('a group chip narrows the list; Clear all brings it back', (
      tester,
    ) async {
      await pumpPicker(tester);
      await tester.tap(find.byKey(const Key('group-Banking')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('track-ibps-po')), findsOneWidget);
      expect(find.byKey(const Key('track-tnpsc-group-4')), findsNothing);
      expect(find.text('1 exam'), findsOneWidget);
      await tester.tap(find.byKey(const Key('track-clear-all')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('track-tnpsc-group-4')), findsOneWidget);
    });

    testWidgets('search by body, clear it, and a no-match message', (
      tester,
    ) async {
      await pumpPicker(tester);
      await tester.enterText(find.byKey(const Key('track-search')), 'icai');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('track-ca-foundation')), findsOneWidget);
      expect(find.byKey(const Key('track-ssc-cgl')), findsNothing);

      await tester.enterText(find.byKey(const Key('track-search')), 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text('No exam matches "zzzz".'), findsOneWidget);
      await tester.tap(find.byKey(const Key('track-search-clear')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('track-ssc-cgl')), findsOneWidget);
    });

    testWidgets('the filter sheet narrows by qualification and level', (
      tester,
    ) async {
      await pumpPicker(tester);
      await tester.tap(find.byKey(const Key('track-filters')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('track-filter-sheet')), findsOneWidget);
      await tester.tap(find.byKey(const Key('filter-qualification-sslc')));
      await tester.tap(find.byKey(const Key('filter-level-state')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter-apply')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('track-tnpsc-group-4')), findsOneWidget);
      expect(find.byKey(const Key('track-tnpsc-group-2')), findsNothing);
      expect(find.byKey(const Key('track-ssc-cgl')), findsNothing);
      expect(find.text('2'), findsOneWidget, reason: 'two filters on');
    });

    testWidgets('tap to pick up to 3; the first is main; more are refused', (
      tester,
    ) async {
      final h = await pumpPicker(tester);
      await tester.tap(find.byKey(const Key('track-tnpsc-group-4')));
      await tester.pumpAndSettle();
      expect(h.state.mainExam, 'tnpsc-group-4');
      expect(find.text('TNPSC Group 4 (main)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('track-tnpsc-group-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('track-ssc-cgl')));
      await tester.pumpAndSettle();
      expect(h.state.otherExams, ['tnpsc-group-2', 'ssc-cgl']);
      expect(find.text('Your exams · 3 of 3'), findsOneWidget);

      await tester.tap(find.byKey(const Key('track-ibps-po')));
      await tester.pumpAndSettle();
      expect(h.state.otherExams, ['tnpsc-group-2', 'ssc-cgl']);
      expect(
        find.text('You can pick up to 3 exams. Remove one first.'),
        findsOneWidget,
      );

      // Tap a chosen exam again to remove it.
      await tester.tap(find.byKey(const Key('track-ssc-cgl')));
      await tester.pumpAndSettle();
      expect(h.state.otherExams, ['tnpsc-group-2']);
    });

    testWidgets('make another exam main; removing main promotes the next', (
      tester,
    ) async {
      final h = await pumpPicker(tester);
      await tester.tap(find.byKey(const Key('track-tnpsc-group-4')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('track-ssc-cgl')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chosen-ssc-cgl')));
      await tester.pumpAndSettle();
      expect(h.state.mainExam, 'ssc-cgl');
      expect(h.state.otherExams, ['tnpsc-group-4']);

      await tester.tap(find.byKey(const Key('track-ssc-cgl')));
      await tester.pumpAndSettle();
      expect(h.state.mainExam, 'tnpsc-group-4');
      expect(h.state.otherExams, isEmpty);

      await tester.tap(find.byKey(const Key('track-tnpsc-group-4')));
      await tester.pumpAndSettle();
      expect(h.state.mainExam, isNull);
      expect(find.byKey(const Key('track-chosen')), findsNothing);
    });

    testWidgets('an approved minor sees only exams written for minors', (
      tester,
    ) async {
      await pumpPicker(tester, onlyForMinors: true);
      expect(find.byKey(const Key('track-neet-ug')), findsOneWidget);
      expect(find.byKey(const Key('track-ssc-cgl')), findsNothing);
      await tester.enterText(find.byKey(const Key('track-search')), 'ssc');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('track-ssc-cgl')), findsNothing);
    });
  });

  group('Invite friends', () {
    MyReferral referral({List<InviteRow> invites = const [], InviteRow? by}) =>
        MyReferral(
          code: 'PRIYA7',
          link: 'https://heymey.app/try?ref=PRIYA7',
          rewardPoints: 100,
          daysToQualify: 5,
          monthlyCap: 10,
          joined: invites.length,
          qualified: invites.where((i) => i.status == 'rewarded').length,
          pointsEarned: 0,
          invites: invites,
          invitedBy: by,
        );

    Future<Harness> pumpInvite(WidgetTester tester, MyReferral r) async {
      bigScreen(tester);
      final h = Harness(
        extra: [myReferralProvider.overrideWith((ref) async => r)],
      );
      await tester.pumpWidget(h.app(const InviteScreen()));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets(
      'shows my code and the rules in plain words, Points never money',
      (tester) async {
        await pumpInvite(tester, referral());
        expect(find.text('Invite friends'), findsOneWidget);
        expect(find.text('PRIYA7'), findsOneWidget);
        expect(find.textContaining('You both get 100 Points'), findsOneWidget);
        expect(find.textContaining('5 different days'), findsOneWidget);
        expect(
          find.text('• Points buy cosmetics; they are never money.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('with no invites it says so and invents nobody', (
      tester,
    ) async {
      await pumpInvite(tester, referral());
      expect(find.byKey(const Key('invite-empty')), findsOneWidget);
      expect(find.text('No one has used your code yet.'), findsOneWidget);
      expect(find.textContaining('Friend 1'), findsNothing);
      expect(
        find.text('0 joined · 0 studied 5 days · 0 Points earned'),
        findsOneWidget,
      );
    });

    testWidgets('Share sends my real code and link', (tester) async {
      final h = await pumpInvite(tester, referral());
      await tester.tap(find.byKey(const Key('invite-share')));
      await tester.pump();
      expect(h.share.shared, hasLength(1));
      expect(h.share.shared.single, contains('PRIYA7'));
      expect(
        h.share.shared.single,
        contains('https://heymey.app/try?ref=PRIYA7'),
      );
    });

    testWidgets('Copy confirms with a message', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpInvite(tester, referral());
      await tester.tap(find.byKey(const Key('invite-copy')));
      await tester.pumpAndSettle();
      expect(copied, 'PRIYA7');
      expect(find.text('Code copied'), findsOneWidget);
    });

    testWidgets('lists each invite by progress, without names', (tester) async {
      await pumpInvite(
        tester,
        referral(
          invites: const [
            InviteRow(status: 'joined', studyDays: 0),
            InviteRow(status: 'studying', studyDays: 2),
            InviteRow(status: 'rewarded', studyDays: 9),
          ],
          by: const InviteRow(status: 'studying', studyDays: 1),
        ),
      );
      expect(find.text('Friend 1'), findsOneWidget);
      expect(find.text('Joined'), findsOneWidget);
      expect(find.text('Studied 2 of 5 days'), findsOneWidget);
      expect(find.text('Rewarded'), findsOneWidget);
      expect(find.text('You joined with a code'), findsOneWidget);
      expect(find.text('Studied 1 of 5 days'), findsOneWidget);
    });
  });

  group('Rankings', () {
    RankingsView board({
      bool optedIn = true,
      String? unavailable,
      String scope = 'exam',
    }) => RankingsView(
      board: 'hours',
      scope: scope,
      optedIn: optedIn,
      entries: const [],
      total: 0,
      squads: const [],
      scopeKey: 'tnpsc-group-4',
      unavailable: unavailable,
    );

    Future<void> pumpRankings(WidgetTester tester, RankingsView view) async {
      bigScreen(tester);
      final h = Harness(
        extra: [
          rankingsProvider.overrideWith(
            (ref, args) async => RankingsView(
              board: args.board,
              scope: view.scope,
              optedIn: view.optedIn,
              entries: view.entries,
              total: view.total,
              squads: view.squads,
              scopeKey: view.scopeKey,
              unavailable: view.unavailable,
            ),
          ),
        ],
      );
      await tester.pumpWidget(h.app(const RankingsScreen()));
      await tester.pumpAndSettle();
    }

    testWidgets('an empty board says so plainly and shows no one', (
      tester,
    ) async {
      await pumpRankings(tester, board());
      expect(find.text('No one is on this board yet.'), findsOneWidget);
      expect(
        find.textContaining('has logged study time in this period'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('rankings-podium-1')), findsNothing);
      expect(find.byKey(const Key('rankings-opt-in')), findsNothing);
    });

    testWidgets('the Points board has its own empty message', (tester) async {
      await pumpRankings(tester, board());
      await tester.tap(find.text('Points'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('has earned Points in this period yet'),
        findsOneWidget,
      );
    });

    testWidgets(
      'someone who has not opted in is asked first, with the switch off',
      (tester) async {
        await pumpRankings(tester, board(optedIn: false));
        expect(find.byKey(const Key('rankings-opt-in')), findsOneWidget);
        final sw = tester.widget<SwitchListTile>(
          find.byKey(const Key('rankings-opt-in-switch')),
        );
        expect(sw.value, isFalse, reason: 'never pre-ticked');
        expect(find.text('No one is on this board yet.'), findsOneWidget);
      },
    );

    testWidgets('a board that cannot be shown explains what to do', (
      tester,
    ) async {
      await pumpRankings(
        tester,
        board(unavailable: 'no_squad', scope: 'squad'),
      );
      expect(
        find.text('Join a squad to see your squad board.'),
        findsOneWidget,
      );
      expect(find.text('No one is on this board yet.'), findsNothing);
    });
  });

  group('Sticker checklist', () {
    Future<void> pumpChecklist(WidgetTester tester, ExpoChecklist list) async {
      bigScreen(tester);
      final h = Harness(
        extra: [expoRepositoryProvider.overrideWithValue(_ChecklistRepo(list))],
      );
      await tester.pumpWidget(h.app(const ExpoChecklistScreen()));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'before the challenge: step 1 open, post and code locked, no code',
      (tester) async {
        await pumpChecklist(
          tester,
          const ExpoChecklist(
            challengeDone: false,
            challengeDetail: '',
            postDone: false,
            postDetail: '',
          ),
        );
        expect(find.text('Sticker checklist'), findsOneWidget);
        expect(find.text('0 of 2 steps done'), findsOneWidget);
        expect(find.text('Pass the Expo Challenge'), findsOneWidget);
        expect(find.byKey(const Key('checklist-start')), findsOneWidget);
        expect(
          find.text('Unlocks after you pass the challenge.'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('checklist-post')), findsNothing);
        expect(
          find.text('Shows here once both steps are done.'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('checklist-code')), findsNothing);
      },
    );

    testWidgets('after passing: step 2 is open and the code still waits', (
      tester,
    ) async {
      await pumpChecklist(
        tester,
        const ExpoChecklist(
          challengeDone: true,
          challengeDetail: 'Passed with 8/10.',
          postDone: false,
          postDetail: '',
          score: 8,
          total: 10,
          shareText: 'I scored 8/10 in the HeyMey Expo Challenge.',
        ),
      );
      expect(find.text('1 of 2 steps done'), findsOneWidget);
      expect(find.text('Passed 8/10'), findsOneWidget);
      expect(find.byKey(const Key('checklist-start')), findsNothing);
      expect(find.byKey(const Key('checklist-post')), findsOneWidget);
      expect(find.byKey(const Key('checklist-recheck')), findsOneWidget);
      expect(find.byKey(const Key('checklist-code')), findsNothing);
    });

    testWidgets('both steps done: the code from the server is shown', (
      tester,
    ) async {
      await pumpChecklist(
        tester,
        const ExpoChecklist(
          challengeDone: true,
          challengeDetail: 'Passed with 8/10.',
          postDone: true,
          postDetail: 'Posted on your feed.',
          score: 8,
          total: 10,
          postBody: 'I scored 8/10 in the HeyMey Expo Challenge.',
          stickerCode: 'HM-7K2Q',
        ),
      );
      expect(find.text('2 of 2 steps done'), findsOneWidget);
      expect(find.text('Posted on your feed'), findsOneWidget);
      expect(find.text('HM-7K2Q'), findsOneWidget);
      expect(find.byKey(const Key('checklist-post')), findsNothing);
    });
  });
}

class _ChecklistRepo implements ExpoRepository {
  _ChecklistRepo(this.list);

  final ExpoChecklist list;

  @override
  Future<ExpoChecklist> checklist() async => list;

  @override
  Future<ExpoChecklist> shareResult({
    String? line,
    required String idempotencyKey,
  }) async => list;

  @override
  Future<ExpoChallenge> fetchChallenge() => throw UnimplementedError();

  @override
  Future<ExpoResult> submit(
    String challengeId,
    List<ExpoAnswer> answers, {
    required String idempotencyKey,
    int leftApp = 0,
    int screenCaptures = 0,
  }) => throw UnimplementedError();

  @override
  Future<StickerCode> myStickerCode() async =>
      StickerCode(code: list.stickerCode, redeemed: list.redeemed);

  @override
  String newIdempotencyKey() => 'k';
}
