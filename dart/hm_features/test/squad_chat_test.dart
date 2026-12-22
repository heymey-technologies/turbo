// Squad chat, WhatsApp style (r30): ticks, long-press reactions and selection bar, replies, pins, starred,
// deleted and share cards, privacy, and the controller's optimistic send.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

const _me = '00000000-0000-7000-8000-00000000000a';
const _other = '00000000-0000-7000-8000-00000000000b';
const _squad = '00000000-0000-7000-8000-0000000000f1';

Map<String, dynamic> _msg(
  String id, {
  bool mine = false,
  String body = 'hello team',
  String kind = 'text',
  String? tick,
  bool deleted = false,
  bool starred = false,
  Map<String, dynamic>? replyTo,
  Map<String, dynamic>? share,
  List<Map<String, dynamic>> reactions = const [],
  String at = '2026-12-04T10:00:00.000Z',
}) => {
  'id': id,
  'userId': mine ? _me : _other,
  'displayName': mine ? 'Asha' : 'Bala',
  'kind': kind,
  'body': deleted ? null : body,
  'hidden': false,
  'deleted': deleted,
  'mine': mine,
  'createdAt': at,
  'tick': mine ? (tick ?? 'sent') : null,
  'replyTo': replyTo,
  'forwarded': false,
  'reactions': reactions,
  'starred': starred,
  'imageUrl': null,
  'share': share,
};

Map<String, dynamic> _detail({bool admin = false}) => {
  'squad': {
    'id': _squad,
    'name': 'Night owls',
    'description': 'Study together',
    'examCode': 'TNPSC',
    'district': null,
    'language': 'en',
    'isOpen': true,
    'memberCount': 2,
    'capacity': 30,
    'iconKey': 'owl',
    'inviteCode': 'ABCDEFGH',
  },
  'myShowStudying': true,
  'muted': false,
  'isAdmin': admin,
  'members': [
    {
      'userId': _me,
      'displayName': 'Asha',
      'role': admin ? 'captain' : 'member',
      'isMe': true,
      'studyingNow': false,
      'studyingSubject': null,
      'weekFocusMinutes': 30,
      'showStudying': true,
      'online': true,
      'lastSeenAt': null,
    },
    {
      'userId': _other,
      'displayName': 'Bala',
      'role': 'member',
      'isMe': false,
      'studyingNow': false,
      'studyingSubject': null,
      'weekFocusMinutes': null,
      'showStudying': false,
      'online': true,
      'lastSeenAt': '2026-12-04T10:00:00.000Z',
    },
  ],
};

class _FakeApi implements HmApi {
  final calls = <String>[];
  List<Map<String, dynamic>> messages = [];
  Map<String, dynamic>? pinned;
  Object? postError;
  Object? chatError;
  bool admin = false;

  @override
  Future<Map<String, dynamic>> squadDetail(String id) async =>
      _detail(admin: admin);

  @override
  Future<Map<String, dynamic>> squadChat(
    String id, {
    String? after,
    String? before,
  }) async {
    if (chatError != null) throw chatError!;
    return {'items': messages, 'pinned': pinned};
  }

  @override
  Future<void> markSquadRead(String squadId) async => calls.add('read');

  @override
  Future<Map<String, dynamic>> postSquadChat(
    String id, {
    String body = '',
    String? replyToId,
    String? imageId,
  }) async {
    calls.add('post:$body:${replyToId ?? ''}');
    if (postError != null) throw postError!;
    final m = _msg('sent-${calls.length}', mine: true, body: body);
    messages = [...messages, m];
    return m;
  }

  @override
  Future<void> reactToSquadMessage(String messageId, String? emoji) async =>
      calls.add('react:$messageId:$emoji');

  @override
  Future<void> starSquadMessage(String messageId, bool starred) async =>
      calls.add('star:$messageId:$starred');

  @override
  Future<void> deleteSquadMessage(String messageId, String scope) async =>
      calls.add('delete:$messageId:$scope');

  @override
  Future<void> pinSquadMessage(String squadId, String? messageId) async =>
      calls.add('pin:${messageId ?? ''}');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

Widget _app(Widget child, _FakeApi api, {List<Override> more = const []}) =>
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [hmApiProvider.overrideWithValue(api), ...more],
      child: MaterialApp(theme: HmTheme.light(), home: child),
    );

