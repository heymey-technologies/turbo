@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:hm_features/src/squad/presentation/chat/chat_timeline.dart';
import 'package:material_ui/material_ui.dart';

/// Goldens for the shared chat bubbles (squad and one-to-one), light and dark at 100% and 200% text.
/// Regenerate on Linux: flutter test --update-goldens --tags golden test/chat_golden_test.dart
void main() {
  ChatMsg m(
    String id, {
    bool mine = false,
    String body = 'hello',
    String name = 'Bala',
    String user = 'u1',
    ChatTick? tick,
    DateTime? at,
  }) => ChatMsg(
    id: id,
    userId: mine ? 'me' : user,
    displayName: mine ? '' : name,
    kind: 'text',
    body: body,
    hidden: false,
    deleted: false,
    mine: mine,
    createdAt: at ?? DateTime(2026, 12, 5, 10),
    tick: tick,
    replyTo: null,
    forwarded: false,
    reactions: const [],
    starred: false,
    imageUrl: null,
    share: null,
  );

  final msgs = [
    m(
      '1',
      body: 'Did you finish the polity mock?',
      at: DateTime(2026, 12, 4, 21),
    ),
    m(
      '2',
      body: 'I got stuck on the last section',
      at: DateTime(2026, 12, 4, 21),
    ),
    m(
      '3',
      mine: true,
      body: 'Yes. 72 out of 100.',
      tick: ChatTick.seen,
      at: DateTime(2026, 12, 5, 9),
    ),
    m(
      '4',
      mine: true,
      body: 'Send me the notes link when you have it.',
      tick: ChatTick.delivered,
      at: DateTime(2026, 12, 5, 9),
    ),
    m(
      '5',
      body: 'Charu here',
      name: 'Charu',
      user: 'u2',
      at: DateTime(2026, 12, 5, 10),
    ),
  ];

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      for (final squad in [false, true]) {
        final name =
            'chat_${squad ? 'squad' : 'direct'}_${dark ? 'dark' : 'light'}_${(scale * 100).round()}';
        testWidgets(name, (t) async {
          t.view.physicalSize = const Size(400, 900);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          final keys = <String, GlobalKey>{};
          await t.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? HmTheme.dark() : HmTheme.light(),
              builder: (c, child) => MediaQuery(
                data: MediaQuery.of(
                  c,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: ListView(
                  children: chatTimelineItems(
                    messages: msgs,
                    now: DateTime(2026, 12, 5, 12),
                    keyOf: (id) => keys.putIfAbsent(id, GlobalKey.new),
                    bubble: (x, first) => ChatBubble(
                      message: x,
                      firstInRun: first,
                      showSender: squad,
                      avatar: squad
                          ? (a) => HmAvatar(
                              name: a.displayName,
                              size: 28,
                              ring: false,
                            )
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
          );
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/$name.png'),
          );
        });
      }
    }
  }
}
