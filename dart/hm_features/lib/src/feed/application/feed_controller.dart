import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../common/ports.dart' show messageOf;
import '../domain/feed_models.dart';

enum FeedTab { forYou, mates }

@immutable
class FeedState {
  const FeedState({
    this.items = const [],
    this.cursor,
    this.loading = false,
    this.done = false,
    this.error,
    this.imageUploads = true,
  });

  final List<PostView> items;
  final String? cursor;
  final bool loading;
  final bool done;
  final Object? error;

  /// False when the server has photo posting switched off (no storage set up).
  final bool imageUploads;

  FeedState copyWith({
    List<PostView>? items,
    String? cursor,
    bool? loading,
    bool? done,
    Object? error,
    bool clearError = false,
  }) => FeedState(
    items: items ?? this.items,
    cursor: cursor ?? this.cursor,
    loading: loading ?? this.loading,
    done: done ?? this.done,
    error: clearError ? null : (error ?? this.error),
    imageUploads: imageUploads,
  );
}

/// An endless list for one tab: loads the next page as the learner scrolls; actions update the card at once.
class FeedController extends Notifier<FeedState> {
  FeedController(this.tab);

  final FeedTab tab;

  @override
  FeedState build() {
    Future.microtask(loadMore);
    return const FeedState(loading: true);
  }

  HmApi get _api => ref.read(hmApiProvider);

  Future<void> refresh() async {
    state = const FeedState(loading: true);
    await _load(null);
  }

  Future<void> loadMore() async {
    if (state.done || (state.loading && state.items.isNotEmpty)) return;
    state = state.copyWith(loading: true, clearError: true);
    await _load(state.cursor);
  }

  Future<void> _load(String? cursor) async {
    try {
      final page = await _api.feed(
        tab == FeedTab.forYou ? 'for_you' : 'mates',
        cursor: cursor,
      );
      if (!ref.mounted) return;
      final items = [
        for (final p in (page['items'] as List? ?? const []))
          PostView.fromJson(Map<String, dynamic>.from(p as Map)),
      ];
      final next = page['nextCursor'] as String?;
      state = FeedState(
        items: [
          ...(cursor == null ? const <PostView>[] : state.items),
          ...items,
        ],
        cursor: next,
        done: next == null,
        imageUploads: page['imageUploads'] != false,
      );
    } on Object catch (e) {
      if (ref.mounted) state = state.copyWith(loading: false, error: e);
    }
  }

  /// Puts a just-written post at the top.
  void prepend(PostView p) =>
      state = state.copyWith(items: [p, ...state.items]);

  void replace(PostView p) => state = state.copyWith(
    items: [
      for (final x in state.items)
        if (x.id == p.id)
          p
        else if (x.repostOf?.id == p.id)
          PostView(
            id: x.id,
            kind: x.kind,
            body: x.body,
            author: x.author,
            createdAt: x.createdAt,
            isMine: x.isMine,
            repostOf: p,
            impressions: x.impressions,
          )
        else
          x,
    ],
  );

  /// Drops my own repost cards of [originalId] after the learner undoes a repost.
  void removeRepostsOf(String originalId) => state = state.copyWith(
    items: [
      for (final x in state.items)
        if (!(x.isMine && x.repostOf?.id == originalId)) x,
    ],
  );

  void remove(String id) => state = state.copyWith(
    items: [
      for (final x in state.items)
        if (x.id != id) x,
    ],
  );
}

final feedControllerProvider =
    NotifierProvider.family<FeedController, FeedState, FeedTab>(
      FeedController.new,
    );

/// Post actions shared by every list. Optimistic: the card changes at once and settles on the server's answer.
class PostActions {
  PostActions(this.ref);
  final Ref ref;

  HmApi get _api => ref.read(hmApiProvider);

  void _everywhere(PostView p) {
    for (final t in FeedTab.values) {
      ref.read(feedControllerProvider(t).notifier).replace(p);
    }
  }

  /// A quick tap: like, or take back whatever reaction I gave.
  Future<String?> toggleLike(PostView post) =>
      react(post, post.target.myReaction == null ? Reaction.like : null);

