import 'package:flutter/foundation.dart';

import '../../feed/domain/feed_models.dart' show PersonView;

/// One-to-one messages (r29). Display names only. What is stored, encrypted and timed lives on the server; the app
/// only shows it.

/// The three timer choices. 0 keeps messages; otherwise they disappear this many seconds after they are sent.
const disappearChoices = <int>[0, 86400, 604800];

/// "Off", "24 hours" or "7 days".
String disappearLabel(int seconds) => switch (seconds) {
  0 => 'Off',
  86400 => '24 hours',
  604800 => '7 days',
  _ => '${(seconds / 3600).round()} hours',
};

/// The calm line under a chat that tells what the timer does.
String disappearHint(int seconds) => seconds == 0
    ? 'Messages stay until someone deletes the chat.'
    : 'New messages disappear after ${disappearLabel(seconds)}.';

/// One chat in the Chats list (contract `DirectChatItem`).
@immutable
class DirectChatView {
  const DirectChatView({
    required this.chatId,
    required this.person,
    required this.muted,
    required this.disappearSeconds,
    required this.unread,
    this.lastId,
    this.lastBody,
    this.lastHidden = false,
    this.lastMine = false,
    this.lastAt,
  });

  factory DirectChatView.fromJson(Map<String, dynamic> j) {
    final last = j['last'];
    final l = last is Map ? last.cast<String, dynamic>() : null;
    return DirectChatView(
      chatId: '${j['chatId']}',
      person: PersonView.fromJson(
        Map<String, dynamic>.from(j['person'] as Map),
      ),
      muted: j['muted'] == true,
      disappearSeconds: (j['disappearSeconds'] as num?)?.toInt() ?? 604800,
      unread: (j['unread'] as num?)?.toInt() ?? 0,
      lastId: l?['id'] as String?,
      lastBody: l?['body'] as String?,
      lastHidden: l?['hidden'] == true,
      lastMine: l?['mine'] == true,
      lastAt: DateTime.tryParse('${l?['createdAt'] ?? ''}')?.toLocal(),
    );
  }

  final String chatId;
  final PersonView person;
  final bool muted;
  final int disappearSeconds;
  final int unread;

  /// The newest message, so "Report" in the list can name it.
  final String? lastId;
  final String? lastBody;
  final bool lastHidden;
  final bool lastMine;
  final DateTime? lastAt;

  DirectChatView copyWith({bool? muted, int? unread}) => DirectChatView(
    chatId: chatId,
    person: person,
    muted: muted ?? this.muted,
    disappearSeconds: disappearSeconds,
    unread: unread ?? this.unread,
    lastId: lastId,
    lastBody: lastBody,
    lastHidden: lastHidden,
    lastMine: lastMine,
    lastAt: lastAt,
  );
}

@immutable
class DirectInboxView {
  const DirectInboxView({required this.items, required this.totalUnread});

  factory DirectInboxView.fromJson(Map<String, dynamic> j) => DirectInboxView(
    items: [
      for (final i in (j['items'] as List? ?? const []))
        // One row with no person must not hide every other chat.
        if (i is Map && i['person'] is Map)
          DirectChatView.fromJson(i.cast<String, dynamic>()),
    ],
    totalUnread: (j['totalUnread'] as num?)?.toInt() ?? 0,
  );

  static const empty = DirectInboxView(items: [], totalUnread: 0);

  final List<DirectChatView> items;
  final int totalUnread;
}

/// What `POST /v1/chats/direct` answers: the chat to open.
@immutable
class DirectChatSummaryView {
  const DirectChatSummaryView({
    required this.chatId,
    required this.person,
    required this.muted,
    required this.disappearSeconds,
  });

  factory DirectChatSummaryView.fromJson(Map<String, dynamic> j) =>
      DirectChatSummaryView(
        chatId: '${j['chatId']}',
        person: PersonView.fromJson(
          Map<String, dynamic>.from(j['person'] as Map),
        ),
        muted: j['muted'] == true,
        disappearSeconds: (j['disappearSeconds'] as num?)?.toInt() ?? 604800,
      );

  final String chatId;
  final PersonView person;
  final bool muted;
  final int disappearSeconds;
}

/// One message in a thread (contract `DirectMessageView`).
@immutable
class DirectMessageItem {
  const DirectMessageItem({
    required this.id,
    required this.mine,
    required this.hidden,
    required this.createdAt,
    this.body,
    this.expiresAt,
  });

  factory DirectMessageItem.fromJson(Map<String, dynamic> j) =>
      DirectMessageItem(
        id: '${j['id']}',
        mine: j['mine'] == true,
        body: j['body'] as String?,
        hidden: j['hidden'] == true,
        createdAt:
            DateTime.tryParse('${j['createdAt']}')?.toLocal() ?? DateTime.now(),
        expiresAt: DateTime.tryParse('${j['expiresAt'] ?? ''}')?.toLocal(),
      );

  final String id;
  final bool mine;
  final String? body;
  final bool hidden;
  final DateTime createdAt;
  final DateTime? expiresAt;
}

@immutable
class DirectThreadView {
  const DirectThreadView({
    required this.items,
    required this.muted,
    required this.disappearSeconds,
    this.person,
  });

  factory DirectThreadView.fromJson(Map<String, dynamic> j) => DirectThreadView(
    items: [
      for (final m in (j['items'] as List? ?? const []))
        if (m is Map) DirectMessageItem.fromJson(Map<String, dynamic>.from(m)),
    ],
    muted: j['muted'] == true,
    disappearSeconds: (j['disappearSeconds'] as num?)?.toInt() ?? 604800,
    person: j['person'] is Map
        ? PersonView.fromJson(Map<String, dynamic>.from(j['person'] as Map))
        : null,
  );

  final List<DirectMessageItem> items;
  final bool muted;
  final int disappearSeconds;
  final PersonView? person;
}

/// My own bio and privacy switches (contract `SocialSettings`).
@immutable
class SocialSettingsView {
  const SocialSettingsView({
    this.bio = '',
    this.isPrivate = false,
    this.allowDmFromAnyone = false,
  });

  factory SocialSettingsView.fromJson(Map<String, dynamic> j) =>
      SocialSettingsView(
        bio: '${j['bio'] ?? ''}',
        isPrivate: j['isPrivate'] == true,
        allowDmFromAnyone: j['allowDmFromAnyone'] == true,
      );

  final String bio;
  final bool isPrivate;
  final bool allowDmFromAnyone;
}
