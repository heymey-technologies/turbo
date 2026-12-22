import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../domain/social_models.dart';

/// Which list: [kind] of [userId].
@immutable
class FollowListKey {
  const FollowListKey(this.userId, this.kind);

  final String userId;
  final FollowKind kind;

  @override
  bool operator ==(Object other) =>
      other is FollowListKey && other.userId == userId && other.kind == kind;

  @override
  int get hashCode => Object.hash(userId, kind);
}

@immutable
class FollowListState {
  const FollowListState({
    this.items = const [],
    this.nextCursor,
    this.loadingMore = false,
    this.moreFailed = false,
  });

  final List<FollowRowView> items;
  final String? nextCursor;
  final bool loadingMore;

  /// The last "load more" failed: the list shows a retry row instead of spinning.
  final bool moreFailed;

  bool get hasMore => nextCursor != null;

  FollowListState copyWith({
    List<FollowRowView>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? loadingMore,
    bool? moreFailed,
  }) => FollowListState(
    items: items ?? this.items,
    nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
  );
}

/// A followers or following list, 20 at a time. The first page errors into the screen's retry view; later pages fail
/// quietly into a "Try again" row so the people already loaded stay on screen.
class FollowListController extends AsyncNotifier<FollowListState> {
  FollowListController(this.key);

  final FollowListKey key;

  Future<FollowPageView> _page(String? cursor) async {
    final api = ref.read(hmApiProvider);
    final json = key.kind == FollowKind.followers
        ? await api.listFollowers(key.userId, cursor: cursor)
        : await api.listFollowing(key.userId, cursor: cursor);
    return FollowPageView.fromJson(json);
  }

  @override
  Future<FollowListState> build() async {
    final page = await _page(null);
    return FollowListState(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || cur.loadingMore) return;
    state = AsyncData(cur.copyWith(loadingMore: true, moreFailed: false));
    try {
      final page = await _page(cur.nextCursor);
      if (!ref.mounted) return;
      state = AsyncData(
        FollowListState(
          items: [...cur.items, ...page.items],
          nextCursor: page.nextCursor,
        ),
      );
    } on Object {
      if (ref.mounted) {
        state = AsyncData(cur.copyWith(loadingMore: false, moreFailed: true));
      }
    }
  }

  /// Follow or unfollow [personId] from the list. The button changes at once; if the server says no, it changes back
  /// and the error is thrown for the screen to show.
  Future<void> setFollowing(String personId, bool on) async {
    void set(bool value) {
      final cur = state.value;
      if (cur == null || !ref.mounted) return;
      state = AsyncData(
        cur.copyWith(
          items: [
            for (final r in cur.items)
              r.person.id == personId ? r.withFollowing(value) : r,
          ],
        ),
      );
    }

    set(on);
    try {
      await ref.read(hmApiProvider).follow(personId, on);
    } on Object {
      set(!on);
      rethrow;
    }
  }
}

final followListProvider = AsyncNotifierProvider.autoDispose
    .family<FollowListController, FollowListState, FollowListKey>(
      FollowListController.new,
    );