  /// Set, change or (null) remove my reaction. The card changes at once; on failure it goes back and the
  /// returned message says why.
  Future<String?> react(PostView post, Reaction? next) async {
    final t = post.target;
    if (t.myReaction == next) return null;
    _everywhere(t.withReaction(next));
    try {
      _everywhere(PostView.fromJson(await _api.reactToPost(t.id, next?.wire)));
      return null;
    } on HmApiException catch (e) {
      _everywhere(t);
      return e.message;
    } on Object {
      _everywhere(t);
      return HmApiException.unknownMessage;
    }
  }

  Future<void> save(PostView post) async {
    final t = post.target;
    final on = !t.savedByMe;
    _everywhere(t.copyWith(savedByMe: on));
    try {
      _everywhere(PostView.fromJson(await _api.savePost(t.id, on)));
    } on Object {
      _everywhere(t);
    }
  }

  Future<String?> repost(PostView post) async {
    final t = post.target;
    if (t.repostedByMe) return _undoRepost(t);
    try {
      final r = PostView.fromJson(await _api.repost(t.id));
      _everywhere(
        t.copyWith(repostedByMe: true, repostCount: t.repostCount + 1),
      );
      ref.read(feedControllerProvider(FeedTab.mates).notifier).prepend(r);
      return 'Reposted to your mates.';
    } on HmApiException catch (e) {
      return e.message;
    }
  }

  /// The author changes the text. Returns an error message, or null when it worked.
  Future<String?> edit(PostView post, String body) async {
    try {
      _everywhere(PostView.fromJson(await _api.editPost(post.id, body)));
      return null;
    } on HmApiException catch (e) {
      return e.message;
    } on Object catch (e) {
      return messageOf(e);
    }
  }

  /// Spend Sparks on a boost. Returns a message to show either way.
  Future<String?> boost(PostView post) async {
    try {
      _everywhere(PostView.fromJson(await _api.boostPost(post.id)));
      ref.invalidate(boostOfferProvider);
      return 'Boosted. It will be seen by more learners of your exam for a while.';
    } on HmApiException catch (e) {
      return e.message;
    } on Object catch (e) {
      return messageOf(e);
    }
  }

  /// Tap Repost again to take it back: the repost leaves my mates' feed and the count goes down.
  Future<String?> _undoRepost(PostView t) async {
    _everywhere(
      t.copyWith(
        repostedByMe: false,
        repostCount: t.repostCount > 0 ? t.repostCount - 1 : 0,
      ),
    );
    try {
      PostView.fromJson(await _api.unrepost(t.id));
      for (final tab in FeedTab.values) {
        ref.read(feedControllerProvider(tab).notifier).removeRepostsOf(t.id);
      }
      return 'Repost removed.';
    } on Object catch (e) {
      _everywhere(t);
      return e is HmApiException
          ? e.message
          : 'Could not undo the repost. Try again.';
    }
  }

