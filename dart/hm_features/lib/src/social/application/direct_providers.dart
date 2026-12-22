import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../feed/domain/feed_models.dart' show PersonView;
import '../../profile/application/profile_controller.dart' show meProvider;
import '../../shell/shell_chrome.dart' show badgesProvider;
import '../domain/direct_models.dart';
import '../domain/social_models.dart';

/// How often the one-to-one chat list refreshes while it is on screen. No sockets.
const directPollEvery = Duration(seconds: 60);

/// My one-to-one chats, refreshed every [directPollEvery] while something on screen watches it.
final directInboxProvider = StreamProvider.autoDispose<DirectInboxView>((ref) {
  final api = ref.watch(hmApiProvider);
  final out = StreamController<DirectInboxView>();
  Future<void> load() async {
    try {
      final v = DirectInboxView.fromJson(await api.directChats());
      if (!out.isClosed) out.add(v);
    } on Object catch (e, s) {
      if (!out.isClosed) out.addError(e, s);
    }
  }

  unawaited(load());
  final timer = Timer.periodic(directPollEvery, (_) => load());
  ref.onDispose(() {
    timer.cancel();
    out.close();
  });
  return out.stream;
});

/// Half-written messages, kept on this phone only (never sent to the server) for the "Drafts" filter. They are
/// forgotten when the app closes.
class ChatDrafts extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void set(String chatId, String text) {
    final t = text.trim();
    if (t.isEmpty) {
      clear(chatId);
    } else if (state[chatId] != t) {
      state = {...state, chatId: t};
    }
  }

  void clear(String chatId) {
    if (!state.containsKey(chatId)) return;
    state = {...state}..remove(chatId);
  }
}

final chatDraftsProvider = NotifierProvider<ChatDrafts, Map<String, String>>(
  ChatDrafts.new,
);

/// A chat was opened or read: refresh the list and the chat badge at once.
Future<void> refreshDirectUnread(WidgetRef ref) async {
  ref.invalidate(directInboxProvider);
  await ref.read(badgesProvider.notifier).refresh();
}

/// Bio and privacy switches. Each change saves at once; a failure keeps the old value and throws for the screen.
class MySocialController extends AsyncNotifier<SocialSettingsView> {
  @override
  Future<SocialSettingsView> build() async =>
      SocialSettingsView.fromJson(await ref.watch(hmApiProvider).mySocial());

  Future<void> _put({String? bio, bool? isPrivate, bool? allowDm}) async {
    final next = SocialSettingsView.fromJson(
      await ref
          .read(hmApiProvider)
          .putMySocial(
            bio: bio,
            isPrivate: isPrivate,
            allowDmFromAnyone: allowDm,
          ),
    );
    state = AsyncData(next);
  }

  Future<void> setPrivate(bool on) => _put(isPrivate: on);
  Future<void> setAllowDm(bool on) => _put(allowDm: on);
  Future<void> setBio(String bio) => _put(bio: bio);
}

final mySocialProvider =
    AsyncNotifierProvider<MySocialController, SocialSettingsView>(
      MySocialController.new,
    );

/// People waiting for me to accept their follow.
final followRequestsProvider = FutureProvider.autoDispose<List<FollowRowView>>((
  ref,
) async {
  final page = FollowPageView.fromJson(
    await ref.watch(hmApiProvider).followRequests(),
  );
  return page.items;
});

/// How many requests wait. 0 while loading or offline; never invented.
final followRequestCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(hmApiProvider).followRequestCount(),
);

/// Real accounts to follow, same exam first. Empty when there is no one to suggest.
final suggestedPeopleProvider = FutureProvider.autoDispose<List<PersonView>>((
  ref,
) async {
  final page = FollowPageView.fromJson(
    await ref.watch(hmApiProvider).suggestedPeople(),
  );
  return [for (final r in page.items) r.person];
});

/// The people I followed most recently, for "New message". Real follows only.
final recentlyFollowedProvider = FutureProvider.autoDispose<List<PersonView>>((
  ref,
) async {
  final me = await ref.watch(meProvider.future);
  final page = FollowPageView.fromJson(
    await ref.watch(hmApiProvider).listFollowing(me.id),
  );
  return [for (final r in page.items.take(10)) r.person];
});
