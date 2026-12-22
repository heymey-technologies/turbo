import 'dart:convert';

import 'package:flutter/foundation.dart';

/// The reactions on the long-press bar. A "+" opens [moreReactions].
const quickReactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

/// More emoji for the "+" picker, also used by the emoji button of the input bar.
const moreReactions = [
  '😀',
  '😃',
  '😄',
  '😁',
  '😆',
  '😅',
  '🤣',
  '😊',
  '🙂',
  '😉',
  '😍',
  '🥰',
  '😘',
  '😎',
  '🤩',
  '🤔',
  '😐',
  '😴',
  '😭',
  '😢',
  '😡',
  '🤯',
  '🥳',
  '😇',
  '👍',
  '👎',
  '👏',
  '🙌',
  '🙏',
  '💪',
  '👌',
  '🤝',
  '✌️',
  '🤞',
  '👀',
  '🔥',
  '❤️',
  '💙',
  '💛',
  '💯',
  '✅',
  '❌',
  '⭐',
  '🎯',
  '🏆',
  '🚀',
  '📚',
  '✏️',
  '📝',
  '💡',
  '⏰',
  '☕',
  '🌙',
  '🌞',
  '🎉',
  '🥇',
];

/// What the ticks on my own message mean (contract `ChatMessageView.tick`).
enum ChatTick { sent, delivered, seen }

ChatTick? _tick(Object? v) => switch (v) {
  'sent' => ChatTick.sent,
  'delivered' => ChatTick.delivered,
  'seen' => ChatTick.seen,
  _ => null,
};

@immutable
class ChatQuote {
  const ChatQuote({
    required this.id,
    required this.displayName,
    required this.snippet,
    required this.kind,
  });

  factory ChatQuote.fromJson(Map<String, dynamic> j) => ChatQuote(
    id: '${j['id']}',
    displayName: '${j['displayName'] ?? ''}',
    snippet: '${j['snippet'] ?? ''}',
    kind: '${j['kind'] ?? 'text'}',
  );

  final String id;
  final String displayName;
  final String snippet;
  final String kind;
}

@immutable
class ChatReactionCount {
  const ChatReactionCount({
    required this.emoji,
    required this.count,
    required this.mine,
  });

  factory ChatReactionCount.fromJson(Map<String, dynamic> j) =>
      ChatReactionCount(
        emoji: '${j['emoji']}',
        count: (j['count'] as num?)?.toInt() ?? 0,
        mine: j['mine'] == true,
      );

  final String emoji;
  final int count;
  final bool mine;
}

/// A shared object (a post, a doubt, a topic) drawn as a card that opens it.
@immutable
class ChatShare {
  const ChatShare({
    required this.objectType,
    required this.objectId,
    required this.title,
    this.subtitle,
  });

  factory ChatShare.fromJson(Map<String, dynamic> j) => ChatShare(
    objectType: '${j['objectType']}',
    objectId: '${j['objectId']}',
    title: '${j['title'] ?? ''}',
    subtitle: j['subtitle'] as String?,
  );

  final String objectType;
  final String objectId;
  final String title;
  final String? subtitle;
}

/// How a one-to-one message carries a share card: the text starts with this marker, then JSON.
const directSharePrefix = '[[hm-share]]';

/// The card and note inside a one-to-one message body, or null when it is plain text.
({ChatShare card, String? note})? parseDirectShare(String? body) {
  if (body == null || !body.startsWith(directSharePrefix)) return null;
  try {
    final j = _decode(body.substring(directSharePrefix.length));
    return (
      card: ChatShare(
        objectType: '${j['t']}',
        objectId: '${j['i']}',
        title: '${j['ti'] ?? ''}',
        subtitle: j['st'] as String?,
      ),
      note: j['n'] as String?,
    );
  } on Object {
    return null;
  }
}

Map<String, dynamic> _decode(String s) {
  final v = jsonDecode(s);
  if (v is Map<String, dynamic>) return v;
  throw const FormatException('not an object');
}

/// One squad message as the server sends it (contract `ChatMessageView`).
@immutable
class ChatMsg {
  const ChatMsg({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.kind,
    required this.body,
    required this.hidden,
    required this.deleted,
    required this.mine,
    required this.createdAt,
    required this.tick,
    required this.replyTo,
    required this.forwarded,
    required this.reactions,
    required this.starred,
    required this.imageUrl,
    required this.share,
    this.pending = false,
  });

