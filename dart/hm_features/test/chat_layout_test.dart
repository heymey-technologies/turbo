// r32: the shared chat widgets. Own messages on the right, other people's on the left, never full width, grouped
// into runs, with date lines, at 200% text and in dark mode. Then the one-to-one thread built from them.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:hm_features/src/squad/presentation/chat/chat_timeline.dart';
import 'package:hm_features/src/squad/presentation/chat/chat_widgets.dart';
import 'package:material_ui/material_ui.dart';

const _chat = '00000000-0000-7000-8000-0000000000c1';
const _peer = '00000000-0000-7000-8000-0000000000b1';

ChatMsg _m(
  String id, {
  bool mine = false,
  String body = 'hello',
  String user = 'peer',
  String name = 'Bala',
  String kind = 'text',
  String? tick,
  DateTime? at,
  bool system = false,
}) => ChatMsg(
  id: id,
  userId: mine ? 'me' : user,
  displayName: mine ? '' : name,
  kind: system ? 'system' : kind,
  body: body,
  hidden: false,
  deleted: false,
  mine: mine,
  createdAt: at ?? DateTime(2026, 12, 5, 10),
  tick: tick == null ? null : ChatTick.values.byName(tick),
  replyTo: null,
  forwarded: false,
  reactions: const [],
  starred: false,
  imageUrl: null,
  share: null,
);

