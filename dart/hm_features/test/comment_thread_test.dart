// r32: the comment thread (replies one level deep, Reply fills @name, Replying-to bar, likes, paging, error states).
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

Map<String, dynamic> _person(String id, String name) => {
  'id': id,
  'displayName': name,
  'avatarId': null,
};

Map<String, dynamic> _comment(
  String id,
  String name,
  String body, {
  String? parent,
  String? replyTo,
  int replies = 0,
  int likes = 0,
  bool liked = false,
  bool author = false,
  bool mine = false,
  bool canDelete = false,
}) => {
  'id': id,
  'body': body,
  'author': _person('u-$id', name),
  'isMine': mine,
  'createdAt': DateTime.now()
      .toUtc()
      .subtract(const Duration(days: 2))
      .toIso8601String(),
  'parentCommentId': parent,
  'replyTo': replyTo == null ? null : {'id': 'u-x', 'displayName': replyTo},
  'replyCount': replies,
  'likeCount': likes,
  'likedByMe': liked,
  'isPostAuthor': author,
  'canDelete': canDelete || mine,
};

Map<String, dynamic> _post() => {
  'id': 'p1',
  'kind': 'text',
  'body': 'Polity notes for today',
  'imageUrl': null,
  'images': const <Object>[],
  'trackCode': 'tnpsc-group-4',
  'author': _person('u-author', 'Anu'),
  'likeCount': 0,
  'reactions': {for (final r in Reaction.values) r.wire: 0},
  'myReaction': null,
  'impressions': null,
  'commentCount': 2,
  'repostCount': 0,
  'likedByMe': false,
  'savedByMe': false,
  'repostedByMe': false,
  'isMine': false,
  'createdAt': DateTime.now()
      .toUtc()
      .subtract(const Duration(days: 3))
      .toIso8601String(),
  'repostOf': null,
};

class _Api implements HmApi {
  final calls = <String>[];
  List<Map<String, dynamic>> top = [
    _comment('c1', 'Asha', 'Nice summary', replies: 2, author: false),
    _comment('c2', 'Anu', 'Thanks all', author: true),
  ];
  Map<String, List<Map<String, dynamic>>> replyPages = {
    'c1': [
      _comment('r1', 'Bala', '@Asha agree', parent: 'c1', replyTo: 'Asha'),
      _comment(
        'r2',
        'Anu',
        'Glad it helps',
        parent: 'c1',
        replyTo: 'Bala',
        author: true,
      ),
    ],
  };
  String? topCursor;
  bool failComments = false;
  bool failReplies = false;
  bool failLike = false;
  bool failSend = false;

  @override
  Future<Map<String, dynamic>> getPost(String id) async => _post();

  @override
  Future<Map<String, dynamic>> comments(String postId, {String? cursor}) async {
    calls.add('comments:${cursor ?? ''}');
    if (failComments) {
      throw const HmApiException('offline', 'Offline. Check your connection.');
    }
    if (cursor != null) {
      return {
        'items': [_comment('c3', 'Chitra', 'Second page')],
        'nextCursor': null,
      };
    }
    return {'items': top, 'nextCursor': topCursor};
  }

  @override
  Future<Map<String, dynamic>> replies(
    String commentId, {
    String? cursor,
  }) async {
    calls.add('replies:$commentId:${cursor ?? ''}');
    if (failReplies) {
      failReplies = false;
      throw const HmApiException('offline', 'Offline. Check your connection.');
    }
    final all = replyPages[commentId] ?? const [];
    return {'items': all, 'nextCursor': null};
  }

  @override
  Future<Map<String, dynamic>> addReply(String commentId, String body) async {
    calls.add('reply:$commentId:$body');
    if (failSend) {
      throw const HmApiException('FEED_RESTRICTED', 'You are muted for now.');
    }
    final n = _comment(
      'new',
      'Me',
      body,
      parent: commentId == 'r1' ? 'c1' : commentId,
      replyTo: commentId == 'r1' ? 'Bala' : 'Asha',
      mine: true,
    );
    replyPages.putIfAbsent('c1', () => []).add(n);
    return n;
  }

  @override
  Future<Map<String, dynamic>> addComment(String postId, String body) async {
    calls.add('comment:$body');
    return _comment('newtop', 'Me', body, mine: true);
  }

  @override
  Future<Map<String, dynamic>> likeComment(String id, bool on) async {
    calls.add('like:$id:$on');
    if (failLike) {
      throw const HmApiException('offline', 'Offline. Check your connection.');
    }
    return {'likeCount': on ? 1 : 0, 'likedByMe': on};
  }

