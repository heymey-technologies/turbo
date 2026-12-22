// Cam study rooms list (ADR 0016): honest counts, squad filter, start and join-by-code paths.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

Map<String, dynamic> _room(
  String id, {
  String? squadId,
  int here = 1,
  bool joined = false,
}) => {
  'id': id,
  'title': 'Room $id',
  'squadId': squadId,
  'maxPeople': 6,
  'inviteCode': squadId == null ? 'ABCD2345' : null,
  'status': 'open',
  'isOwner': false,
  'createdAt': '2026-11-30T10:00:00.000Z',
  'endsAt': '2026-11-30T11:00:00.000Z',
  'peopleNow': here,
  'joined': joined,
};

/// Only the room calls are real; anything else a screen might call fails the test loudly.
class _FakeApi implements HmApi {
  _FakeApi(this.rooms);
  final List<Map<String, dynamic>> rooms;
  final calls = <String>[];
  Object? joinError;

  @override
  Future<List<Map<String, dynamic>>> listRooms() async => rooms;

  @override
  Future<Map<String, dynamic>> joinRoom({
    String? roomId,
    String? inviteCode,
  }) async {
    calls.add('join:${roomId ?? ''}:${inviteCode ?? ''}');
    if (joinError != null) throw joinError!;
    throw const HmApiException(
      'ROOM_FULL',
      'This study room is full. Rooms have up to 6 people.',
      statusCode: 409,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(WidgetTester tester, _FakeApi api, {String? squadId}) async {
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: MaterialApp(
        theme: HmTheme.light(),
        home: RoomsScreen(
          squadId: squadId,
          squadName: squadId == null ? null : 'Group 4 Madurai',
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows each room with the real number of people here, out of 6', (
    tester,
  ) async {
    await _pump(
      tester,
      _FakeApi([_room('a', here: 3), _room('b', squadId: 's1')]),
    );
    expect(find.text('Room a'), findsOneWidget);
    expect(find.textContaining('3 of 6 here'), findsOneWidget);
    expect(find.textContaining('1 of 6 here'), findsOneWidget);
    expect(find.text('Start a study room'), findsOneWidget);
    expect(find.textContaining('Nothing is recorded'), findsOneWidget);
  });

  testWidgets('from a squad, only that squad\'s rooms are listed', (
    tester,
  ) async {
    await _pump(
      tester,
      _FakeApi([
        _room('a'),
        _room('b', squadId: 's1'),
        _room('c', squadId: 's2'),
      ]),
      squadId: 's1',
    );
    expect(find.text('Room b'), findsOneWidget);
    expect(find.text('Room a'), findsNothing);
    expect(find.text('Room c'), findsNothing);
    expect(find.text('Group 4 Madurai rooms'), findsOneWidget);
  });

  testWidgets('no rooms: an empty state, never made-up activity', (
    tester,
  ) async {
    await _pump(tester, _FakeApi([]));
    expect(find.byKey(const Key('rooms-empty')), findsOneWidget);
  });

  testWidgets(
    'joining a squad room uses its id; a refusal shows the server message',
    (tester) async {
      final api = _FakeApi([_room('b', squadId: 's1')]);
      await _pump(tester, api);
      await tester.tap(find.byKey(const Key('room-join-b')));
      await tester.pumpAndSettle();
      expect(api.calls, ['join:b:']);
      expect(
        find.text('This study room is full. Rooms have up to 6 people.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('join with a code sends the code in capitals', (tester) async {
    final api = _FakeApi([]);
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('rooms-join-code')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('room-code-field')),
      'abcd2345',
    );
    await tester.tap(find.byKey(const Key('room-code-join')));
    await tester.pumpAndSettle();
    expect(api.calls, ['join::ABCD2345']);
  });
}
