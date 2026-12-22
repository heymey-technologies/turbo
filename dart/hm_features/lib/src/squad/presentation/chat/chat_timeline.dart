import 'package:material_ui/material_ui.dart';

import '../../application/chat_models.dart';
import 'message_bubble.dart';

/// Turns messages into the rows of a chat: a centred date line when the day changes (Today, Yesterday, then the
/// date), centred system lines, and bubbles grouped into runs. A run is consecutive messages from the same sender on
/// one day; the first bubble of a run gets the sender's name (squads), the picture and the wider gap above it.
///
/// Squad chats and one-to-one chats both use this, so they group and space identically.
List<Widget> chatTimelineItems({
  required List<ChatMsg> messages,
  required DateTime now,
  required GlobalKey Function(String id) keyOf,
  required Widget Function(ChatMsg message, bool firstInRun) bubble,
}) {
  final items = <Widget>[];
  DateTime? lastDay;
  ChatMsg? previous;
  for (final m in messages) {
    final day = DateTime(m.createdAt.year, m.createdAt.month, m.createdAt.day);
    if (lastDay != day) {
      items.add(ChatSystemLine(text: messageDay(m.createdAt, now)));
      lastDay = day;
      previous = null;
    }
    if (m.isSystem) {
      items.add(ChatSystemLine(key: keyOf(m.id), text: m.body ?? ''));
      previous = null;
      continue;
    }
    final first =
        previous == null ||
        previous.mine != m.mine ||
        previous.userId != m.userId;
    items.add(KeyedSubtree(key: keyOf(m.id), child: bubble(m, first)));
    previous = m;
  }
  return items;
}