  factory ChatMsg.fromJson(Map<String, dynamic> j) {
    final reply = j['replyTo'];
    final share = j['share'];
    return ChatMsg(
      id: '${j['id']}',
      userId: '${j['userId']}',
      displayName: '${j['displayName'] ?? ''}',
      kind: '${j['kind'] ?? 'text'}',
      body: j['body'] as String?,
      hidden: j['hidden'] == true,
      deleted: j['deleted'] == true,
      mine: j['mine'] == true,
      createdAt:
          DateTime.tryParse('${j['createdAt'] ?? ''}')?.toLocal() ??
          DateTime.now(),
      tick: _tick(j['tick']),
      replyTo: reply is Map ? ChatQuote.fromJson(reply.cast()) : null,
      forwarded: j['forwarded'] == true,
      reactions: [
        for (final r in (j['reactions'] as List? ?? const []))
          if (r is Map) ChatReactionCount.fromJson(r.cast()),
      ],
      starred: j['starred'] == true,
      imageUrl: j['imageUrl'] as String?,
      share: share is Map ? ChatShare.fromJson(share.cast()) : null,
    );
  }

  /// One one-to-one message (contract `DirectMessageView`) as the shared chat widgets draw it. [peerName] names the
  /// other person on their messages and in reply quotes. A share card travels inside the text; it is split out here.
  factory ChatMsg.fromDirectJson(
    Map<String, dynamic> j, {
    required String peerName,
  }) {
    final mine = j['mine'] == true;
    final reply = j['replyTo'];
    final body = j['body'] as String?;
    final shared = parseDirectShare(body);
    return ChatMsg(
      id: '${j['id']}',
      userId: mine ? 'me' : 'peer',
      displayName: mine ? '' : peerName,
      kind: shared != null ? 'share' : '${j['kind'] ?? 'text'}',
      body: shared != null ? shared.note : body,
      hidden: j['hidden'] == true,
      deleted: j['deleted'] == true,
      mine: mine,
      createdAt:
          DateTime.tryParse('${j['createdAt'] ?? ''}')?.toLocal() ??
          DateTime.now(),
      tick: _tick(j['tick']),
      replyTo: reply is Map
          ? ChatQuote(
              id: '${reply['id']}',
              displayName: reply['mine'] == true ? 'You' : peerName,
              snippet: '${reply['snippet'] ?? ''}',
              kind: '${reply['kind'] ?? 'text'}',
            )
          : null,
      forwarded: j['forwarded'] == true,
      reactions: [
        for (final r in (j['reactions'] as List? ?? const []))
          if (r is Map) ChatReactionCount.fromJson(r.cast()),
      ],
      starred: j['starred'] == true,
      imageUrl: j['imageUrl'] as String?,
      share: shared?.card,
    );
  }

  /// A message I just sent, shown at once with a clock until the server answers.
  factory ChatMsg.pendingText({
    required String localId,
    required String body,
    required ChatQuote? replyTo,
    required String userId,
  }) => ChatMsg(
    id: localId,
    userId: userId,
    displayName: '',
    kind: 'text',
    body: body,
    hidden: false,
    deleted: false,
    mine: true,
    createdAt: DateTime.now(),
    tick: null,
    replyTo: replyTo,
    forwarded: false,
    reactions: const [],
    starred: false,
    imageUrl: null,
    share: null,
    pending: true,
  );

  final String id;
  final String userId;
  final String displayName;

  /// text, image, share or system.
  final String kind;
  final String? body;
  final bool hidden;
  final bool deleted;
  final bool mine;
  final DateTime createdAt;
  final ChatTick? tick;
  final ChatQuote? replyTo;
  final bool forwarded;
  final List<ChatReactionCount> reactions;
  final bool starred;
  final String? imageUrl;
  final ChatShare? share;
  final bool pending;

  bool get isSystem => kind == 'system';
  bool get gone => deleted || hidden;

  /// Messages that can be reacted to, replied to, starred, forwarded or pinned.
  bool get actionable => !isSystem && !gone && !pending;

  ChatMsg copyWith({bool? starred, List<ChatReactionCount>? reactions}) =>
      ChatMsg(
        id: id,
        userId: userId,
        displayName: displayName,
        kind: kind,
        body: body,
        hidden: hidden,
        deleted: deleted,
        mine: mine,
        createdAt: createdAt,
        tick: tick,
        replyTo: replyTo,
        forwarded: forwarded,
        reactions: reactions ?? this.reactions,
        starred: starred ?? this.starred,
        imageUrl: imageUrl,
        share: share,
        pending: pending,
      );

  /// A short line for lists and quotes.
  String get preview {
    if (deleted) return 'This message was deleted';
    if (hidden) return 'Removed by a moderator';
    if (kind == 'image') return (body?.isNotEmpty ?? false) ? body! : 'Photo';
    if (kind == 'share') return share?.title ?? 'Shared item';
    return body ?? '';
  }
}