Widget _timeline(
  List<ChatMsg> msgs, {
  bool squad = false,
  double width = 400,
  double textScale = 1,
  bool dark = false,
  DateTime? now,
}) {
  final keys = <String, GlobalKey>{};
  return MaterialApp(
    theme: dark ? HmTheme.dark() : HmTheme.light(),
    home: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: ListView(
              children: chatTimelineItems(
                messages: msgs,
                now: now ?? DateTime(2026, 12, 5, 12),
                keyOf: (id) => keys.putIfAbsent(id, GlobalKey.new),
                bubble: (m, first) => ChatBubble(
                  message: m,
                  firstInRun: first,
                  showSender: squad,
                  avatar: squad
                      ? (x) =>
                            HmAvatar(name: x.displayName, size: 28, ring: false)
                      : null,
                  selected: false,
                  selecting: false,
                  onLongPress: () {},
                  onTap: () {},
                  onOpenImage: (_) {},
                  onJumpTo: (_) {},
                  onReactionTap: (_) {},
                  onSwipeReply: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Finder _tickIcon(String label) =>
    find.byWidgetPredicate((w) => w is Icon && w.semanticLabel == label);

Rect _box(WidgetTester t, String id) => t.getRect(find.byKey(Key('msg-$id')));

void main() {
  group('bubble alignment and width', () {
    testWidgets('own on the right, others on the left, both under 78%', (
      t,
    ) async {
      await t.pumpWidget(
        _timeline([
          _m('a', body: 'Hi there'),
          _m('b', mine: true, body: 'Hey'),
        ]),
      );
      final other = _box(t, 'a');
      final mine = _box(t, 'b');
      expect(other.left, lessThan(24));
      expect(mine.right, greaterThan(400 - 24));
      expect(mine.left, greaterThan(other.left));
      expect(other.width, lessThanOrEqualTo(400 * 0.78));
    });

    testWidgets('a long message wraps and never passes 78% of the width', (
      t,
    ) async {
      final long = 'word ' * 80;
      await t.pumpWidget(
        _timeline([_m('a', body: long), _m('b', mine: true, body: long)]),
      );
      for (final id in ['a', 'b']) {
        expect(_box(t, id).width, lessThanOrEqualTo(400 * 0.78 + 0.5));
      }
      expect(t.takeException(), isNull);
    });

    testWidgets('one very long word wraps instead of overflowing', (t) async {
      await t.pumpWidget(
        _timeline([
          _m('a', mine: true, body: 'x' * 200 + 'https://example.org/a/b/c'),
        ]),
      );
      expect(_box(t, 'a').width, lessThanOrEqualTo(400 * 0.78 + 0.5));
      expect(t.takeException(), isNull);
    });

    testWidgets('holds at 200% text and in dark mode', (t) async {
      await t.pumpWidget(
        _timeline(
          [
            _m('a', body: 'Can you share the polity notes for tomorrow?'),
            _m('b', mine: true, body: 'Yes, sending them now', tick: 'seen'),
          ],
          textScale: 2,
          dark: true,
          width: 360,
        ),
      );
      expect(_box(t, 'a').width, lessThanOrEqualTo(360 * 0.78 + 0.5));
      expect(_box(t, 'b').width, lessThanOrEqualTo(360 * 0.78 + 0.5));
      expect(_box(t, 'b').right, greaterThan(360 - 24));
      expect(t.takeException(), isNull);
    });

    testWidgets('own bubbles use the brand colour, others a neutral one', (
      t,
    ) async {
      await t.pumpWidget(_timeline([_m('a'), _m('b', mine: true)]));
      Color colorOf(String id) {
        final c = t.widget<Container>(find.byKey(Key('msg-$id')));
        return (c.decoration! as BoxDecoration).color!;
      }

      expect(colorOf('b'), HmPalette.light.primary);
      expect(colorOf('a'), isNot(HmPalette.light.primary));
    });
  });

  group('runs, names, avatars and dates', () {
    testWidgets('tight inside a run, wider between runs', (t) async {
      await t.pumpWidget(
        _timeline([
          _m('a1'),
          _m('a2'),
          _m('a3'),
          _m('b1', mine: true),
          _m('b2', mine: true),
        ]),
      );
      final inRun = _box(t, 'a2').top - _box(t, 'a1').bottom;
      final between = _box(t, 'b1').top - _box(t, 'a3').bottom;
      expect(inRun, lessThanOrEqualTo(4));
      expect(between, greaterThanOrEqualTo(10));
      expect(_box(t, 'b2').top - _box(t, 'b1').bottom, lessThanOrEqualTo(4));
    });

    testWidgets(
      'a squad run shows the sender name and avatar once, on the first bubble',
      (t) async {
        await t.pumpWidget(
          _timeline([
            _m('a1', name: 'Bala', user: 'u1'),
            _m('a2', name: 'Bala', user: 'u1'),
            _m('c1', name: 'Charu', user: 'u2'),
            _m('m1', mine: true),
          ], squad: true),
        );
        expect(find.byKey(const Key('sender-a1')), findsOneWidget);
        expect(find.byKey(const Key('sender-a2')), findsNothing);
        expect(find.byKey(const Key('sender-c1')), findsOneWidget);
        expect(find.byKey(const Key('sender-m1')), findsNothing);
        expect(find.byType(HmAvatar), findsNWidgets(2));
        // The later bubble of a run lines up with the first one.
        expect(_box(t, 'a2').left, _box(t, 'a1').left);
      },
    );

    testWidgets('a one-to-one chat shows no sender names or avatars', (
      t,
    ) async {
      await t.pumpWidget(_timeline([_m('a1'), _m('a2')]));
      expect(find.byKey(const Key('sender-a1')), findsNothing);
      expect(find.byType(HmAvatar), findsNothing);
    });

    testWidgets('date lines say Today, Yesterday, then the date', (t) async {
      await t.pumpWidget(
        _timeline([
          _m('a', at: DateTime(2026, 12, 1, 9)),
          _m('b', at: DateTime(2026, 12, 4, 9)),
          _m('c', mine: true, at: DateTime(2026, 12, 5, 9)),
        ]),
      );
      expect(find.text('1 Dec 2026'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('system lines sit in the middle and break a run', (t) async {
      await t.pumpWidget(
        _timeline([
          _m('a1'),
          _m('s', system: true, body: 'Asha added Ravi'),
          _m('a2'),
        ]),
      );
      final line = t.getRect(find.text('Asha added Ravi'));
      expect(line.center.dx, closeTo(200, 2));
      expect(_box(t, 'a2').top - _box(t, 'a1').bottom, greaterThan(10));
    });

    testWidgets('time and ticks sit inside the bubble, bottom right', (
      t,
    ) async {
      await t.pumpWidget(_timeline([_m('b', mine: true, tick: 'delivered')]));
      final bubble = _box(t, 'b');
      final meta = t.getRect(find.byKey(const Key('meta-b')));
      expect(bubble.contains(meta.bottomRight - const Offset(1, 1)), isTrue);
      expect(meta.right, greaterThan(bubble.center.dx));
      expect(_tickIcon('Delivered'), findsOneWidget);
    });
  });

  group('ChatInputBar', () {
    Widget bar(TextEditingController c, {List<String>? log}) => MaterialApp(
      theme: HmTheme.light(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: ChatInputBar(
            controller: c,
            focusNode: FocusNode(),
            emojiOpen: false,
            onToggleEmoji: () => log?.add('emoji'),
            onSend: () => log?.add('send'),
            onAttach: () => log?.add('attach'),
            onCamera: () => log?.add('camera'),
            busy: false,
            canUseCamera: true,
          ),
        ),
      ),
    );

    testWidgets('has emoji, text, clip and a camera that becomes send', (
      t,
    ) async {
      final log = <String>[];
      final c = TextEditingController();
      await t.pumpWidget(bar(c, log: log));
      expect(find.byKey(const Key('chat-emoji')), findsOneWidget);
      expect(find.byKey(const Key('chat-attach')), findsOneWidget);
      expect(find.byKey(const Key('chat-camera')), findsOneWidget);
      await t.tap(find.byKey(const Key('chat-camera')));
      await t.tap(find.byKey(const Key('chat-attach')));
      await t.tap(find.byKey(const Key('chat-emoji')));
      expect(log, ['camera', 'attach', 'emoji']);
      await t.enterText(find.byKey(const Key('chat-input')), 'See you at 5');
      await t.pump();
      expect(find.byKey(const Key('chat-send')), findsOneWidget);
      expect(find.byKey(const Key('chat-camera')), findsNothing);
      await t.tap(find.byKey(const Key('chat-send')));
      expect(log.last, 'send');
    });

    testWidgets('fits at 200% text', (t) async {
      final c = TextEditingController(text: 'A long message to check the bar');
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(2),
          ),
          child: bar(c),
        ),
      );
      expect(t.takeException(), isNull);
    });
  });

  group('presenceLine', () {
    final now = DateTime(2026, 12, 5, 12);
    test('active, last seen today, yesterday, an older date, or nothing', () {
      expect(presenceLine(true, null, now), 'Active now');
      expect(
        presenceLine(false, DateTime(2026, 12, 5, 10, 4), now),
        'Last seen today at 10:04 am',
      );
      expect(
        presenceLine(false, DateTime(2026, 12, 4, 22, 30), now),
        'Last seen yesterday at 10:30 pm',
      );
      expect(
        presenceLine(null, DateTime(2026, 11, 20, 8), now),
        'Last seen 20 Nov 2026 at 8:00 am',
      );
      expect(presenceLine(false, null, now), isNull);
      expect(presenceLine(null, null, now), isNull);
    });
  });

  group('DirectThreadScreen', () {
    testWidgets('shows right and left bubbles, ticks, presence and the pin', (
      t,
    ) async {
      final api = _FakeApi()
        ..items = [
          _dm('1', body: 'Did you finish the mock?'),
          _dm('2', mine: true, body: 'Yes, 72 out of 100', tick: 'seen'),
          _dm('3', mine: true, body: 'You?', tick: 'sent'),
        ]
        ..pinned = _dm('1', body: 'Did you finish the mock?')
        ..online = true;
      await t.pumpWidget(_app(api));
      await t.pumpAndSettle();
      expect(find.text('Did you finish the mock?'), findsWidgets);
      expect(find.byKey(const Key('presence-line')), findsOneWidget);
      expect(find.text('Active now'), findsOneWidget);
      expect(find.byKey(const Key('pinned-banner')), findsOneWidget);
      final left = t.getRect(find.byKey(const Key('msg-1')));
      final right = t.getRect(find.byKey(const Key('msg-2')));
      expect(left.left, lessThan(right.left));
      expect(_tickIcon('Seen'), findsOneWidget);
      expect(_tickIcon('Sent'), findsOneWidget);
      // Same input bar as the squad chat: emoji, clip, camera.
      expect(find.byKey(const Key('chat-attach')), findsOneWidget);
      expect(find.byKey(const Key('chat-emoji')), findsOneWidget);
    });

    testWidgets('hides last seen when the server sends none', (t) async {
      final api = _FakeApi()..items = [_dm('1')];
      await t.pumpWidget(_app(api));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('presence-line')), findsNothing);
    });

    testWidgets('sends text through the direct endpoint', (t) async {
      final api = _FakeApi()..items = [_dm('1')];
      await t.pumpWidget(_app(api));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('chat-input')), 'On my way');
      await t.pump();
      await t.tap(find.byKey(const Key('chat-send')));
      await t.pumpAndSettle();
      expect(api.calls, contains('send:On my way'));
      expect(find.text('On my way'), findsOneWidget);
    });

    testWidgets('keeps the typed text and says why when a send is blocked', (
      t,
    ) async {
      final api = _FakeApi()
        ..items = [_dm('1')]
        ..sendError = const HmApiException(
          'SQUAD_MESSAGE_BLOCKED',
          'blocked',
          statusCode: 422,
          details: {'reason': 'Phone numbers are not allowed in chats.'},
        );
      await t.pumpWidget(_app(api));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('chat-input')), 'call 98765');
      await t.pump();
      await t.tap(find.byKey(const Key('chat-send')));
      await t.pumpAndSettle();
      expect(
        find.text('Phone numbers are not allowed in chats.'),
        findsOneWidget,
      );
      expect(
        t
            .widget<TextField>(find.byKey(const Key('chat-input')))
            .controller!
            .text,
        'call 98765',
      );
    });

    testWidgets('long-press selects, shows reactions and the action bar', (
      t,
    ) async {
      final api = _FakeApi()..items = [_dm('1', body: 'Notes?')];
      await t.pumpWidget(_app(api));
      await t.pumpAndSettle();
      await t.longPress(find.byKey(const Key('msg-1')));
      await t.pumpAndSettle();
      for (final k in [
        'sel-reply',
        'sel-forward',
        'sel-star',
        'sel-delete',
        'sel-copy',
        'sel-more',
      ]) {
        expect(find.byKey(Key(k)), findsOneWidget, reason: k);
      }
      expect(find.byKey(const Key('react-👍')), findsOneWidget);
      await t.tap(find.byKey(const Key('react-❤️')));
      await t.pumpAndSettle();
      expect(api.calls, contains('react:1:❤️'));
      // The 3-dot menu offers pin and report on the other person's message.
      await t.longPress(find.byKey(const Key('msg-1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('sel-more')));
      await t.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);
      expect(find.text('Report'), findsOneWidget);
      await t.tap(find.text('Pin'));
      await t.pumpAndSettle();
      expect(api.calls, contains('pin:1'));
    });

    testWidgets('star, copy and delete for me and for everyone', (t) async {
      final api = _FakeApi()
        ..items = [
          _dm('1', body: 'Theirs'),
          _dm('2', mine: true, body: 'Mine'),
        ];
      await t.pumpWidget(_app(api));
      await t.pumpAndSettle();
      await t.longPress(find.byKey(const Key('msg-1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('sel-star')));
      await t.pumpAndSettle();
      expect(api.calls, contains('star:1:true'));

      await t.longPress(find.byKey(const Key('msg-1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('sel-delete')));
      await t.pumpAndSettle();
      // Someone else's message can only be deleted for me.
      expect(find.byKey(const Key('delete-everyone')), findsNothing);
      await t.tap(find.byKey(const Key('delete-me')));
      await t.pumpAndSettle();
      expect(api.calls, contains('delete:1:me'));

      await t.longPress(find.byKey(const Key('msg-2')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('sel-delete')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('delete-everyone')), findsOneWidget);
      await t.tap(find.byKey(const Key('delete-everyone')));
      await t.pumpAndSettle();
      expect(api.calls, contains('delete:2:everyone'));
    });

    testWidgets('reply sends the replied message id', (t) async {
      final api = _FakeApi()..items = [_dm('1', body: 'Which chapter?')];
      await t.pumpWidget(_app(api));
      await t.pumpAndSettle();
      await t.longPress(find.byKey(const Key('msg-1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('sel-reply')));
      await t.pumpAndSettle();
      expect(find.text('Which chapter?'), findsWidgets);
      await t.enterText(find.byKey(const Key('chat-input')), 'Chapter 4');
      await t.pump();
      await t.tap(find.byKey(const Key('chat-send')));
      await t.pumpAndSettle();
      expect(api.calls, contains('send:Chapter 4:1'));
    });

    testWidgets('shows an error with retry, and an empty state', (t) async {
      final api = _FakeApi()..loadError = Exception('boom');
      await t.pumpWidget(_app(api));
      await t.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      api.loadError = null;
      await t.tap(find.text('Try again'));
      await t.pumpAndSettle();
      expect(find.text('Say hello'), findsOneWidget);
    });

    testWidgets('works at 200% text in dark mode without overflow', (t) async {
      final api = _FakeApi()
        ..items = [
          _dm('1', body: 'Long question about the polity syllabus'),
          _dm('2', mine: true, tick: 'delivered'),
        ]
        ..online = true;
      await t.pumpWidget(_app(api, dark: true, scale: 2));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  });
}

Map<String, dynamic> _dm(
  String id, {
  bool mine = false,
  String body = 'hello',
  String? tick,
  String kind = 'text',
  bool deleted = false,
}) => {
  'id': id,
  'mine': mine,
  'body': deleted ? null : body,
  'hidden': false,
  'deleted': deleted,
  'kind': kind,
  'createdAt': '2026-12-05T10:00:00.000Z',
  'expiresAt': null,
  'tick': mine ? (tick ?? 'sent') : null,
  'replyTo': null,
  'forwarded': false,
  'reactions': <Map<String, dynamic>>[],
  'starred': false,
  'imageUrl': null,
};

class _FakeApi implements HmApi {
  final calls = <String>[];
  List<Map<String, dynamic>> items = [];
  Map<String, dynamic>? pinned;
  bool? online;
  Object? sendError;
  Object? loadError;

  @override
  Future<Map<String, dynamic>> directMessages(
    String chatId, {
    String? after,
  }) async {
    if (loadError != null) throw loadError!;
    return {
      'items': items,
      'pinned': pinned,
      'muted': false,
      'disappearSeconds': 604800,
      'person': null,
      'presence': {'online': online ?? false, 'lastSeenAt': null},
    };
  }

  @override
  Future<void> markDirectChatRead(String chatId) async {}

  @override
  Future<Map<String, dynamic>> directChats() async => {
    'items': <Map<String, dynamic>>[],
    'totalUnread': 0,
  };

  @override
  Future<Map<String, dynamic>> sendDirectMessage(
    String chatId,
    String body, {
    String? replyToId,
    String? imageId,
    bool forwarded = false,
  }) async {
    calls.add('send:$body${replyToId == null ? '' : ':$replyToId'}');
    if (sendError != null) throw sendError!;
    final m = _dm('sent-${calls.length}', mine: true, body: body);
    items = [...items, m];
    return m;
  }

  @override
  Future<void> reactToDirectMessage(String messageId, String? emoji) async =>
      calls.add('react:$messageId:$emoji');

  @override
  Future<void> starDirectMessage(String messageId, bool starred) async =>
      calls.add('star:$messageId:$starred');

  @override
  Future<void> deleteDirectMessage(String messageId, String scope) async =>
      calls.add('delete:$messageId:$scope');

  @override
  Future<void> pinDirectMessage(String chatId, String? messageId) async =>
      calls.add('pin:${messageId ?? ''}');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

Widget _app(
  _FakeApi api, {
  bool dark = false,
  double scale = 1,
  List<Override> more = const [],
}) => ProviderScope(
  key: UniqueKey(),
  retry: (_, _) => null,
  overrides: [hmApiProvider.overrideWithValue(api), ...more],
  child: MaterialApp(
    theme: dark ? HmTheme.dark() : HmTheme.light(),
    builder: (c, child) => MediaQuery(
      data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: const DirectThreadScreen(
      chatId: _chat,
      person: PersonView(id: _peer, name: 'Bala'),
      pollEvery: Duration(hours: 1),
    ),
  ),
);
