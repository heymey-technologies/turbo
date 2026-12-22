import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../feed/domain/feed_models.dart' show FollowState;
import '../presentation/follow_state_button.dart' show toggleFollow;

/// The one place that knows how the signed-in learner stands with each other person, keyed by user id. Search results,
/// suggested accounts, lists and profile pages all read it, so a tap on Follow in one place shows everywhere at once.
/// A server value (from a list or profile load) only fills ids the learner has not acted on this session.
class FollowStates extends Notifier<Map<String, FollowState>> {
  final _busy = <String>{};

  @override
  Map<String, FollowState> build() => const {};

  /// What to show for [userId]: the learner's own action this session, else what the server said.
  FollowState of(String userId, FollowState fromServer) =>
      state[userId] ?? fromServer;

  bool isBusy(String userId) => _busy.contains(userId);

  /// Follow or take back. Shows the answer straight away (Following, or Requested when the account is private is only
  /// known after the server answers, so the optimistic value is Following for a public tap and none for an undo) and
  /// rolls back when the request fails. Rethrows the failure for the caller to show.
  Future<FollowState> toggle(String userId, FollowState current) async {
    if (_busy.contains(userId)) return current;
    _busy.add(userId);
    final wasNone = current == FollowState.none;
    state = {
      ...state,
      userId: wasNone ? FollowState.following : FollowState.none,
    };
    try {
      final next = await toggleFollow(ref.read(hmApiProvider), userId, current);
      if (ref.mounted) state = {...state, userId: next};
      return next;
    } on Object {
      if (ref.mounted) state = {...state, userId: current};
      rethrow;
    } finally {
      _busy.remove(userId);
    }
  }
}

final followStatesProvider =
    NotifierProvider<FollowStates, Map<String, FollowState>>(FollowStates.new);
