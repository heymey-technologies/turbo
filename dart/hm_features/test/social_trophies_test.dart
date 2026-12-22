// r22: followers and following lists, the inbox, the foreground notification, and trophies from the catalogue.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/plan_fakes.dart' show sampleSettings;

Map<String, dynamic> _row(
  String id,
  String name, {
  bool following = false,
  bool me = false,
  String? track = 'tnpsc-group-4',
}) => {
  'id': id,
  'displayName': name,
  'avatarId': null,
  'avatarKey': null,
  'trackCode': track,
  'followedByMe': following,
  'isMe': me,
};

Map<String, dynamic> _notice(String id, String body, {bool read = false}) => {
  'id': id,
  'kind': 'new_follower',
  'actorId': 'u-$id',
  'title': 'New follower',
  'body': body,
  'createdAt': '2026-12-02T06:00:00.000Z',
  'read': read,
};

class _FakeApi implements HmApi {
  final calls = <String>[];
  Object? listError;
  Object? followError;
  List<Map<String, dynamic>> pageOne = [];
  String? firstCursor;
  List<Map<String, dynamic>> pageTwo = [];
  Object? secondPageError;
  List<Map<String, dynamic>> notices = [];
  List<Map<String, dynamic>> earned = [];

  @override
  Future<Map<String, dynamic>> listFollowers(
    String userId, {
    String? cursor,
  }) async {
    calls.add('followers:$userId:${cursor ?? '-'}');
    if (listError != null) throw listError!;
    if (cursor != null) {
      if (secondPageError != null) throw secondPageError!;
      return {'items': pageTwo, 'nextCursor': null};
    }
    return {'items': pageOne, 'nextCursor': firstCursor};
  }

  @override
  Future<Map<String, dynamic>> listFollowing(
    String userId, {
    String? cursor,
  }) async {
    calls.add('following:$userId');
    return {'items': pageOne, 'nextCursor': null};
  }

  @override
  Future<Map<String, dynamic>> follow(String userId, bool on) async {
    calls.add('follow:$userId:$on');
    if (followError != null) throw followError!;
    return {};
  }

  @override
  Future<Map<String, dynamic>> listMyNotices({String? cursor}) async {
    calls.add('notices');
    return {
      'items': notices,
      'nextCursor': null,
      'unread': notices.where((n) => n['read'] != true).length,
    };
  }

  @override
  Future<Map<String, dynamic>> getMyProgress() async => {
    'xp': 0,
    'level': 1,
    'levelStartXp': 0,
    'nextLevelXp': 100,
    'points': 0,
    'checkedInToday': false,
    'trophies': earned,
  };

  @override
  Future<Map<String, dynamic>> markTrophiesSeen() async {
    calls.add('seen');
    return {'marked': earned.length};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Notifier implements LocalNotifier {
  final shown = <String>[];

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async => shown.add('$title|$body');
}

Widget _app(
  Widget child,
  List<Override> overrides, {
  double textScale = 1,
  bool reduceMotion = false,
}) => ProviderScope(
  key: UniqueKey(),
  retry: (_, _) => null,
  overrides: overrides,
  child: MaterialApp(
    theme: HmTheme.light(),
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
      ),
      child: HmToaster(child: c!),
    ),
    home: child,
  ),
);

