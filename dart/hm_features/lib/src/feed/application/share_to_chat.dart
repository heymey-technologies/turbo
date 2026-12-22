import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../social/domain/direct_models.dart';
import '../../squad/application/chats_provider.dart';
import '../domain/feed_models.dart' show PersonView;

/// Something a learner can send into a chat: a post, a doubt or any other shareable object.
@immutable
class ShareObject {
  const ShareObject({
    required this.kind,
    required this.id,
    required this.title,
  });

  /// `post`, `doubt`, and so on.
  final String kind;
  final String id;

  /// A short line for the preview in the sheet (never the private body of anything).
  final String title;
}

@immutable
class ShareTarget {
  const ShareTarget({
    required this.id,
    required this.name,
    required this.isSquad,
    this.avatarKey,
    this.person,
  });

  final String id;
  final String name;
  final bool isSquad;
  final String? avatarKey;

  /// Set for one-to-one chats, so the sheet can open the thread after sending.
  final PersonView? person;
}

/// What the share sheet needs from chat; the sheet only knows this interface.
abstract interface class ShareToChatRepository {
  /// Squads and mates the learner can send to, most recent first.
  Future<List<ShareTarget>> targets();

  Future<void> send(ShareTarget target, ShareObject object, {String? note});
}

/// The real adapter over `POST /v1/chats/share`. Targets are my squads and my one-to-one chats.
class ApiChatShareRepository implements ShareToChatRepository {
  const ApiChatShareRepository(this._api);

  final HmApi _api;

  @override
  Future<List<ShareTarget>> targets() async {
    final out = <ShareTarget>[];
    Object? squadError;
    try {
      final squads = ChatInboxView.fromJson(await _api.squadChats());
      for (final s in squads.items) {
        out.add(ShareTarget(id: s.squadId, name: s.name, isSquad: true));
      }
    } on Object catch (e) {
      squadError = e;
    }
    try {
      final direct = DirectInboxView.fromJson(await _api.directChats());
      for (final d in direct.items) {
        out.add(
          ShareTarget(
            id: d.chatId,
            name: d.person.name,
            isSquad: false,
            avatarKey: d.person.avatarKey,
            person: d.person,
          ),
        );
      }
    } on Object {
      // Direct chats can be off for an account; the squads alone are still useful. Fail only if both failed.
      if (squadError != null) throw squadError;
    }
    return out;
  }

  @override
  Future<void> send(
    ShareTarget target,
    ShareObject object, {
    String? note,
  }) async {
    await _api.shareToChat(
      targetType: target.isSquad ? 'squad' : 'direct',
      targetId: target.id,
      objectType: object.kind,
      objectId: object.id,
      title: object.title.length > 80
          ? object.title.substring(0, 80)
          : object.title,
      note: note,
    );
  }
}

final shareToChatRepositoryProvider = Provider<ShareToChatRepository>(
  (ref) => ApiChatShareRepository(ref.watch(hmApiProvider)),
);

final shareTargetsProvider = FutureProvider.autoDispose<List<ShareTarget>>(
  (ref) => ref.watch(shareToChatRepositoryProvider).targets(),
);
