import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../shell/shell_chrome.dart';

/// How often the chats list and the unread badge refresh while they are on screen. No sockets.
const chatsPollEvery = Duration(seconds: 60);

/// One squad chat in the Chats list (contract `ChatInbox` item).
class ChatPreview {
  const ChatPreview({
    required this.squadId,
    required this.name,
    required this.examCode,
    required this.unread,
    this.iconKey = 'lamp',
    this.muted = false,
    this.lastAuthor,
    this.lastBody,
    this.lastHidden = false,
    this.lastMine = false,
    this.lastAt,
  });

  factory ChatPreview.fromJson(Map<String, dynamic> j) {
    final last = j['last'];
    final l = last is Map ? last.cast<String, dynamic>() : null;
    return ChatPreview(
      squadId: '${j['squadId']}',
      name: '${j['name'] ?? ''}',
      examCode: '${j['examCode'] ?? ''}',
      unread: (j['unread'] as num?)?.toInt() ?? 0,
      iconKey: '${j['iconKey'] ?? 'lamp'}',
      muted: j['muted'] == true,
      lastAuthor: l?['displayName'] as String?,
      lastBody: l?['body'] as String?,
      lastHidden: l?['hidden'] == true,
      lastMine: l?['mine'] == true,
      lastAt: DateTime.tryParse('${l?['createdAt'] ?? ''}')?.toLocal(),
    );
  }

  final String squadId;
  final String name;
  final String examCode;
  final int unread;

  /// The in-app group icon key (r30).
  final String iconKey;
  final bool muted;
  final String? lastAuthor;
  final String? lastBody;
  final bool lastHidden;
  final bool lastMine;
  final DateTime? lastAt;

  bool get hasMessages => lastAt != null;
}

class ChatInboxView {
  const ChatInboxView({required this.items, required this.totalUnread});

  factory ChatInboxView.fromJson(Map<String, dynamic> j) => ChatInboxView(
    items: [
      for (final i in (j['items'] as List? ?? const []))
        if (i is Map) ChatPreview.fromJson(i.cast<String, dynamic>()),
    ],
    totalUnread: (j['totalUnread'] as num?)?.toInt() ?? 0,
  );

  final List<ChatPreview> items;
  final int totalUnread;
}

/// My chats, refreshed every [chatsPollEvery] while something on screen watches it. Stops when nothing does.
final chatInboxProvider = StreamProvider.autoDispose<ChatInboxView>((ref) {
  final api = ref.watch(hmApiProvider);
  final out = StreamController<ChatInboxView>();
  Future<void> load() async {
    try {
      final v = ChatInboxView.fromJson(await api.squadChats());
      if (!out.isClosed) out.add(v);
    } on Object catch (e, s) {
      if (!out.isClosed) out.addError(e, s);
    }
  }

  unawaited(load());
  final timer = Timer.periodic(chatsPollEvery, (_) => load());
  ref.onDispose(() {
    timer.cancel();
    out.close();
  });
  return out.stream;
});

/// Unread messages across my squads, for the chat icon badge. 0 while loading or when offline.
final chatUnreadProvider = Provider.autoDispose<int>(
  (ref) => ref.watch(chatInboxProvider).value?.totalUnread ?? 0,
);

/// The chat was opened: mark it read on the server, then refresh the list and badge.
Future<void> markChatRead(WidgetRef ref, String squadId) async {
  try {
    await ref.read(hmApiProvider).markSquadRead(squadId);
  } on Object {
    // The next open tries again; an unread count that is briefly too high is harmless.
  }
  ref.invalidate(chatInboxProvider);
  // The chat icon badge follows at once instead of waiting for the next poll.
  await ref.read(badgesProvider.notifier).refresh();
}
