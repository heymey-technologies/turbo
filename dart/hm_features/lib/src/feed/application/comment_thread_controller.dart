import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../domain/feed_models.dart';

/// The replies of one top-level comment as the learner has opened them.
@immutable
class ReplyBlock {
  const ReplyBlock({
    this.items = const [],
    this.nextCursor,
    this.expanded = false,
    this.loading = false,
    this.failed = false,
    this.loaded = false,
  });

  final List<CommentView> items;
  final String? nextCursor;
  final bool expanded;
  final bool loading;

  /// The last load failed: the row shows "Try again" and the replies already shown stay.
  final bool failed;

  /// The first page has been fetched at least once.
  final bool loaded;

  bool get hasMore => nextCursor != null;

  ReplyBlock copyWith({
    List<CommentView>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? expanded,
    bool? loading,
    bool? failed,
    bool? loaded,
  }) => ReplyBlock(
    items: items ?? this.items,
    nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    expanded: expanded ?? this.expanded,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    loaded: loaded ?? this.loaded,
  );
}

@immutable
class CommentThreadState {
  const CommentThreadState({
    this.items = const [],
    this.nextCursor,
    this.loadingMore = false,
    this.moreFailed = false,
    this.blocks = const {},
  });

  /// Top-level comments, oldest first.
  final List<CommentView> items;
  final String? nextCursor;
  final bool loadingMore;
  final bool moreFailed;

  /// Opened replies by top-level comment id.
  final Map<String, ReplyBlock> blocks;

  bool get hasMore => nextCursor != null;

  /// The comment with this id, wherever it sits.
  CommentView? find(String id) {
    for (final c in items) {
      if (c.id == id) return c;
      for (final r in blocks[c.id]?.items ?? const <CommentView>[]) {
        if (r.id == id) return r;
      }
    }
    return null;
  }

  CommentThreadState copyWith({
    List<CommentView>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? loadingMore,
    bool? moreFailed,
    Map<String, ReplyBlock>? blocks,
  }) => CommentThreadState(
    items: items ?? this.items,
    nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
    blocks: blocks ?? this.blocks,
  );
}

List<CommentView> _commentsOf(Object? page) => [
  for (final c in ((page as Map?)?['items'] as List? ?? const []))
    CommentView.fromJson(Map<String, dynamic>.from(c as Map)),
];

String? _cursorOf(Object? page) => (page as Map?)?['nextCursor'] as String?;

/// The comments of one post: top-level comments paged, and replies opened inline and paged per thread. The first page
/// errors into the screen's retry view; later pages and replies fail quietly into a "Try again" row.
class CommentThreadController extends AsyncNotifier<CommentThreadState> {
  CommentThreadController(this.postId);

  final String postId;

  HmApi get _api => ref.read(hmApiProvider);

  @override
  Future<CommentThreadState> build() async {
    final page = await _api.comments(postId);
    return CommentThreadState(
      items: _commentsOf(page),
      nextCursor: _cursorOf(page),
    );
  }

