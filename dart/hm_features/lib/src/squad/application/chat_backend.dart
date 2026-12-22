import 'package:hm_core/hm_core.dart';

import 'chat_models.dart';

/// One page of a chat as the server sends it, already turned into [ChatMsg]s.
class ChatPageData {
  const ChatPageData({
    required this.items,
    this.pinned,
    this.peerOnline,
    this.peerLastSeenAt,
    this.muted,
    this.disappearSeconds,
  });

  final List<ChatMsg> items;
  final ChatMsg? pinned;

  /// One-to-one chats only: whether the other person is active now. Null when not known or not shared.
  final bool? peerOnline;
  final DateTime? peerLastSeenAt;

  /// One-to-one chats: my mute switch and the disappearing-message timer (0 = off).
  final bool? muted;
  final int? disappearSeconds;
}

/// What a chat screen needs from the server. Squad chats and one-to-one chats implement it, so one controller, one
/// bubble, one input bar and one selection bar serve both.
abstract class ChatBackend {
  /// True when [page] can return older messages with `before` (squad chat). One-to-one chats show the newest page.
  bool get supportsOlder;

  Future<ChatPageData> page({String? before});
  Future<void> markRead();
  Future<ChatMsg> post({String body = '', String? replyToId, String? imageId});
  Future<Map<String, dynamic>> imageTicket(String contentType);
  Future<void> react(String id, String emoji);
  Future<void> star(String id, bool on);
  Future<void> delete(String id, String scope);
  Future<void> pin(String? id);
}

List<ChatMsg> _squadItems(Map<String, dynamic> page) => [
  for (final i in (page['items'] as List? ?? const []))
    if (i is Map) ChatMsg.fromJson(i.cast<String, dynamic>()),
];

class SquadChatBackend implements ChatBackend {
  SquadChatBackend(this.api, this.squadId);
  final HmApi api;
  final String squadId;

  @override
  bool get supportsOlder => true;

  @override
  Future<ChatPageData> page({String? before}) async {
    final r = await api.squadChat(squadId, before: before);
    final p = r['pinned'];
    return ChatPageData(
      items: _squadItems(r),
      pinned: p is Map ? ChatMsg.fromJson(p.cast<String, dynamic>()) : null,
    );
  }

  @override
  Future<void> markRead() => api.markSquadRead(squadId);

  @override
  Future<ChatMsg> post({
    String body = '',
    String? replyToId,
    String? imageId,
  }) async => ChatMsg.fromJson(
    await api.postSquadChat(
      squadId,
      body: body,
      replyToId: replyToId,
      imageId: imageId,
    ),
  );

  @override
  Future<Map<String, dynamic>> imageTicket(String contentType) =>
      api.createChatImageUpload(squadId, contentType);

  @override
  Future<void> react(String id, String emoji) =>
      api.reactToSquadMessage(id, emoji);

  @override
  Future<void> star(String id, bool on) => api.starSquadMessage(id, on);

  @override
  Future<void> delete(String id, String scope) =>
      api.deleteSquadMessage(id, scope);

  @override
  Future<void> pin(String? id) => api.pinSquadMessage(squadId, id);
}

class DirectChatBackend implements ChatBackend {
  DirectChatBackend(this.api, this.chatId, this.peerName);
  final HmApi api;
  final String chatId;
  final String peerName;

  @override
  bool get supportsOlder => false;

  ChatMsg _msg(Map<String, dynamic> j) =>
      ChatMsg.fromDirectJson(j, peerName: peerName);

  @override
  Future<ChatPageData> page({String? before}) async {
    if (before != null) return const ChatPageData(items: []);
    final r = await api.directMessages(chatId);
    final p = r['pinned'];
    final presence = r['presence'];
    final pr = presence is Map ? presence.cast<String, dynamic>() : null;
    return ChatPageData(
      items: [
        for (final i in (r['items'] as List? ?? const []))
          if (i is Map) _msg(i.cast<String, dynamic>()),
      ],
      pinned: p is Map ? _msg(p.cast<String, dynamic>()) : null,
      peerOnline: pr == null ? null : pr['online'] == true,
      peerLastSeenAt: DateTime.tryParse(
        '${pr?['lastSeenAt'] ?? ''}',
      )?.toLocal(),
      muted: r['muted'] == true,
      disappearSeconds: (r['disappearSeconds'] as num?)?.toInt(),
    );
  }

  @override
  Future<void> markRead() => api.markDirectChatRead(chatId);

  @override
  Future<ChatMsg> post({
    String body = '',
    String? replyToId,
    String? imageId,
  }) async => _msg(
    await api.sendDirectMessage(
      chatId,
      body,
      replyToId: replyToId,
      imageId: imageId,
    ),
  );

  @override
  Future<Map<String, dynamic>> imageTicket(String contentType) =>
      api.createDirectChatImageUpload(chatId, contentType);

  @override
  Future<void> react(String id, String emoji) =>
      api.reactToDirectMessage(id, emoji);

  @override
  Future<void> star(String id, bool on) => api.starDirectMessage(id, on);

  @override
  Future<void> delete(String id, String scope) =>
      api.deleteDirectMessage(id, scope);

  @override
  Future<void> pin(String? id) => api.pinDirectMessage(chatId, id);
}
