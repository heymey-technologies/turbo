import 'package:flutter/foundation.dart';

import '../../feed/domain/feed_models.dart' show PersonView;

/// Followers and following lists, and the in-app inbox (r22). Display names only.

enum FollowKind { followers, following }

/// One person in a followers or following list.
@immutable
class FollowRowView {
  const FollowRowView({
    required this.person,
    required this.followedByMe,
    required this.isMe,
    this.trackCode,
  });

  factory FollowRowView.fromJson(Map<String, dynamic> j) => FollowRowView(
    person: PersonView.fromJson(j),
    followedByMe: j['followedByMe'] == true,
    isMe: j['isMe'] == true,
    trackCode: j['trackCode'] as String?,
  );

  final PersonView person;
  final bool followedByMe;
  final bool isMe;
  final String? trackCode;

  FollowRowView withFollowing(bool on) => FollowRowView(
    person: person,
    followedByMe: on,
    isMe: isMe,
    trackCode: trackCode,
  );
}

@immutable
class FollowPageView {
  const FollowPageView({required this.items, this.nextCursor});

  factory FollowPageView.fromJson(Map<String, dynamic> j) => FollowPageView(
    items: [
      for (final r in (j['items'] as List? ?? const []))
        FollowRowView.fromJson(Map<String, dynamic>.from(r as Map)),
    ],
    nextCursor: j['nextCursor'] as String?,
  );

  final List<FollowRowView> items;
  final String? nextCursor;
}

/// One thing in the inbox. [kind] is `new_follower` today.
@immutable
class NoticeView {
  const NoticeView({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
    this.actorId,
    this.actorAvatarKey,
    this.route,
    this.count = 1,
  });

  factory NoticeView.fromJson(Map<String, dynamic> j) => NoticeView(
    id: j['id'] as String,
    kind: j['kind'] as String,
    actorId: j['actorId'] as String?,
    actorAvatarKey: j['actorAvatarKey'] as String?,
    title: j['title'] as String,
    body: j['body'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    read: j['read'] == true,
    route: j['route'] as String?,
    count: (j['count'] as num?)?.toInt() ?? 1,
  );

  /// This row, marked read.
  NoticeView asRead() => NoticeView(
    id: id,
    kind: kind,
    actorId: actorId,
    actorAvatarKey: actorAvatarKey,
    title: title,
    body: body,
    createdAt: createdAt,
    read: true,
    route: route,
    count: count,
  );

  final String id;
  final String kind;
  final String? actorId;

  /// DiceBear seed of the person who caused it; null when unknown (the tile then shows their initial).
  final String? actorAvatarKey;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  /// App route opened on tap, such as `/post/<id>`.
  final String? route;

  /// How many people this row stands for ("Asha and 4 others").
  final int count;
}

@immutable
class NoticePageView {
  const NoticePageView({
    required this.items,
    required this.unread,
    this.nextCursor,
  });

  factory NoticePageView.fromJson(Map<String, dynamic> j) => NoticePageView(
    items: [
      for (final r in (j['items'] as List? ?? const []))
        NoticeView.fromJson(Map<String, dynamic>.from(r as Map)),
    ],
    nextCursor: j['nextCursor'] as String?,
    unread: (j['unread'] as num?)?.toInt() ?? 0,
  );

  final List<NoticeView> items;
  final String? nextCursor;
  final int unread;
}