  Future<String?> delete(PostView post) async {
    try {
      await _api.deletePost(post.id);
      for (final t in FeedTab.values) {
        ref.read(feedControllerProvider(t).notifier).remove(post.id);
      }
      return 'Post deleted.';
    } on HmApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> report(String kind, String id, String reason) async {
    try {
      await _api.reportPost(targetKind: kind, targetId: id, reason: reason);
      return 'Thanks. A moderator will look at it.';
    } on HmApiException catch (e) {
      return e.message;
    }
  }
}

final postActionsProvider = Provider<PostActions>(PostActions.new);

final postProvider = FutureProvider.autoDispose.family<PostView, String>(
  (ref, id) async =>
      PostView.fromJson(await ref.watch(hmApiProvider).getPost(id)),
);

final publicProfileProvider = FutureProvider.autoDispose
    .family<ProfileView, String>(
      (ref, id) async => ProfileView.fromJson(
        await ref.watch(hmApiProvider).publicProfile(id),
      ),
    );

final savedPostsProvider = FutureProvider.autoDispose<List<PostView>>((
  ref,
) async {
  final page = await ref.watch(hmApiProvider).savedPosts();
  return [
    for (final p in (page['items'] as List? ?? const []))
      PostView.fromJson(Map<String, dynamic>.from(p as Map)),
  ];
});

/// Impressions (release 2.1): a post counts as seen once it has been on screen for a second. Ids are sent in small
/// batches, once per post per day from this phone (the server also dedupes per day). My own posts are never sent.
/// If the server refuses (an under-18 account, where no viewing data is kept), reporting stops for the session.
class PostViewReporter {
  PostViewReporter(this._send, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final Future<void> Function(List<String> ids) _send;
  final DateTime Function() _now;

  /// How long to collect before sending, and the most ids per call.
  static const flushAfter = Duration(seconds: 3);
  static const maxBatch = 30;

  final _sent = <String>{};
  final _queue = <String>[];
  String _day = '';
  Timer? _timer;
  bool _off = false;

  bool get stopped => _off;

  void seen(PostView post) {
    if (_off || post.isMine) return;
    final n = _now();
    final day = '${n.year}-${n.month}-${n.day}';
    if (day != _day) {
      _day = day;
      _sent.clear();
    }
    if (!_sent.add(post.id)) return;
    _queue.add(post.id);
    if (_queue.length >= maxBatch) {
      unawaited(flush());
    } else {
      _timer ??= Timer(flushAfter, () => unawaited(flush()));
    }
  }

  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    if (_queue.isEmpty || _off) return;
    final batch = _queue.take(maxBatch).toList();
    _queue.removeRange(0, batch.length);
    try {
      await _send(batch);
    } on HmApiException catch (e) {
      if (e.statusCode == 403) {
        _off = true;
        _queue.clear();
      } else {
        // Network or server trouble: allow these ids to be counted on a later view.
        _sent.removeAll(batch);
      }
    } on Object {
      _sent.removeAll(batch);
    }
    if (_queue.isNotEmpty) {
      _timer ??= Timer(flushAfter, () => unawaited(flush()));
    }
  }

  void dispose() {
    _timer?.cancel();
    unawaited(flush());
  }
}

final postViewReporterProvider = Provider<PostViewReporter>((ref) {
  final api = ref.watch(hmApiProvider);
  final r = PostViewReporter(api.recordPostViews);
  ref.onDispose(r.dispose);
  return r;
});

/// Search results for one tab.
@immutable
class SearchResults {
  const SearchResults({this.people = const [], this.posts = const []});
  final List<PersonView> people;
  final List<PostView> posts;

  static SearchResults fromJson(Map<String, dynamic> j) => SearchResults(
    people: [
      for (final p in (j['people'] as List? ?? const []))
        if (p is Map) PersonView.fromJson(Map<String, dynamic>.from(p)),
    ],
    posts: [
      for (final p in (j['posts'] as List? ?? const []))
        if (p is Map) PostView.fromJson(Map<String, dynamic>.from(p)),
    ],
  );
}

/// Whether Boost exists for this learner right now: on, its price, and their Sparks. Off means the menu hides Boost.
class BoostOfferView {
  const BoostOfferView({
    required this.enabled,
    required this.costSparks,
    required this.hours,
    required this.balance,
  });

  static const off = BoostOfferView(
    enabled: false,
    costSparks: 0,
    hours: 24,
    balance: 0,
  );

  factory BoostOfferView.fromJson(Map<String, dynamic> j) => BoostOfferView(
    enabled: j['enabled'] == true,
    costSparks: (j['costSparks'] as num?)?.toInt() ?? 0,
    hours: (j['hours'] as num?)?.toInt() ?? 24,
    balance: (j['balance'] as num?)?.toInt() ?? 0,
  );

  final bool enabled;
  final int costSparks;
  final int hours;
  final int balance;

  bool get affordable => balance >= costSparks;
}

/// Never throws: a server that cannot be reached means no Boost in the menu rather than an error.
final boostOfferProvider = FutureProvider.autoDispose<BoostOfferView>((
  ref,
) async {
  try {
    return BoostOfferView.fromJson(await ref.read(hmApiProvider).boostOffer());
  } on Object {
    return BoostOfferView.off;
  }
});
