import 'package:flutter/foundation.dart';

/// How I follow someone. `requested` means they have a private account and have not answered yet.
enum FollowState {
  none,
  following,
  requested;

  static FollowState parse(Object? v) => switch (v) {
    'following' => FollowState.following,
    'requested' => FollowState.requested,
    _ => FollowState.none,
  };
}

@immutable
class PersonView {
  const PersonView({
    required this.id,
    required this.name,
    this.avatarKey,
    this.followState = FollowState.none,
  });

  final String id;
  final String name;
  final String? avatarKey;

  /// Present on search results, suggestions and follow requests; `none` elsewhere.
  final FollowState followState;

  PersonView withFollowState(FollowState s) =>
      PersonView(id: id, name: name, avatarKey: avatarKey, followState: s);

  static PersonView fromJson(Map<String, dynamic> j) => PersonView(
    id: '${j['id']}',
    name: '${j['displayName'] ?? 'Learner'}',
    avatarKey: j['avatarKey'] as String?,
    followState: FollowState.parse(j['followState']),
  );
}

/// The six reactions, in picker order (release 2.1). Labels are what screen readers say.
enum Reaction {
  like('like', 'Like'),
  support('support', 'Support'),
  love('love', 'Love'),
  insightful('insightful', 'Insightful'),
  funny('funny', 'Funny'),
  sad('sad', 'Sad');

  const Reaction(this.wire, this.label);
  final String wire;
  final String label;

  static Reaction? fromWire(Object? v) {
    for (final r in values) {
      if (r.wire == v) return r;
    }
    return null;
  }
}

@immutable
class PostImage {
  const PostImage({
    required this.url,
    required this.width,
    required this.height,
  });

  /// A signed link that expires in about an hour; reload the feed for a fresh one.
  final String url;
  final int width;
  final int height;

  double get aspect => width > 0 && height > 0 ? width / height : 1;

  static PostImage fromJson(Map<String, dynamic> j) => PostImage(
    url: '${j['url']}',
    width: (j['width'] as num?)?.toInt() ?? 0,
    height: (j['height'] as num?)?.toInt() ?? 0,
  );
}

@immutable
class PostView {
  const PostView({
    required this.id,
    required this.kind,
    required this.body,
    required this.author,
    required this.createdAt,
    this.likeCount = 0,
    this.commentCount = 0,
    this.repostCount = 0,
    this.likedByMe = false,
    this.savedByMe = false,
    this.repostedByMe = false,
    this.isMine = false,
    this.trackCode,
    this.repostOf,
    this.images = const [],
    this.reactions = const {},
    this.myReaction,
    this.impressions,
    this.editedAt,
    this.boosted = false,
  });

  final String id;

  /// text | doubt | question | study_log | milestone | mock_score | repost
  final String kind;
  final String body;
  final PersonView author;
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;
  final int repostCount;
  final bool likedByMe;
  final bool savedByMe;
  final bool repostedByMe;
  final bool isMine;
  final String? trackCode;
  final PostView? repostOf;
  final List<PostImage> images;

  /// Count per reaction type; [likeCount] is the total.
  final Map<Reaction, int> reactions;
  final Reaction? myReaction;

  /// Unique viewers. Only set on my own posts; the server sends null for everyone else's.
  final int? impressions;

  /// When the author last changed the text; null if never. Shown as "edited".
  final DateTime? editedAt;

  /// A paid boost is running on this post.
  final bool boosted;

  /// The post the actions act on: the original for a repost.
  PostView get target => repostOf ?? this;

  /// Reaction types with at least one, most used first (ties keep picker order).
  List<Reaction> get topReactions {
    final list = Reaction.values.where((r) => (reactions[r] ?? 0) > 0).toList()
      ..sort((a, b) => (reactions[b] ?? 0).compareTo(reactions[a] ?? 0));
    return list;
  }

  /// My reaction changed locally before the server answers: counts move with it.
  PostView withReaction(Reaction? next) {
    final counts = Map<Reaction, int>.from(reactions);
    var total = likeCount;
    final prev = myReaction;
    if (prev != null) {
      counts[prev] = ((counts[prev] ?? 0) - 1).clamp(0, 1 << 30);
      total -= 1;
    }
    if (next != null) {
      counts[next] = (counts[next] ?? 0) + 1;
      total += 1;
    }
    return copyWith(
      likeCount: total < 0 ? 0 : total,
      likedByMe: next != null,
      reactions: counts,
      myReaction: next,
      clearReaction: next == null,
    );
  }