  @override
  Future<void> deleteComment(String id) async => calls.add('delete:$id');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Widget _app(
  _Api api,
  Widget home, {
  double textScale = 1,
  bool dark = false,
  bool reduceMotion = false,
}) => ProviderScope(
  key: UniqueKey(),
  retry: (_, _) => null,
  overrides: <Override>[hmApiProvider.overrideWithValue(api)],
  child: MaterialApp(
    theme: dark ? HmTheme.dark() : HmTheme.light(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
      ),
      child: child!,
    ),
    home: home,
  ),
);

Future<void> _open(
  WidgetTester tester,
  _Api api, {
  String? focus,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(
      api,
      PostScreen(postId: 'p1', focusCommentId: focus),
      textScale: textScale,
    ),
  );
  await tester.pumpAndSettle();
}

final _list = find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

void main() {
  testWidgets('top-level comments show "View N replies" and the Author badge', (
    tester,
  ) async {
    await _open(tester, _Api());
    expect(find.text('Nice summary'), findsOneWidget);
    expect(find.byKey(const Key('replies-view-c1')), findsOneWidget);
    expect(find.text('View 2 replies'), findsOneWidget);
    expect(find.byKey(const Key('author-badge-c2')), findsOneWidget);
    expect(find.byKey(const Key('author-badge-c1')), findsNothing);
    // replies are not loaded until asked for
    expect(find.text('@Asha agree'), findsNothing);
  });

  testWidgets('expanding loads the replies inline; Hide replies folds them', (
    tester,
  ) async {
    final api = _Api();
    await _open(tester, api);
    await tester.tap(find.byKey(const Key('replies-view-c1')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('replies:c1:'));
    expect(find.textContaining('agree'), findsOneWidget);
    expect(find.textContaining('Glad it helps'), findsOneWidget);
    expect(find.byKey(const Key('author-badge-r2')), findsOneWidget);
    // the reply to Bala names him although the words do not start with @
    expect(find.textContaining('@Bala'), findsOneWidget);
    await tester.tap(find.byKey(const Key('replies-hide-c1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Glad it helps'), findsNothing);
    expect(find.text('View 2 replies'), findsOneWidget);
  });

  testWidgets(
    'Reply fills @name, shows the Replying-to bar, sends to that comment, and Cancel clears it',
    (tester) async {
      final api = _Api();
      await _open(tester, api);
      await tester.tap(find.byKey(const Key('reply-c1')));
      await tester.pump();
      final field = tester.widget<TextField>(
        find.byKey(const Key('comment-input')),
      );
      expect(field.controller!.text, '@Asha ');
      expect(find.text('Replying to Asha'), findsOneWidget);

      await tester.tap(find.byKey(const Key('replying-cancel')));
      await tester.pump();
      expect(find.byKey(const Key('replying-bar')), findsNothing);
      expect(field.controller!.text, isEmpty);

      await tester.tap(find.byKey(const Key('reply-c1')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('comment-input')),
        '@Asha thanks a lot',
      );
      await tester.tap(find.byKey(const Key('comment-send')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('reply:c1:@Asha thanks a lot'));
      expect(find.byKey(const Key('replying-bar')), findsNothing);
      expect(field.controller!.text, isEmpty);
      // the thread opened with the new reply in it
      expect(
        find.text('@Asha thanks a lot', findRichText: true),
        findsOneWidget,
      );
    },
  );

  testWidgets('a reply to a reply names that person and stays in the thread', (
    tester,
  ) async {
    final api = _Api();
    await _open(tester, api);
    await tester.tap(find.byKey(const Key('replies-view-c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reply-r1')));
    await tester.pump();
    final field = tester.widget<TextField>(
      find.byKey(const Key('comment-input')),
    );
    expect(field.controller!.text, '@Bala ');
    expect(find.text('Replying to Bala'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('comment-input')),
      '@Bala same',
    );
    await tester.tap(find.byKey(const Key('comment-send')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('reply:r1:@Bala same'));
    expect(find.text('View 3 replies'), findsNothing);
    expect(find.text('Hide replies'), findsOneWidget);
  });

  testWidgets('sending only the @name is refused with a plain message', (
    tester,
  ) async {
    final api = _Api();
    await _open(tester, api);
    await tester.tap(find.byKey(const Key('reply-c1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('comment-send')));
    await tester.pump();
    expect(find.text('Write your reply first.'), findsOneWidget);
    expect(api.calls.where((c) => c.startsWith('reply')), isEmpty);
  });

  testWidgets('a refused send keeps the typed words and tells the reason', (
    tester,
  ) async {
    final api = _Api()..failSend = true;
    await _open(tester, api);
    await tester.tap(find.byKey(const Key('reply-c1')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('comment-input')),
      '@Asha hello',
    );
    await tester.tap(find.byKey(const Key('comment-send')));
    await tester.pumpAndSettle();
    expect(find.text('You are muted for now.'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('comment-input')))
          .controller!
          .text,
      '@Asha hello',
    );
    expect(find.byKey(const Key('replying-bar')), findsOneWidget);
  });

  testWidgets(
    'like is optimistic, settles on the server count and rolls back on failure',
    (tester) async {
      final api = _Api();
      await _open(tester, api);
      await tester.tap(find.byKey(const Key('like-c1')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('like:c1:true'));
      expect(find.text('1'), findsOneWidget);

      api.failLike = true;
      await tester.tap(find.byKey(const Key('like-c2')));
      await tester.pumpAndSettle();
      expect(find.text('Offline. Check your connection.'), findsOneWidget);
      expect(find.text('1'), findsOneWidget); // c2 went back to no count
    },
  );

  testWidgets('a failed replies load shows Try again and keeps the rest', (
    tester,
  ) async {
    final api = _Api()..failReplies = true;
    await _open(tester, api);
    await tester.tap(find.byKey(const Key('replies-view-c1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('replies-retry-c1')), findsOneWidget);
    expect(find.text('Nice summary'), findsOneWidget);
    await tester.tap(find.byKey(const Key('replies-retry-c1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Glad it helps'), findsOneWidget);
  });

  testWidgets('first-page failure shows the reason with a retry; retry works', (
    tester,
  ) async {
    final api = _Api()..failComments = true;
    await _open(tester, api);
    expect(find.byKey(const Key('comments-error')), findsOneWidget);
    expect(find.text('Offline. Check your connection.'), findsOneWidget);
    api.failComments = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Nice summary'), findsOneWidget);
  });

  testWidgets(
    'no comments shows the empty state; more comments load on request',
    (tester) async {
      final api = _Api()..top = [];
      await _open(tester, api);
      expect(find.byKey(const Key('comments-empty')), findsOneWidget);

      final paged = _Api()..topCursor = 'next';
      await _open(tester, paged);
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('comments-more')));
      await tester.pumpAndSettle();
      expect(find.text('Second page'), findsOneWidget);
    },
  );

  testWidgets(
    'opening from an activity row expands the thread and finds the reply',
    (tester) async {
      final api = _Api();
      await _open(tester, api, focus: 'r2');
      expect(find.textContaining('Glad it helps'), findsOneWidget);
      expect(find.byKey(const Key('replies-hide-c1')), findsOneWidget);
    },
  );

  testWidgets(
    'the menu offers Delete on a comment I may delete and Report on others',
    (tester) async {
      final api = _Api()
        ..top = [
          _comment('c1', 'Asha', 'Not mine', canDelete: true),
          _comment('c9', 'Me', 'Mine', mine: true),
        ];
      await _open(tester, api);
      await tester.tap(find.byKey(const Key('more-c1')));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Report'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(api.calls, contains('delete:c1'));
      expect(find.text('Not mine'), findsNothing);
      await tester.tap(find.byKey(const Key('more-c9')));
      await tester.pumpAndSettle();
      expect(find.text('Report'), findsNothing);
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'thread, replies and the replying bar fit at ${scale * 100}% text without overflow',
      (tester) async {
        final api = _Api();
        await _open(tester, api, textScale: scale);
        await tester.scrollUntilVisible(
          find.byKey(const Key('replies-view-c1')),
          200,
          scrollable: _list,
        );
        await tester.ensureVisible(find.byKey(const Key('replies-view-c1')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('replies-view-c1')));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const Key('reply-r1')),
          200,
          scrollable: _list,
        );
        await tester.ensureVisible(find.byKey(const Key('reply-r1')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('reply-r1')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('replying-bar')), findsOneWidget);
      },
    );
  }

  testWidgets('reduce motion: no animated highlight duration crash', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        _Api(),
        const PostScreen(postId: 'p1', focusCommentId: 'r1'),
        reduceMotion: true,
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.textContaining('agree'), findsOneWidget);
  });

  group('goldens', () {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        final name =
            'comment_thread_${dark ? 'dark' : 'light'}${scale == 2.0 ? '_200' : ''}';
        testWidgets('thread $name', (tester) async {
          tester.view.physicalSize = const Size(360, 780);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _app(
              _Api(),
              const PostScreen(postId: 'p1', focusCommentId: 'r1'),
              textScale: scale,
              dark: dark,
              reduceMotion: true,
            ),
          );
          await tester.pumpAndSettle(const Duration(seconds: 4));
          await expectLater(
            find.byType(PostScreen),
            matchesGoldenFile('goldens/$name.png'),
          );
        });
      }
    }
  });
}
