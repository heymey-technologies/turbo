// Chats and New message say why something failed and what to do next, instead of one vague line.
import 'dart:async';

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

const _serverFault = HmApiException(
  HmApiException.unknownError,
  HmApiException.unknownMessage,
  statusCode: 500,
);

class _Api implements HmApi {
  _Api({this.openError, this.gate});

  final Object? openError;
  final Completer<void>? gate;
  var opens = 0;

  @override
  Future<Map<String, dynamic>> openDirectChat(String userId) async {
    opens++;
    await gate?.future;
    if (openError != null) throw openError!;
    throw UnimplementedError('opening a thread is not part of this test');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

Widget _chats({
  required Stream<ChatInboxView> Function() squads,
  required Stream<DirectInboxView> Function() people,
  void Function()? onPeopleBuilt,
  double scale = 1,
}) => ProviderScope(
  retry: (_, _) => null,
  overrides: <Override>[
    chatInboxProvider.overrideWith((ref) => squads()),
    directInboxProvider.overrideWith((ref) {
      onPeopleBuilt?.call();
      return people();
    }),
    followRequestCountProvider.overrideWith((ref) async => 0),
  ],
  child: MaterialApp(
    theme: HmTheme.light(),
    builder: (c, child) => MediaQuery(
      data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: ChatsScreen(onOpenSquad: (_) {}, onFindSquads: () {}),
  ),
);

Widget _newMessage(_Api api) => ProviderScope(
  retry: (_, _) => null,
  overrides: <Override>[
    hmApiProvider.overrideWithValue(api),
    recentlyFollowedProvider.overrideWith(
      (ref) async => const [PersonView(id: 'p1', name: 'Sharley')],
    ),
  ],
  child: MaterialApp(
    theme: HmTheme.light(),
    builder: (c, child) => HmToaster(child: child!),
    home: const NewMessageScreen(),
  ),
);

void main() {
  group('failureOf for chat errors', () {
    test('a bare server fault says it is on our side and can be retried', () {
      final f = failureOf(_serverFault);
      expect(f.message, contains('on our side'));
      expect(f.retryable, isTrue);
    });

    test('the server words for a chat rule are kept', () {
      final f = failureOf(
        const HmApiException(
          'DM_NOT_ALLOWED',
          'You both need to follow each other to message.',
          statusCode: 403,
        ),
      );
      expect(f.kind, HmToastKind.warning);
      expect(f.message, 'You both need to follow each other to message.');
      expect(f.retryable, isFalse);
    });

    test('paused chats and a missing person have their own reasons', () {
      final paused = failureOf(
        const HmApiException('CHAT_PAUSED', 'x', statusCode: 503),
      );
      expect(paused.message, contains('paused on our side'));
      expect(paused.retryable, isTrue);
      final gone = failureOf(
        const HmApiException('USER_NOT_FOUND', 'x', statusCode: 404),
      );
      expect(gone.message, contains('could not find that person'));
      expect(gone.retryable, isFalse);
    });

    test('a bare not-allowed names the person and spells out the rule', () {
      final f = directFailureOf(
        const HmApiException('DM_NOT_ALLOWED', '', statusCode: 403),
        'Sharley',
      );
      expect(
        f.message,
        'You can message Sharley once you follow each other, or if they allow messages from anyone.',
      );
    });

    test('one chat row with no person does not hide the others', () {
      final inbox = DirectInboxView.fromJson({
        'items': [
          {'chatId': 'a', 'person': null},
          {
            'chatId': 'b',
            'person': {'id': 'p2', 'name': 'Bala'},
          },
        ],
        'totalUnread': 0,
      });
      expect(inbox.items.map((c) => c.chatId), ['b']);
    });
  });

  group('Chats partial failure', () {
    testWidgets('only people chats fail: says so, keeps squads, retries', (
      tester,
    ) async {
      var built = 0;
      await tester.pumpWidget(
        _chats(
          squads: () => Stream.value(
            const ChatInboxView(items: [_squad], totalUnread: 0),
          ),
          people: () => Stream<DirectInboxView>.error(_serverFault),
          onPeopleBuilt: () => built++,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('People chats could not load'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('chats-partial-reason'))).data,
        contains('on our side'),
      );
      expect(find.text('Group 4 early birds'), findsOneWidget);
      final before = built;
      await tester.tap(find.byKey(const Key('chats-retry')));
      await tester.pump();
      expect(built, greaterThan(before));
    });

    testWidgets('only squad chats fail while offline', (tester) async {
      await tester.pumpWidget(
        _chats(
          squads: () => Stream<ChatInboxView>.error(HmApiException.network()),
          people: () => Stream.value(DirectInboxView.empty),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Squad chats could not load'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('chats-partial-reason'))).data,
        startsWith('You are offline'),
      );
      expect(find.text('Some chats could not load.'), findsNothing);
    });

    testWidgets('both fail: one full error with the reason and a retry', (
      tester,
    ) async {
      await tester.pumpWidget(
        _chats(
          squads: () => Stream<ChatInboxView>.error(HmApiException.network()),
          people: () => Stream<DirectInboxView>.error(HmApiException.network()),
          scale: 2,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('You are offline'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('New message', () {
    testWidgets('a rule error is explained under the tapped person', (
      tester,
    ) async {
      final api = _Api(
        openError: const HmApiException('DM_NOT_ALLOWED', '', statusCode: 403),
      );
      await tester.pumpWidget(_newMessage(api));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('new-message-p1')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const Key('new-message-reason-p1')))
            .data,
        'You can message Sharley once you follow each other, or if they allow messages from anyone.',
      );
      expect(api.opens, 1);
    });

    testWidgets('offline shows the reason and a second tap tries again', (
      tester,
    ) async {
      final api = _Api(openError: HmApiException.network());
      await tester.pumpWidget(_newMessage(api));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('new-message-p1')));
      await tester.pumpAndSettle();
      final reason = tester
          .widget<Text>(find.byKey(const Key('new-message-reason-p1')))
          .data!;
      expect(reason, startsWith('You are offline'));
      expect(reason, endsWith('Tap to try again.'));
      await tester.tap(find.byKey(const Key('new-message-p1')));
      await tester.pumpAndSettle();
      expect(api.opens, 2);
    });

    testWidgets('a busy row ignores a second tap', (tester) async {
      final gate = Completer<void>();
      final api = _Api(openError: _serverFault, gate: gate);
      await tester.pumpWidget(_newMessage(api));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('new-message-p1')));
      await tester.pump();
      expect(find.byKey(const Key('new-message-busy')), findsOneWidget);
      await tester.tap(
        find.byKey(const Key('new-message-p1')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(api.opens, 1);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('new-message-busy')), findsNothing);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('new-message-reason-p1')))
            .data,
        contains('on our side'),
      );
    });
  });
}