Widget _screen() => SquadChatScreen(
  id: _squad,
  onLeft: () {},
  pollEvery: const Duration(hours: 1),
);

void main() {
  group('ChatMsg', () {
    test('reads ticks, reply quote, reactions and share card', () {
      final m = ChatMsg.fromJson(
        _msg(
          'm1',
          mine: true,
          tick: 'seen',
          replyTo: {
            'id': 'q',
            'displayName': 'Bala',
            'snippet': 'Chapter 4',
            'kind': 'text',
          },
          reactions: [
            {'emoji': '👍', 'count': 2, 'mine': true},
          ],
        ),
      );
      expect(m.tick, ChatTick.seen);
      expect(m.replyTo?.snippet, 'Chapter 4');
      expect(m.reactions.single.count, 2);
      final s = ChatMsg.fromJson(
        _msg(
          'm2',
          kind: 'share',
          body: '',
          share: {
            'objectType': 'post',
            'objectId': 'p1',
            'title': 'Polity tips',
            'subtitle': null,
          },
        ),
      );
      expect(s.preview, 'Polity tips');
      expect(s.actionable, isTrue);
    });

    test('a deleted message has no body and cannot be acted on', () {
      final m = ChatMsg.fromJson(_msg('m1', deleted: true));
      expect(m.preview, 'This message was deleted');
      expect(m.actionable, isFalse);
    });

    test('parses a one-to-one share card and leaves plain text alone', () {
      final share = parseDirectShare(
        '$directSharePrefix{"t":"doubt","i":"d1","ti":"Why?","st":null,"n":"see this"}',
      );
      expect(share?.card.objectType, 'doubt');
      expect(share?.note, 'see this');
      expect(parseDirectShare('just text'), isNull);
      expect(parseDirectShare('${directSharePrefix}not json'), isNull);
    });
  });

  group('SquadChatController', () {
    test('shows my message at once, then the server copy', () async {
      final api = _FakeApi();
      final c = SquadChatController(
        api: api,
        squadId: _squad,
        myUserId: _me,
        pollEvery: const Duration(hours: 1),
      );
      await c.load();
      final done = c.sendText('good morning', onFailed: (_, _) {});
      expect(c.messages.last.pending, isTrue);
      await done;
      expect(c.messages.last.pending, isFalse);
      expect(api.calls, contains('post:good morning:'));
      c.dispose();
    });

    test('hands the text back when sending fails', () async {
      final api = _FakeApi()..postError = HmApiException.network();
      final c = SquadChatController(
        api: api,
        squadId: _squad,
        myUserId: _me,
        pollEvery: const Duration(hours: 1),
      );
      await c.load();
      String? returned;
      await c.sendText('hello', onFailed: (_, text) => returned = text);
      expect(returned, 'hello');
      expect(c.messages, isEmpty);
      c.dispose();
    });

    test('poll moves a message from one tick to yellow ticks', () async {
      final api = _FakeApi()..messages = [_msg('m1', mine: true)];
      final c = SquadChatController(
        api: api,
        squadId: _squad,
        myUserId: _me,
        pollEvery: const Duration(hours: 1),
      );
      await c.load();
      expect(c.messages.single.tick, ChatTick.sent);
      api.messages = [_msg('m1', mine: true, tick: 'seen')];
      await c.poll();
      expect(c.messages.single.tick, ChatTick.seen);
      c.dispose();
    });

    test('goes offline quietly on a poll failure and keeps the chat', () async {
      final api = _FakeApi()..messages = [_msg('m1')];
      final c = SquadChatController(
        api: api,
        squadId: _squad,
        myUserId: _me,
        pollEvery: const Duration(hours: 1),
      );
      await c.load();
      api.chatError = HmApiException.network();
      await c.poll();
      expect(c.offline, isTrue);
      expect(c.messages, hasLength(1));
      api.chatError = null;
      await c.poll();
      expect(c.offline, isFalse);
      c.dispose();
    });

    test('choosing the same emoji again removes my reaction', () async {
      final api = _FakeApi()..messages = [_msg('m1')];
      final c = SquadChatController(
        api: api,
        squadId: _squad,
        myUserId: _me,
        pollEvery: const Duration(hours: 1),
      );
      await c.load();
      await c.react('m1', '👍');
      expect(c.messages.single.reactions.single.mine, isTrue);
      await c.react('m1', '👍');
      expect(c.messages.single.reactions, isEmpty);
      c.dispose();
    });

    test('supports multi-select and reply clears the selection', () async {
      final api = _FakeApi()..messages = [_msg('m1'), _msg('m2')];
      final c = SquadChatController(
        api: api,
        squadId: _squad,
        myUserId: _me,
        pollEvery: const Duration(hours: 1),
      );
      await c.load();
      c.toggleSelect('m1');
      c.toggleSelect('m2');
      expect(c.selectedMessages, hasLength(2));
      c.setReply(c.byId('m1'));
      expect(c.selecting, isFalse);
      expect(c.replyTo?.id, 'm1');
      c.dispose();
    });
  });

  group('SquadChatScreen', () {
    testWidgets('draws ticks, replies, a deleted message and a share card', (
      tester,
    ) async {
      final api = _FakeApi()
        ..messages = [
          _msg('m1', mine: true, tick: 'seen'),
          _msg(
            'm2',
            replyTo: {
              'id': 'm1',
              'displayName': 'Asha',
              'snippet': 'hello team',
              'kind': 'text',
            },
            body: 'welcome',
          ),
          _msg('m3', deleted: true),
          _msg(
            'm4',
            kind: 'share',
            body: '',
            share: {
              'objectType': 'post',
              'objectId': 'p1',
              'title': 'Polity tips',
              'subtitle': 'by Kavi',
            },
          ),
          {..._msg('s1', kind: 'system', body: 'Asha added Bala')},
        ];
      await tester.pumpWidget(_app(_screen(), api));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('msg-m1')), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is Icon && w.semanticLabel == 'Seen'),
        findsOneWidget,
      );
      expect(find.text('This message was deleted'), findsOneWidget);
      expect(find.byKey(const Key('share-card-p1')), findsOneWidget);
      expect(find.text('Asha added Bala'), findsOneWidget);
      expect(find.text('Night owls'), findsOneWidget);
      expect(find.textContaining('2 members'), findsOneWidget);
    });

    testWidgets('long-press selects, shows reactions and the selection bar', (
      tester,
    ) async {
      final api = _FakeApi()..messages = [_msg('m1', body: 'revise polity')];
      await tester.pumpWidget(_app(_screen(), api));
      await tester.pumpAndSettle();
      await tester.longPress(find.byKey(const Key('msg-m1')));
      await tester.pumpAndSettle();
      for (final k in const [
        'sel-reply',
        'sel-forward',
        'sel-star',
        'sel-delete',
        'sel-copy',
        'sel-more',
        'react-more',
        'react-👍',
      ]) {
        expect(find.byKey(Key(k)), findsOneWidget, reason: k);
      }
      await tester.tap(find.byKey(const Key('react-👍')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('react:m1:👍'));
      expect(find.byKey(const Key('sel-reply')), findsNothing);
    });

    testWidgets('reply shows the quote above the input', (tester) async {
      final api = _FakeApi()..messages = [_msg('m1', body: 'revise polity')];
      await tester.pumpWidget(_app(_screen(), api));
      await tester.pumpAndSettle();
      await tester.longPress(find.byKey(const Key('msg-m1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sel-reply')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reply-close')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('chat-input')), 'done');
      await tester.pump();
      await tester.tap(find.byKey(const Key('chat-send')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('post:done:m1'));
    });

    testWidgets('star, and delete for everyone for my own message', (
      tester,
    ) async {
      final api = _FakeApi()..messages = [_msg('m1', mine: true)];
      await tester.pumpWidget(_app(_screen(), api));
      await tester.pumpAndSettle();
      await tester.longPress(find.byKey(const Key('msg-m1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sel-star')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('star:m1:true'));
      await tester.longPress(find.byKey(const Key('msg-m1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sel-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-everyone')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('delete:m1:everyone'));
    });

    testWidgets(
      'only admins see Pin, and the banner shows the pinned message',
      (tester) async {
        final api = _FakeApi()
          ..admin = true
          ..messages = [_msg('m1', body: 'exam on Monday')]
          ..pinned = _msg('m1', body: 'exam on Monday');
        await tester.pumpWidget(_app(_screen(), api));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('pinned-banner')), findsOneWidget);
        expect(find.textContaining('Pinned: exam on Monday'), findsOneWidget);
        await tester.longPress(find.byKey(const Key('msg-m1')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('sel-more')));
        await tester.pumpAndSettle();
        expect(find.text('Unpin'), findsOneWidget);
        expect(find.text('Report'), findsOneWidget);
      },
    );

    testWidgets('a member does not get Pin in the menu', (tester) async {
      final api = _FakeApi()..messages = [_msg('m1', body: 'exam on Monday')];
      await tester.pumpWidget(_app(_screen(), api));
      await tester.pumpAndSettle();
      await tester.longPress(find.byKey(const Key('msg-m1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sel-more')));
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsNothing);
      expect(find.text('Report'), findsOneWidget);
    });

    testWidgets('shows a calm retry when the chat cannot load', (tester) async {
      final api = _FakeApi()..chatError = HmApiException.network();
      await tester.pumpWidget(_app(_screen(), api));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('NETWORK_ERROR'), findsNothing);
    });

    testWidgets('the input shows camera while empty and send once typed', (
      tester,
    ) async {
      final api = _FakeApi();
      await tester.pumpWidget(_app(_screen(), api));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('chat-camera')), findsOneWidget);
      expect(find.byKey(const Key('chat-attach')), findsOneWidget);
      expect(find.byKey(const Key('chat-emoji')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('chat-input')), 'hi');
      await tester.pump();
      expect(find.byKey(const Key('chat-send')), findsOneWidget);
      expect(find.byKey(const Key('chat-camera')), findsNothing);
    });

    testWidgets('holds up at 200% text', (tester) async {
      final api = _FakeApi()
        ..messages = [
          _msg('m1', mine: true, body: 'a fairly long message to wrap lines'),
        ];
      await tester.pumpWidget(
        _app(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _screen(),
          ),
          api,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('msg-m1')), findsOneWidget);
    });
  });

  group('Squad icons', () {
    test('the gallery has 16 icons and every key has a label', () {
      expect(squadIconKeys, hasLength(16));
      for (final k in squadIconKeys.keys) {
        expect(squadIconLabels[k], isNotNull, reason: k);
      }
    });

    testWidgets('the gallery returns the icon that was tapped', (tester) async {
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          theme: HmTheme.light(),
          home: Builder(
            builder: (c) => Scaffold(
              body: TextButton(
                key: const Key('open'),
                onPressed: () async =>
                    picked = await pickSquadIcon(c, current: 'lamp'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('icon-rocket')));
      await tester.pumpAndSettle();
      expect(picked, 'rocket');
    });
  });

  group('SquadInfoScreen', () {
    testWidgets('admins can edit, add, remove and delete; members cannot', (
      tester,
    ) async {
      final api = _FakeApi()..admin = true;
      await tester.pumpWidget(
        _app(SquadInfoScreen(id: _squad, onLeft: () {}), api),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('change-icon')), findsOneWidget);
      expect(find.byKey(const Key('edit-description')), findsOneWidget);
      expect(
        find.byKey(const Key('add-members'), skipOffstage: false),
        findsOneWidget,
      );
      // The member list builds lazily, and the Join requests row sits above it: scroll to the admin badge first.
      await tester.scrollUntilVisible(
        find.byKey(const Key('admin-badge-$_me')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('admin-badge-$_me')), findsOneWidget);
      // The member list builds lazily, and the rows above it are taller now: scroll to the other member's menu.
      await tester.scrollUntilVisible(
        find.byKey(const Key('manage-$_other')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('manage-$_other')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('squad-delete')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('squad-delete')), findsOneWidget);
    });

    testWidgets('a member sees no admin tools but can leave', (tester) async {
      final api = _FakeApi();
      await tester.pumpWidget(
        _app(SquadInfoScreen(id: _squad, onLeft: () {}), api),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('change-icon')), findsNothing);
      expect(find.byKey(const Key('edit-description')), findsNothing);
      expect(
        find.byKey(const Key('add-members'), skipOffstage: false),
        findsNothing,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('squad-leave')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('squad-delete')), findsNothing);
    });
  });
}