  void _set(CommentThreadState Function(CommentThreadState s) f) {
    final cur = state.value;
    if (cur == null || !ref.mounted) return;
    state = AsyncData(f(cur));
  }

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || cur.loadingMore) return;
    state = AsyncData(cur.copyWith(loadingMore: true, moreFailed: false));
    try {
      final page = await _api.comments(postId, cursor: cur.nextCursor);
      _set(
        (s) => s.copyWith(
          items: [...s.items, ..._commentsOf(page)],
          nextCursor: _cursorOf(page),
          clearCursor: _cursorOf(page) == null,
          loadingMore: false,
        ),
      );
    } on Object {
      _set((s) => s.copyWith(loadingMore: false, moreFailed: true));
    }
  }

  ReplyBlock _block(CommentThreadState s, String rootId) =>
      s.blocks[rootId] ?? const ReplyBlock();

  CommentThreadState _withBlock(
    CommentThreadState s,
    String rootId,
    ReplyBlock b,
  ) => s.copyWith(blocks: {...s.blocks, rootId: b});

  /// "View N replies" and "Hide replies". The first open fetches the first page.
  Future<void> toggleReplies(String rootId) async {
    final cur = state.value;
    if (cur == null) return;
    final b = _block(cur, rootId);
    if (b.expanded) {
      _set(
        (s) =>
            _withBlock(s, rootId, _block(s, rootId).copyWith(expanded: false)),
      );
      return;
    }
    _set(
      (s) => _withBlock(s, rootId, _block(s, rootId).copyWith(expanded: true)),
    );
    if (!b.loaded) await _loadReplies(rootId, first: true);
  }

  /// "View more replies", or "Try again" after a failure.
  Future<void> loadMoreReplies(String rootId) =>
      _loadReplies(rootId, first: !_block(state.value!, rootId).loaded);

  Future<void> _loadReplies(String rootId, {required bool first}) async {
    final cur = state.value;
    if (cur == null) return;
    final b = _block(cur, rootId);
    if (b.loading) return;
    _set(
      (s) => _withBlock(
        s,
        rootId,
        _block(s, rootId).copyWith(loading: true, failed: false),
      ),
    );
    try {
      final page = await _api.replies(
        rootId,
        cursor: first ? null : b.nextCursor,
      );
      final more = _commentsOf(page);
      _set((s) {
        final now = _block(s, rootId);
        final have = {for (final r in now.items) r.id};
        return _withBlock(
          s,
          rootId,
          now.copyWith(
            items: [...now.items, ...more.where((r) => !have.contains(r.id))],
            nextCursor: _cursorOf(page),
            clearCursor: _cursorOf(page) == null,
            loading: false,
            loaded: true,
          ),
        );
      });
    } on Object {
      _set(
        (s) => _withBlock(
          s,
          rootId,
          _block(s, rootId).copyWith(loading: false, failed: true),
        ),
      );
    }
  }

  /// Opens the thread holding [commentId] (from an activity row). Returns false when the comment is gone.
  Future<bool> reveal(String commentId) async {
    var cur = state.value;
    if (cur == null) return false;
    if (cur.items.any((c) => c.id == commentId)) return true;
    // Replies are listed only under their top-level comment, so look through the threads, paging the top level a few
    // times when needed.
    final checked = <String>{};
    try {
      for (var round = 0; round < 6; round++) {
        cur = state.value;
        if (cur == null) return false;
        for (final top in cur.items) {
          if (top.replyCount == 0 || !checked.add(top.id)) continue;
          String? cursor;
          final found = <CommentView>[];
          String? next;
          var hit = false;
          for (var page = 0; page < 5; page++) {
            final json = await _api.replies(top.id, cursor: cursor);
            found.addAll(_commentsOf(json));
            next = _cursorOf(json);
            if (found.any((c) => c.id == commentId)) {
              hit = true;
              break;
            }
            if (next == null) break;
            cursor = next;
          }
          if (hit) {
            _set(
              (s) => _withBlock(
                s,
                top.id,
                ReplyBlock(
                  items: found,
                  nextCursor: next,
                  expanded: true,
                  loaded: true,
                ),
              ),
            );
            return state.value?.find(commentId) != null;
          }
        }
        cur = state.value;
        if (cur == null || !cur.hasMore) return false;
        await loadMore();
      }
      return false;
    } on Object {
      return false;
    }
  }

  /// Sends a comment, or a reply when [replyTo] is given (a reply to a reply attaches to the same thread). Throws when
  /// the server says no, so the screen keeps the typed text and shows the reason.
  Future<CommentView> send(String body, {CommentView? replyTo}) async {
    final json = replyTo == null
        ? await _api.addComment(postId, body)
        : await _api.addReply(replyTo.id, body);
    final c = CommentView.fromJson(Map<String, dynamic>.from(json));
    _set((s) {
      final rootId = c.parentCommentId;
      if (rootId == null) return s.copyWith(items: [...s.items, c]);
      final b = _block(s, rootId);
      final items = [
        for (final t in s.items)
          t.id == rootId ? t.copyWith(replyCount: t.replyCount + 1) : t,
      ];
      // A thread never opened will load from the server (with the new reply); an open one just gets it at the end.
      final next = b.loaded
          ? b.copyWith(items: [...b.items, c], expanded: true)
          : b.copyWith(expanded: true);
      return _withBlock(s.copyWith(items: items), rootId, next);
    });
    if (c.parentCommentId != null &&
        !_block(state.value!, c.parentCommentId!).loaded) {
      await _loadReplies(c.parentCommentId!, first: true);
    }
    return c;
  }

  CommentThreadState _mapComment(
    CommentThreadState s,
    String id,
    CommentView Function(CommentView) f,
  ) => s.copyWith(
    items: [for (final c in s.items) c.id == id ? f(c) : c],
    blocks: {
      for (final e in s.blocks.entries)
        e.key: e.value.copyWith(
          items: [for (final r in e.value.items) r.id == id ? f(r) : r],
        ),
    },
  );

  /// Heart or un-heart. The count changes at once; the server's count replaces it, and a failure puts it back.
  Future<void> setLike(CommentView c, bool on) async {
    CommentView apply(CommentView x) => x.copyWith(
      likedByMe: on,
      likeCount: (x.likeCount + (on ? 1 : -1)).clamp(0, 1 << 30),
    );
    _set((s) => _mapComment(s, c.id, apply));
    try {
      final r = await _api.likeComment(c.id, on);
      _set(
        (s) => _mapComment(
          s,
          c.id,
          (x) => x.copyWith(
            likedByMe: r['likedByMe'] == true,
            likeCount: (r['likeCount'] as num?)?.toInt() ?? x.likeCount,
          ),
        ),
      );
    } on Object {
      _set(
        (s) => _mapComment(
          s,
          c.id,
          (x) => x.copyWith(likedByMe: !on, likeCount: c.likeCount),
        ),
      );
      rethrow;
    }
  }

  /// Delete my comment, or any comment on my post. A top-level comment takes its replies with it.
  Future<void> remove(CommentView c) async {
    await _api.deleteComment(c.id);
    _set((s) {
      if (!c.isReply) {
        return s.copyWith(
          items: [
            for (final t in s.items)
              if (t.id != c.id) t,
          ],
          blocks: {...s.blocks}..remove(c.id),
        );
      }
      final rootId = c.parentCommentId!;
      final b = _block(s, rootId);
      return _withBlock(
        s.copyWith(
          items: [
            for (final t in s.items)
              t.id == rootId
                  ? t.copyWith(replyCount: (t.replyCount - 1).clamp(0, 1 << 30))
                  : t,
          ],
        ),
        rootId,
        b.copyWith(
          items: [
            for (final r in b.items)
              if (r.id != c.id) r,
          ],
        ),
      );
    });
  }
}

final commentThreadProvider = AsyncNotifierProvider.autoDispose
    .family<CommentThreadController, CommentThreadState, String>(
      CommentThreadController.new,
    );