  PostView copyWith({
    int? likeCount,
    bool? likedByMe,
    bool? savedByMe,
    int? commentCount,
    int? repostCount,
    bool? repostedByMe,
    Map<Reaction, int>? reactions,
    Reaction? myReaction,
    bool clearReaction = false,
    String? body,
    DateTime? editedAt,
    bool? boosted,
  }) => PostView(
    id: id,
    kind: kind,
    body: body ?? this.body,
    author: author,
    createdAt: createdAt,
    likeCount: likeCount ?? this.likeCount,
    commentCount: commentCount ?? this.commentCount,
    repostCount: repostCount ?? this.repostCount,
    likedByMe: likedByMe ?? this.likedByMe,
    savedByMe: savedByMe ?? this.savedByMe,
    repostedByMe: repostedByMe ?? this.repostedByMe,
    isMine: isMine,
    trackCode: trackCode,
    repostOf: repostOf,
    images: images,
    reactions: reactions ?? this.reactions,
    myReaction: clearReaction ? null : (myReaction ?? this.myReaction),
    impressions: impressions,
    editedAt: editedAt ?? this.editedAt,
    boosted: boosted ?? this.boosted,
  );

  static Map<Reaction, int> _counts(Object? j) {
    if (j is! Map) return const {};
    return {
      for (final r in Reaction.values)
        if ((j[r.wire] as num?) != null && (j[r.wire] as num) > 0)
          r: (j[r.wire] as num).toInt(),
    };
  }

  static PostView fromJson(Map<String, dynamic> j) => PostView(
    id: '${j['id']}',
    kind: '${j['kind']}',
    body: '${j['body'] ?? ''}',
    author: PersonView.fromJson(Map<String, dynamic>.from(j['author'] as Map)),
    createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
    likeCount: (j['likeCount'] as num?)?.toInt() ?? 0,
    commentCount: (j['commentCount'] as num?)?.toInt() ?? 0,
    repostCount: (j['repostCount'] as num?)?.toInt() ?? 0,
    likedByMe: j['likedByMe'] == true,
    savedByMe: j['savedByMe'] == true,
    repostedByMe: j['repostedByMe'] == true,
    isMine: j['isMine'] == true,
    trackCode: j['trackCode'] as String?,
    repostOf: j['repostOf'] is Map
        ? PostView.fromJson(Map<String, dynamic>.from(j['repostOf'] as Map))
        : null,
    images: [
      for (final i in (j['images'] as List? ?? const []))
        if (i is Map) PostImage.fromJson(Map<String, dynamic>.from(i)),
    ],
    // Older servers sent only likedByMe: treat it as a like.
    reactions: j['reactions'] is Map
        ? _counts(j['reactions'])
        : {
            if (((j['likeCount'] as num?)?.toInt() ?? 0) > 0)
              Reaction.like: (j['likeCount'] as num).toInt(),
          },
    myReaction: j.containsKey('myReaction')
        ? Reaction.fromWire(j['myReaction'])
        : (j['likedByMe'] == true ? Reaction.like : null),
    impressions: (j['impressions'] as num?)?.toInt(),
    editedAt: j['editedAt'] == null
        ? null
        : DateTime.tryParse('${j['editedAt']}'),
    boosted: j['boosted'] == true,
  );
}

@immutable
class CommentView {
  const CommentView({
    required this.id,
    required this.body,
    required this.author,
    required this.createdAt,
    this.isMine = false,
    this.parentCommentId,
    this.replyTo,
    this.replyCount = 0,
    this.likeCount = 0,
    this.likedByMe = false,
    this.isPostAuthor = false,
    this.canDelete = false,
  });

  final String id;
  final String body;
  final PersonView author;
  final DateTime createdAt;
  final bool isMine;

  /// The top-level comment this sits under; null on a top-level comment.
  final String? parentCommentId;

  /// Who this answers (shown as "@name"); null on a top-level comment.
  final PersonView? replyTo;
  final int replyCount;
  final int likeCount;
  final bool likedByMe;

  /// True when the post's author wrote it: shows the "Author" badge.
  final bool isPostAuthor;

