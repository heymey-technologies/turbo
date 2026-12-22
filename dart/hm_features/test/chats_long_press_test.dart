// Long-pressing any chat row (a person or a group) opens the same action sheet. There is no three-dot button.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

const _squad = ChatPreview(
  squadId: 'sq1',
  name: 'Group 4 early birds',
  examCode: 'TNPSC_G4',
  unread: 0,
);

final _person = DirectChatView.fromJson({
  'chatId': 'c1',
  'person': {
    'id': 'u1',
    'displayName': 'Asha',
    'avatarKey': null,
    'followedByMe': true,
    'isMe': false,
  },
  'muted': false,
  'disappearSeconds': 604800,
  'unread': 0,
  'last': null,
});

class _Api implements HmApi {
  final calls = <String>[];

  @override
  Future<void> muteSquad(String squadId, bool muted) async =>
      calls.add('mute-squad:$squadId:$muted');

  @override
  Future<void> leaveSquad(String id) async => calls.add('leave:$id');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

Widget _screen(_Api api) => ProviderScope(
  retry: (_, _) => null,
  overrides: <Override>[
    hmApiProvider.overrideWithValue(api),
    chatInboxProvider.overrideWith(
      (ref) =>
          Stream.value(const ChatInboxView(items: [_squad], totalUnread: 0)),
    ),
    directInboxProvider.overrideWith(
      (ref) => Stream.value(DirectInboxView(items: [_person], totalUnread: 0)),
    ),
    followRequestCountProvider.overrideWith((ref) async => 0),
  ],
  child: MaterialApp(
    theme: HmTheme.light(),
    builder: (c, child) => HmToaster(child: child!),
    home: ChatsScreen(onOpenSquad: (_) {}, onFindSquads: () {}),
  ),
);

void main() {
  testWidgets('no row has a three-dot button', (t) async {
    await t.pumpWidget(_screen(_Api()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('chat-menu-c1')), findsNothing);
    expect(find.byKey(const Key('chat-menu-sq1')), findsNothing);
  });

  testWidgets('long-press on a person opens Mute, Delete chat and Report', (
    t,
  ) async {
    await t.pumpWidget(_screen(_Api()));
    await t.pumpAndSettle();
    await t.longPress(find.byKey(const Key('chat-c1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('chat-action-mute')), findsOneWidget);
    expect(find.text('Delete chat'), findsOneWidget);
    expect(find.byKey(const Key('chat-action-report')), findsOneWidget);
  });

  testWidgets('long-press on a group shows the same sheet with Exit group', (
    t,
  ) async {
    await t.pumpWidget(_screen(_Api()));
    await t.pumpAndSettle();
    await t.longPress(find.byKey(const Key('chat-sq1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('chat-action-mute')), findsOneWidget);
    expect(find.text('Exit group'), findsOneWidget);
    expect(find.byKey(const Key('chat-action-report')), findsOneWidget);
  });

  testWidgets('muting a group calls the API', (t) async {
    final api = _Api();
    await t.pumpWidget(_screen(api));
    await t.pumpAndSettle();
    await t.longPress(find.byKey(const Key('chat-sq1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('chat-action-mute')));
    await t.pumpAndSettle();
    expect(api.calls, ['mute-squad:sq1:true']);
  });

  testWidgets('exiting a group asks first and leaves only on confirm', (
    t,
  ) async {
    final api = _Api();
    await t.pumpWidget(_screen(api));
    await t.pumpAndSettle();
    await t.longPress(find.byKey(const Key('chat-sq1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('chat-action-delete')));
    await t.pumpAndSettle();
    expect(api.calls, isEmpty);
    await t.tap(find.byKey(const Key('exit-group-confirm')));
    await t.pumpAndSettle();
    expect(api.calls, ['leave:sq1']);
  });
}
