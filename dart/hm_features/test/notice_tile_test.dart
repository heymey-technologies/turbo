// r30: activity list grouping and the buttons on a row.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

NoticeView _n(String id, String kind, DateTime at, {bool read = false}) =>
    NoticeView.fromJson({
      'id': id,
      'kind': kind,
      'actorId': 'actor-$id',
      'title': 'Asha',
      'body': 'Asha and 4 others reacted to your post',
      'createdAt': at.toUtc().toIso8601String(),
      'read': read,
      'route': kind.startsWith('post_') ? '/post/p1' : null,
      'count': 5,
    });

class _Api implements HmApi {
  final answers = <String>[];

  /// What the server says about each person: `none`, `following` or `requested`. Default `none`.
  final states = <String, String>{};

  @override
  Future<Map<String, dynamic>> publicProfile(String userId) async => {
    'id': userId,
    'displayName': 'Asha',
    'followState': states[userId] ?? 'none',
    'followers': 0,
    'following': 0,
    'posts': 0,
  };

  @override
  Future<Map<String, dynamic>> answerFollowRequest(
    String userId, {
    required bool accept,
  }) async {
    answers.add('$userId:$accept');
    return {};
  }

  final squadAnswers = <String>[];
  var markedRead = 0;

  /// How many squad answers fail before one works.
  var squadFailures = 0;

  @override
  Future<void> answerSquadJoinRequest(
    String squadId,
    String userId, {
    required bool accepted,
  }) async {
    if (squadFailures > 0) {
      squadFailures -= 1;
      throw Exception('offline');
    }
    squadAnswers.add('$squadId:$userId:$accepted');
  }

  @override
  Future<Map<String, dynamic>> markNoticesRead() async {
    markedRead += 1;
    return {};
  }

  @override
  Future<Map<String, dynamic>> follow(String userId, bool on) async => {
    'followState': on ? 'following' : 'none',
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(Widget child, _Api api) => ProviderScope(
  overrides: [hmApiProvider.overrideWithValue(api)],
  child: MaterialApp(
    theme: HmTheme.light(),
    builder: (context, c) => HmToaster(child: c!),
    home: Scaffold(body: child),
  ),
);

void main() {
  final now = DateTime(2026, 12, 4, 15);

  test('rows fall into Today, This week and Earlier', () {
    final groups = groupNotices([
      _n('a', 'post_reaction', DateTime(2026, 12, 4, 9)),
      _n('b', 'post_reaction', DateTime(2026, 12, 1, 9)),
      _n('c', 'post_reaction', DateTime(2026, 11, 1, 9)),
    ], now);
    expect(groups.keys, NoticeGroup.values);
    expect(groups[NoticeGroup.today]!.single.id, 'a');
    expect(groups[NoticeGroup.thisWeek]!.single.id, 'b');
    expect(groups[NoticeGroup.earlier]!.single.id, 'c');
  });

  test('empty groups are left out', () {
    final groups = groupNotices([
      _n('a', 'post_reaction', DateTime(2026, 12, 4, 9)),
    ], now);
    expect(groups.keys, [NoticeGroup.today]);
  });

  testWidgets('Accept answers the request from the row', (tester) async {
    final api = _Api();
    final n = _n('r1', 'follow_request', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-accept-r1')));
    await tester.pump();
    expect(api.answers, ['actor-r1:true']);
    expect(find.byKey(const Key('notice-answered-r1')), findsOneWidget);
    expect(find.byKey(const Key('notice-accept-r1')), findsNothing);
  });

  testWidgets('Follow back turns into Following', (tester) async {
    final api = _Api();
    final n = _n('f1', 'new_follower', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.pump();
    expect(find.text('Follow back'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notice-follow-f1')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('someone I already follow shows Following, not Follow back', (
    tester,
  ) async {
    final api = _Api()..states['actor-f2'] = 'following';
    final n = _n('f2', 'new_follower', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.pump();
    expect(find.text('Follow back'), findsNothing);
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('after Accept the row offers Follow back', (tester) async {
    final api = _Api();
    final n = _n('r2', 'follow_request', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-accept-r2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notice-answered-r2')), findsOneWidget);
    expect(find.text('Follow back'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notice-follow-r2')));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('Reject leaves no Follow back', (tester) async {
    final api = _Api();
    final n = _n('r3', 'follow_request', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-reject-r3')));
    await tester.pumpAndSettle();
    expect(find.text('Removed'), findsOneWidget);
    expect(find.text('Follow back'), findsNothing);
  });

  NoticeView squadNotice(String id, String kind, String? route) =>
      NoticeView.fromJson({
        'id': id,
        'kind': kind,
        'actorId': 'actor-$id',
        'title': 'Request',
        'body': 'Asha asked to join Group 4 Gang.',
        'createdAt': DateTime(2026, 12, 4, 9).toUtc().toIso8601String(),
        'read': false,
        'route': route,
      });

  testWidgets('Accept on a squad request answers it and marks it read', (
    tester,
  ) async {
    final api = _Api();
    final n = squadNotice('s1', 'squad_join_request', '/squad/sq9/requests');
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-accept-s1')));
    await tester.pumpAndSettle();
    expect(api.squadAnswers, ['sq9:actor-s1:true']);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.byKey(const Key('notice-accept-s1')), findsNothing);
    expect(find.byKey(const Key('notice-dot-s1')), findsNothing);
    expect(api.markedRead, 1);
  });

  testWidgets('Reject on a squad request shows Rejected', (tester) async {
    final api = _Api();
    final n = squadNotice('s2', 'squad_join_request', '/squad/sq9/requests');
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-reject-s2')));
    await tester.pumpAndSettle();
    expect(api.squadAnswers, ['sq9:actor-s2:false']);
    expect(find.text('Rejected'), findsOneWidget);
  });

  testWidgets('a failed squad answer keeps the buttons so it can be retried', (
    tester,
  ) async {
    final api = _Api()..squadFailures = 1;
    final n = squadNotice('s3', 'squad_join_request', '/squad/sq9/requests');
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), api));
    await tester.tap(find.byKey(const Key('notice-accept-s3')));
    await tester.pumpAndSettle();
    expect(api.squadAnswers, isEmpty);
    expect(find.byKey(const Key('notice-accept-s3')), findsOneWidget);
    expect(api.markedRead, 0);
    await tester.tap(find.byKey(const Key('notice-accept-s3')));
    await tester.pumpAndSettle();
    expect(api.squadAnswers, ['sq9:actor-s3:true']);
    expect(find.text('Accepted'), findsOneWidget);
  });

  testWidgets('a declined notice does nothing when tapped', (tester) async {
    final n = squadNotice('s4', 'squad_join_declined', null);
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), _Api()));
    await tester.tap(find.byKey(const Key('notice-s4')));
    await tester.pumpAndSettle();
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byKey(const Key('notice-accept-s4')), findsNothing);
  });

  test('squadIdOfRoute reads the squad id', () {
    expect(squadIdOfRoute('/squad/abc'), 'abc');
    expect(squadIdOfRoute('/squad/abc/requests'), 'abc');
    expect(squadIdOfRoute('/post/p1'), isNull);
    expect(squadIdOfRoute(null), isNull);
  });

  testWidgets('an unread row shows a dot', (tester) async {
    final n = _n('p1', 'post_reaction', DateTime(2026, 12, 4, 9));
    await tester.pumpWidget(_app(NoticeTile(notice: n, now: now), _Api()));
    expect(find.byKey(const Key('notice-dot-p1')), findsOneWidget);
  });
}