  /// Mine, or any comment on my own post.
  final bool canDelete;

  bool get isReply => parentCommentId != null;

  CommentView copyWith({int? replyCount, int? likeCount, bool? likedByMe}) =>
      CommentView(
        id: id,
        body: body,
        author: author,
        createdAt: createdAt,
        isMine: isMine,
        parentCommentId: parentCommentId,
        replyTo: replyTo,
        replyCount: replyCount ?? this.replyCount,
        likeCount: likeCount ?? this.likeCount,
        likedByMe: likedByMe ?? this.likedByMe,
        isPostAuthor: isPostAuthor,
        canDelete: canDelete,
      );

  /// The name as written after "@": spaces become underscores, like the server's handle.
  static String handleOf(String name) =>
      name.trim().replaceAll(RegExp(r'\s+'), '_');

  static CommentView fromJson(Map<String, dynamic> j) {
    final to = j['replyTo'];
    return CommentView(
      id: '${j['id']}',
      body: '${j['body']}',
      author: PersonView.fromJson(
        Map<String, dynamic>.from(j['author'] as Map),
      ),
      createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
      isMine: j['isMine'] == true,
      parentCommentId: j['parentCommentId'] as String?,
      replyTo: to is Map
          ? PersonView(
              id: '${to['id']}',
              name: '${to['displayName'] ?? 'Learner'}',
            )
          : null,
      replyCount: (j['replyCount'] as num?)?.toInt() ?? 0,
      likeCount: (j['likeCount'] as num?)?.toInt() ?? 0,
      likedByMe: j['likedByMe'] == true,
      isPostAuthor: j['isPostAuthor'] == true,
      canDelete: j['canDelete'] == true || j['isMine'] == true,
    );
  }
}

@immutable
class ProfileView {
  const ProfileView({
    required this.person,
    required this.followers,
    required this.following,
    required this.posts,
    required this.followedByMe,
    required this.isMe,
    required this.recentPosts,
    this.trackCode,
    this.followState = FollowState.none,
    this.bio = '',
    this.isPrivate = false,
    this.canMessage = false,
    this.postsHidden = false,
  });

  final PersonView person;
  final int followers;
  final int following;
  final int posts;
  final bool followedByMe;
  final bool isMe;
  final List<PostView> recentPosts;
  final String? trackCode;

  /// Drives the Follow, Requested and Following button.
  final FollowState followState;
  final String bio;
  final bool isPrivate;

  /// True when I may start or continue a message chat with them.
  final bool canMessage;

  /// A private account I am not following: no posts are shown, only counts.
  final bool postsHidden;

  static ProfileView fromJson(Map<String, dynamic> j) => ProfileView(
    person: PersonView.fromJson(j),
    followers: (j['followers'] as num?)?.toInt() ?? 0,
    following: (j['following'] as num?)?.toInt() ?? 0,
    posts: (j['posts'] as num?)?.toInt() ?? 0,
    followedByMe: j['followedByMe'] == true,
    isMe: j['isMe'] == true,
    trackCode: j['trackCode'] as String?,
    followState: j['followState'] != null
        ? FollowState.parse(j['followState'])
        : (j['followedByMe'] == true
              ? FollowState.following
              : FollowState.none),
    bio: '${j['bio'] ?? ''}',
    isPrivate: j['isPrivate'] == true,
    canMessage: j['canMessage'] == true,
    postsHidden: j['postsHidden'] == true,
    recentPosts: [
      for (final p in (j['recentPosts'] as List? ?? const []))
        PostView.fromJson(Map<String, dynamic>.from(p as Map)),
    ],
  );
}

/// "now", "5m", "3h", "2d", or a date.
String ago(DateTime at, DateTime now) {
  final d = now.difference(at);
  if (d.inMinutes < 1) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  if (d.inDays < 7) return '${d.inDays}d';
  return '${at.day}/${at.month}/${at.year % 100}';
}

/// A readable exam name from a track code (tnpsc-group-4 -> TNPSC Group 4).
String trackName(String? code) {
  if (code == null || code.isEmpty) return '';
  return code
      .split('-')
      .map(
        (w) => w.length <= 5 && !RegExp(r'^\d').hasMatch(w) && w != 'group'
            ? w.toUpperCase()
            : '${w[0].toUpperCase()}${w.substring(1)}',
      )
      .join(' ');
}