void main() {
  group('followers list', () {
    testWidgets('shows people with name, exam and a Follow button', (
      tester,
    ) async {
      final api = _FakeApi()
        ..pageOne = [
          _row('a', 'Kavi'),
          _row('b', 'Arun', following: true, track: null),
          _row('me', 'Me', me: true),
        ];
      await tester.pumpWidget(
        _app(const FollowListScreen(userId: 'u1', kind: FollowKind.followers), [
          hmApiProvider.overrideWithValue(api),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('Followers'), findsOneWidget);
      expect(find.text('Kavi'), findsOneWidget);
      expect(find.text('TNPSC Group 4'), findsNWidgets(2));
      expect(find.text('Follow'), findsOneWidget);
      expect(find.text('Following'), findsOneWidget);
      // No button on my own row.
      expect(find.byKey(const Key('follow-toggle-me')), findsNothing);
    });

    testWidgets('Follow changes the button at once and tells the server', (
      tester,
    ) async {
      final api = _FakeApi()..pageOne = [_row('a', 'Kavi')];
      await tester.pumpWidget(
        _app(const FollowListScreen(userId: 'u1', kind: FollowKind.followers), [
          hmApiProvider.overrideWithValue(api),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('follow-toggle-a')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('follow:a:true'));
      expect(find.text('Following'), findsOneWidget);
    });

    testWidgets('a refused follow goes back to Follow and says why', (
      tester,
    ) async {
      final api = _FakeApi()
        ..pageOne = [_row('a', 'Kavi')]
        ..followError = const HmApiException(
          'FEED_RESTRICTED',
          'Your account is limited right now.',
          statusCode: 403,
        );
      await tester.pumpWidget(
        _app(const FollowListScreen(userId: 'u1', kind: FollowKind.followers), [
          hmApiProvider.overrideWithValue(api),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('follow-toggle-a')));
      await tester.pumpAndSettle();
      expect(find.text('Follow'), findsOneWidget);
      expect(find.textContaining('limited'), findsWidgets);
    });

    testWidgets('empty list explains itself, for me and for someone else', (
      tester,
    ) async {
      final api = _FakeApi();
      await tester.pumpWidget(
        _app(const FollowListScreen(userId: 'u1', kind: FollowKind.followers), [
          hmApiProvider.overrideWithValue(api),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('No followers yet'), findsOneWidget);
      await tester.pumpWidget(
        _app(
          const FollowListScreen(
            userId: 'u2',
            kind: FollowKind.following,
            ownerName: 'Kavi',
          ),
          [hmApiProvider.overrideWithValue(api)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kavi is not following anyone yet.'), findsOneWidget);
    });

    testWidgets('a failed first load shows the reason and a retry that works', (
      tester,
    ) async {
      final api = _FakeApi()
        ..listError = const HmApiException(
          HmApiException.networkError,
          HmApiException.networkMessage,
        );
      await tester.pumpWidget(
        _app(const FollowListScreen(userId: 'u1', kind: FollowKind.followers), [
          hmApiProvider.overrideWithValue(api),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      api
        ..listError = null
        ..pageOne = [_row('a', 'Kavi')];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Kavi'), findsOneWidget);
    });

    testWidgets('loads the next page at the end and keeps the first people', (
      tester,
    ) async {
      final api = _FakeApi()
        ..pageOne = [_row('a', 'Kavi')]
        ..firstCursor = 'c1'
        ..pageTwo = [_row('b', 'Arun')];
      await tester.pumpWidget(
        _app(const FollowListScreen(userId: 'u1', kind: FollowKind.followers), [
          hmApiProvider.overrideWithValue(api),
        ]),
      );
      await tester.pumpAndSettle();
      expect(api.calls, contains('followers:u1:c1'));
      expect(find.text('Kavi'), findsOneWidget);
      expect(find.text('Arun'), findsOneWidget);
    });

    testWidgets('a failed next page keeps the list and offers a retry', (
      tester,
    ) async {
      final api = _FakeApi()
        ..pageOne = [_row('a', 'Kavi')]
        ..firstCursor = 'c1'
        ..secondPageError = Exception('boom');
      await tester.pumpWidget(
        _app(const FollowListScreen(userId: 'u1', kind: FollowKind.followers), [
          hmApiProvider.overrideWithValue(api),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kavi'), findsOneWidget);
      expect(find.byKey(const Key('follow-list-retry')), findsOneWidget);
    });

    testWidgets('holds at 200% text on a small phone', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = _FakeApi()
        ..pageOne = [
          _row('a', 'A learner with a rather long display name'),
          _row('b', 'Arun', following: true),
        ];
      await tester.pumpWidget(
        _app(const FollowListScreen(userId: 'u1', kind: FollowKind.followers), [
          hmApiProvider.overrideWithValue(api),
        ], textScale: 2),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('follow counts', () {
    testWidgets('each count opens its own list', (tester) async {
      var opened = '';
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: FollowCounts(
              followers: 1,
              following: 8,
              onOpenFollowers: () => opened = 'followers',
              onOpenFollowing: () => opened = 'following',
            ),
          ),
          const [],
        ),
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      await tester.tap(find.byKey(const Key('count-following')));
      expect(opened, 'following');
      await tester.tap(find.byKey(const Key('count-followers')));
      expect(opened, 'followers');
    });
  });

  group('inbox', () {
    testWidgets('shows who followed, with a dot on unread ones', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: NoticesBody(
              now: DateTime.utc(2026, 12, 2, 7),
              items: [
                NoticeView.fromJson(
                  _notice('n1', 'Kavi started following you.'),
                ),
                NoticeView.fromJson(
                  _notice('n2', 'Arun started following you.', read: true),
                ),
              ],
              onOpen: (_) {},
            ),
          ),
          [
            publicProfileProvider.overrideWith(
              (ref, id) async =>
                  ProfileView.fromJson({'id': id, 'displayName': 'Asha'}),
            ),
          ],
        ),
      );
      expect(find.text('Kavi started following you.'), findsOneWidget);
      expect(find.byKey(const Key('notice-dot-n1')), findsOneWidget);
      expect(find.byKey(const Key('notice-dot-n2')), findsNothing);
      expect(find.text('1h'), findsNWidgets(2));
    });

    testWidgets('an empty inbox says so', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: NoticesBody(items: const [], onOpen: (_) {}),
          ),
          const [],
        ),
      );
      expect(find.text('Nothing new'), findsOneWidget);
    });
  });

  group('foreground notification', () {
    ({ProviderContainer c, _FakeApi api, _Notifier n}) setup({
      AlertSettingsView settings = sampleSettings,
      DateTime? now,
    }) {
      final api = _FakeApi();
      final n = _Notifier();
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          hmApiProvider.overrideWithValue(api),
          localNotifierProvider.overrideWithValue(n),
          alertsRepositoryProvider.overrideWithValue(_SettingsRepo(settings)),
          nowProvider.overrideWithValue(
            () => now ?? DateTime.utc(2026, 12, 2, 6, 30),
          ),
        ],
      );
      addTearDown(c.dispose);
      return (c: c, api: api, n: n);
    }

    test(
      'the first look only records what is there; a new one is shown once',
      () async {
        final s = setup();
        s.api.notices = [_notice('n1', 'Kavi started following you.')];
        final alerter = s.c.read(noticeAlerterProvider);
        await alerter.check();
        expect(s.n.shown, isEmpty);
        s.api.notices = [
          _notice('n2', 'Arun started following you.'),
          _notice('n1', 'Kavi started following you.'),
        ];
        await alerter.check();
        await alerter.check();
        expect(s.n.shown, ['New follower|Arun started following you.']);
      },
    );

    test('switched off in Alert settings: nothing is shown', () async {
      final s = setup(settings: sampleSettings.copyWith(socialAlerts: false));
      final alerter = s.c.read(noticeAlerterProvider)..primeEmpty();
      s.api.notices = [_notice('n2', 'Arun started following you.')];
      await alerter.check();
      expect(s.n.shown, isEmpty);
    });

    test('quiet hours (India time): nothing is shown at night', () async {
      // 23:30 IST
      final s = setup(now: DateTime.utc(2026, 12, 2, 18));
      final alerter = s.c.read(noticeAlerterProvider)..primeEmpty();
      s.api.notices = [_notice('n2', 'Arun started following you.')];
      await alerter.check();
      expect(s.n.shown, isEmpty);
    });

    test('an already read notice is never shown', () async {
      final s = setup();
      final alerter = s.c.read(noticeAlerterProvider)..primeEmpty();
      s.api.notices = [
        _notice('n2', 'Arun started following you.', read: true),
      ];
      await alerter.check();
      expect(s.n.shown, isEmpty);
    });
  });

  group('trophies', () {
    TrophyListView list() => TrophyListView.fromJson({
      'items': [
        {
          'code': 'first_lamp',
          'title': 'First lamp lit',
          'description': 'You lit your first lamp.',
          'hint': 'Pass a Lit check.',
          'tier': 'bronze',
          'rewardPoints': 10,
          'progress': {'current': 1, 'target': 1},
          'unlockedAt': '2026-12-01T06:00:00.000Z',
          'celebrated': true,
        },
        {
          'code': 'lamps_10',
          'title': 'Ten lamps lit',
          'description': 'Ten lamps are lit.',
          'hint': 'Light ten topics.',
          'tier': 'silver',
          'rewardPoints': 25,
          'progress': {'current': 3, 'target': 10},
          'unlockedAt': null,
          'celebrated': false,
        },
        {
          'code': 'expo_challenge',
          'title': 'Expo Challenge finished',
          'description': 'You finished the challenge.',
          'hint': 'Finish it at the stall.',
          'tier': 'bronze',
          'rewardPoints': 0,
          'progress': null,
          'unlockedAt': null,
          'celebrated': false,
        },
      ],
    });

    testWidgets('unlocked in colour with a date, locked with hint and bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(Scaffold(body: TrophiesBody(list: list())), const []),
      );
      expect(find.text('1 of 3 unlocked'), findsOneWidget);
      expect(find.text('You lit your first lamp.'), findsOneWidget);
      expect(find.text('Unlocked 1 Dec 2026'), findsOneWidget);
      expect(find.text('10 Points earned'), findsOneWidget);
      // Locked: the hint, not the description, and a real bar.
      expect(find.text('Light ten topics.'), findsOneWidget);
      expect(find.text('Ten lamps are lit.'), findsNothing);
      expect(find.byKey(const Key('trophy-progress-lamps_10')), findsOneWidget);
      expect(find.text('3 of 10'), findsOneWidget);
      expect(find.text('25 Points when unlocked'), findsOneWidget);
      // An event trophy has no bar and no reward tag.
      expect(
        find.byKey(const Key('trophy-progress-expo_challenge')),
        findsNothing,
      );
    });

    testWidgets('holds at 200% text on a small phone', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          Scaffold(body: TrophiesBody(list: list())),
          const [],
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    test('progress is the server number, clamped to 0..1 for the bar', () {
      final t = list().items[1];
      expect(t.fraction, closeTo(0.3, 1e-9));
      expect(list().items[2].hasProgress, isFalse);
      expect(list().unlockedCount, 1);
    });

    test(
      'celebrates only trophies not shown yet, then tells the server',
      () async {
        final api = _FakeApi()
          ..earned = [
            {
              'code': 'first_lamp',
              'title': 'First lamp lit',
              'earnedAt': '2026-12-01T06:00:00.000Z',
              'celebrated': true,
            },
            {
              'code': 'first_post',
              'title': 'First post',
              'earnedAt': '2026-12-02T06:00:00.000Z',
              'celebrated': false,
            },
          ];
        final c = ProviderContainer(
          retry: (_, _) => null,
          overrides: [hmApiProvider.overrideWithValue(api)],
        );
        addTearDown(c.dispose);
        final shown = <List<String>>[];
        final celebrator = c.read(trophyCelebratorProvider);
        await celebrator.check((t) async => shown.add(t));
        expect(shown, [
          ['First post'],
        ]);
        expect(api.calls, contains('seen'));
      },
    );

    test('nothing new means no celebration and no server call', () async {
      final api = _FakeApi()
        ..earned = [
          {
            'code': 'first_lamp',
            'title': 'First lamp lit',
            'earnedAt': '2026-12-01T06:00:00.000Z',
            'celebrated': true,
          },
        ];
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [hmApiProvider.overrideWithValue(api)],
      );
      addTearDown(c.dispose);
      var called = false;
      await c.read(trophyCelebratorProvider).check((_) async => called = true);
      expect(called, isFalse);
      expect(api.calls, isNot(contains('seen')));
    });

    testWidgets(
      'the celebration names the trophy; in Calm Mode it is a plain message',
      (tester) async {
        late BuildContext ctx;
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (c) {
                ctx = c;
                return const Scaffold();
              },
            ),
            const [],
            reduceMotion: true,
          ),
        );
        unawaited(celebrateTrophies(ctx, ['First post', 'Ten followers']));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Trophy unlocked: First post'), findsOneWidget);
      },
    );
  });
}

class _SettingsRepo implements AlertsRepository {
  _SettingsRepo(this.s);
  final AlertSettingsView s;

  @override
  Future<AlertSettingsView> settings() async => s;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
