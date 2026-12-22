// Chats (plan v2 §4 Social, r29): squad chats and one-to-one chats in one list, with a search box, the filters
// All, Unread, Drafts, Squads and People, a long-press action sheet on every row, and a New message button.
import 'dart:async' show unawaited;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../../social/application/direct_providers.dart';
import '../../social/domain/direct_models.dart';
import '../../social/presentation/direct_thread_screen.dart';
import '../../social/presentation/follow_requests_screen.dart';
import '../../social/presentation/new_message_screen.dart';
import '../../tracks/application/tracks_provider.dart';
import '../application/chats_provider.dart';
import 'chat/chat_extras_screens.dart';
import 'chat/squad_icons.dart';

/// "14:05" today, "Yesterday", or "3 Dec".
String chatTime(DateTime t, DateTime now) {
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }
  if (diff == 1) return 'Yesterday';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${t.day} ${months[t.month - 1]}';
}

enum ChatFilter {
  all('All'),
  unread('Unread'),
  drafts('Drafts'),
  squads('Squads'),
  people('People');

  const ChatFilter(this.label);
  final String label;
}

/// One row of the merged list: a squad chat or a chat with one person.
class ChatEntry {
  const ChatEntry.squad(ChatPreview this.squad) : direct = null;
  const ChatEntry.direct(DirectChatView this.direct) : squad = null;

  final ChatPreview? squad;
  final DirectChatView? direct;

  bool get isSquad => squad != null;
  String get id => isSquad ? squad!.squadId : direct!.chatId;
  String get name => isSquad ? squad!.name : direct!.person.name;
  int get unread => isSquad ? squad!.unread : direct!.unread;
  bool get muted => isSquad ? squad!.muted : direct!.muted;
  bool get hiddenPreview => isSquad ? squad!.lastHidden : direct!.lastHidden;
  DateTime? get at => isSquad ? squad!.lastAt : direct!.lastAt;
  String? get avatarKey => isSquad ? null : direct!.person.avatarKey;

  /// The text shown under the name (also what the search box matches besides the name).
  String get preview {
    if (isSquad) {
      final c = squad!;
      if (!c.hasMessages) return 'No messages yet. Say hello.';
      if (c.lastHidden) return 'Message removed by moderation';
      return '${c.lastMine ? 'You' : c.lastAuthor}: ${c.lastBody ?? ''}';
    }
    final c = direct!;
    if (c.lastAt == null) return 'No messages yet. Say hello.';
    if (c.lastHidden) return 'Message removed by moderation';
    return '${c.lastMine ? 'You: ' : ''}${c.lastBody ?? ''}';
  }
}

/// Squads and people together, newest first, then filtered and searched. Pure, so it is easy to test.
List<ChatEntry> filterChats({
  required List<ChatPreview> squads,
  required List<DirectChatView> people,
  required ChatFilter filter,
  required String query,
  required Map<String, String> drafts,
}) {
  final all =
      <ChatEntry>[
        for (final s in squads) ChatEntry.squad(s),
        for (final d in people) ChatEntry.direct(d),
      ]..sort(
        (a, b) =>
            (b.at?.millisecondsSinceEpoch ?? 0) -
            (a.at?.millisecondsSinceEpoch ?? 0),
      );
  final q = query.trim().toLowerCase();
  bool inFilter(ChatEntry e) => switch (filter) {
    ChatFilter.all => true,
    ChatFilter.unread => e.unread > 0,
    ChatFilter.drafts => !e.isSquad && drafts.containsKey(e.id),
    ChatFilter.squads => e.isSquad,
    ChatFilter.people => !e.isSquad,
  };
  bool matches(ChatEntry e) =>
      q.isEmpty ||
      e.name.toLowerCase().contains(q) ||
      e.preview.toLowerCase().contains(q);
  return [
    for (final e in all)
      if (inFilter(e) && matches(e)) e,
  ];
}

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({
    super.key,
    required this.onOpenSquad,
    required this.onFindSquads,
  });

  final ValueChanged<String> onOpenSquad;
  final VoidCallback onFindSquads;

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  final _search = TextEditingController();
  var _filter = ChatFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _refresh() {
    ref
      ..invalidate(chatInboxProvider)
      ..invalidate(directInboxProvider)
      ..invalidate(followRequestCountProvider);
  }

  Future<void> _openDirect(DirectChatView c) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DirectThreadScreen(chatId: c.chatId, person: c.person),
      ),
    );
    if (mounted) ref.invalidate(directInboxProvider);
  }

  /// WhatsApp-style sheet on a long press. People and groups get the same three rows: Mute or Unmute, Delete chat
  /// or Exit group, and Report.
  Future<void> _openActions(ChatEntry e) async {
    unawaited(HapticFeedback.mediumImpact());
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          key: Key('chat-actions-${e.id}'),
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                e.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            ),
            ListTile(
              key: const Key('chat-action-mute'),
              leading: Icon(
                e.muted
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
              ),
              title: Text(e.muted ? 'Unmute' : 'Mute'),
              onTap: () => Navigator.pop(sheet, 'mute'),
            ),
            ListTile(
              key: const Key('chat-action-delete'),
              leading: Icon(
                e.isSquad ? Icons.logout_rounded : Icons.delete_outline_rounded,
                color: Theme.of(sheet).colorScheme.error,
              ),
              title: Text(e.isSquad ? 'Exit group' : 'Delete chat'),
              onTap: () => Navigator.pop(sheet, 'delete'),
            ),
            ListTile(
              key: const Key('chat-action-report'),
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Report'),
              onTap: () => Navigator.pop(sheet, 'report'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (e.isSquad) {
      await _squadAction(e.squad!, action);
    } else {
      await _menu(e.direct!, action);
    }
  }

  Future<void> _squadAction(ChatPreview c, String action) async {
    final toast = HmToast.of(context);
    final api = ref.read(hmApiProvider);
    switch (action) {
      case 'mute':
        try {
          await api.muteSquad(c.squadId, !c.muted);
          ref.invalidate(chatInboxProvider);
          toast.success(c.muted ? 'Group unmuted.' : 'Group muted.');
        } on Object catch (e) {
          toast.show(messageOf(e), kind: HmToastKind.error);
        }
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: Text('Exit ${c.name}?'),
            content: const Text(
              'You will stop getting its messages. You can join again with the invite code.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: const Text('Stay'),
              ),
              TextButton(
                key: const Key('exit-group-confirm'),
                onPressed: () => Navigator.pop(d, true),
                child: const Text('Exit group'),
              ),
            ],
          ),
        );
        if (ok != true || !mounted) return;
        try {
          await api.leaveSquad(c.squadId);
          ref.invalidate(chatInboxProvider);
          toast.success('You left the group.');
        } on Object catch (e) {
          toast.show(messageOf(e), kind: HmToastKind.error);
        }
      case 'report':
        toast.show(
          'Open the group and long-press a message to report it.',
          kind: HmToastKind.info,
        );
    }
  }

  Future<void> _menu(DirectChatView c, String action) async {
    final toast = HmToast.of(context);
    final api = ref.read(hmApiProvider);
    switch (action) {
      case 'mute':
        try {
          await api.updateDirectChat(c.chatId, muted: !c.muted);
          ref.invalidate(directInboxProvider);
          toast.success(c.muted ? 'Chat unmuted.' : 'Chat muted.');
        } on Object catch (e) {
          toast.show(messageOf(e), kind: HmToastKind.error);
        }
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: Text('Delete chat with ${c.person.name}?'),
            content: const Text(
              'It is cleared for you only. The other person keeps their copy.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: const Text('Keep'),
              ),
              TextButton(
                key: const Key('delete-chat-confirm'),
                onPressed: () => Navigator.pop(d, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (ok != true || !mounted) return;
        try {
          await api.deleteDirectChat(c.chatId);
          ref.read(chatDraftsProvider.notifier).clear(c.chatId);
          await refreshDirectUnread(ref);
          toast.success('Chat deleted.');
        } on Object catch (e) {
          toast.show(messageOf(e), kind: HmToastKind.error);
        }
      case 'report':
        if (c.lastId == null || c.lastMine || c.lastHidden) {
          toast.show(
            'Open the chat and long-press a message from them to report it.',
            kind: HmToastKind.info,
          );
          return;
        }
        await reportDirectMessageFlow(context, ref, c.lastId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final squads = ref.watch(chatInboxProvider);
    final people = ref.watch(directInboxProvider);
    final drafts = ref.watch(chatDraftsProvider);
    final requests = ref.watch(followRequestCountProvider).value ?? 0;

    final loading =
        (squads.isLoading && !squads.hasValue) ||
        (people.isLoading && !people.hasValue);
    final squadsFailed = squads.hasError && !squads.hasValue;
    final peopleFailed = people.hasError && !people.hasValue;

    return HmScreen(
      title: 'Chats',
      actions: [
        PopupMenuButton<String>(
          key: const Key('chats-menu'),
          tooltip: 'More',
          onSelected: (v) => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => v == 'starred'
                  ? const StarredMessagesScreen()
                  : const ChatPrivacyScreen(),
            ),
          ),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'starred', child: Text('Starred messages')),
            PopupMenuItem(value: 'privacy', child: Text('Chat privacy')),
          ],
        ),
        IconButton(
          key: const Key('chats-find'),
          tooltip: 'Find squads',
          icon: const Icon(Icons.group_add_outlined),
          onPressed: widget.onFindSquads,
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('chats-new-message'),
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NewMessageScreen()),
          );
          if (mounted) _refresh();
        },
        icon: const Icon(Icons.edit_outlined),
        label: const Text('New message'),
      ),
      body: loading
          ? const HmSkeletonList(label: 'Loading your chats')
          : squadsFailed && peopleFailed
          ? HmFailureView(error: squads.error!, onRetry: _refresh)
          : _content(
              squads.value?.items ?? const [],
              people.value?.items ?? const [],
              drafts,
              requests,
              partialFailure: squadsFailed
                  ? (what: 'Squad chats', error: squads.error!)
                  : peopleFailed
                  ? (what: 'People chats', error: people.error!)
                  : null,
            ),
    );
  }

  Widget _content(
    List<ChatPreview> squads,
    List<DirectChatView> people,
    Map<String, String> drafts,
    int requests, {
    required ({String what, Object error})? partialFailure,
  }) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final rows = filterChats(
      squads: squads,
      people: people,
      filter: _filter,
      query: _search.text,
      drafts: drafts,
    );
    final nothingAtAll = squads.isEmpty && people.isEmpty;
    final now = DateTime.now();
    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: ListView(
        key: const Key('chats-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HmSpace.lg,
              HmSpace.sm,
              HmSpace.lg,
              HmSpace.xs,
            ),
            child: TextField(
              key: const Key('chats-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search chats',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
            child: Row(
              children: [
                for (final f in ChatFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: HmSpace.sm),
                    child: ChoiceChip(
                      key: Key('chats-filter-${f.name}'),
                      label: Text(f.label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          if (partialFailure != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HmSpace.lg,
                HmSpace.sm,
                HmSpace.lg,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${partialFailure.what} could not load',
                          key: const Key('chats-partial-title'),
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          failureOf(partialFailure.error).message,
                          key: const Key('chats-partial-reason'),
                          style: text.bodySmall?.copyWith(color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('chats-retry'),
                    onPressed: _refresh,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          if (requests > 0)
            ListTile(
              key: const Key('chats-follow-requests'),
              leading: CircleAvatar(
                backgroundColor: p.surface3,
                child: Icon(
                  Icons.person_add_alt_1_rounded,
                  color: p.primaryText,
                ),
              ),
              title: const Text('Follow requests'),
              subtitle: Text(
                requests == 1
                    ? '1 person is waiting'
                    : '$requests people are waiting',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FollowRequestsScreen(),
                  ),
                );
                if (mounted) _refresh();
              },
            ),
          if (rows.isEmpty)
            _empty(nothingAtAll)
          else
            for (final e in rows) ...[
              _row(e, now, drafts),
              const Divider(height: 1, indent: 76),
            ],
        ],
      ),
    );
  }

  Widget _empty(bool nothingAtAll) {
    if (nothingAtAll) {
      return Padding(
        padding: const EdgeInsets.only(top: HmSpace.xl),
        child: HmEmptyView(
          art: HmArtName.mascotWave,
          title: 'No chats yet',
          message:
              'Join a squad to chat with people preparing for the same exam, or send a message to someone you follow.',
          actionLabel: 'Find squads',
          onAction: widget.onFindSquads,
        ),
      );
    }
    final searching = _search.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.xl),
      child: HmEmptyView(
        key: const Key('chats-filter-empty'),
        title: searching
            ? 'No chats match'
            : switch (_filter) {
                ChatFilter.unread => 'Nothing unread',
                ChatFilter.drafts => 'No drafts',
                ChatFilter.squads => 'No squad chats',
                ChatFilter.people => 'No messages with people yet',
                ChatFilter.all => 'No chats',
              },
        message: searching
            ? 'Try another name or word.'
            : switch (_filter) {
                ChatFilter.unread => 'You are all caught up.',
                ChatFilter.drafts =>
                  'A message you start and do not send waits here until you close the app.',
                ChatFilter.squads => 'Join a squad to chat with your group.',
                ChatFilter.people =>
                  'Use New message to write to someone you follow.',
                ChatFilter.all => 'Nothing to show.',
              },
      ),
    );
  }

  Widget _row(ChatEntry e, DateTime now, Map<String, String> drafts) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final unread = e.unread > 0 && !e.muted;
    final draft = e.isSquad ? null : drafts[e.id];
    return ListTile(
      key: Key('chat-${e.id}'),
      onLongPress: () => _openActions(e),
      onTap: () =>
          e.isSquad ? widget.onOpenSquad(e.id) : _openDirect(e.direct!),
      leading: e.isSquad
          ? SquadIconAvatar(iconKey: e.squad!.iconKey, size: 48)
          : HmAvatar(
              avatarKey: e.avatarKey,
              name: e.name,
              size: 48,
              ring: false,
            ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              e.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium?.copyWith(
                fontWeight: unread ? FontWeight.w900 : FontWeight.w600,
              ),
            ),
          ),
          if (e.muted)
            Padding(
              padding: const EdgeInsets.only(left: HmSpace.xs),
              child: Icon(
                Icons.notifications_off_outlined,
                size: 16,
                color: p.textMuted,
                semanticLabel: 'Muted',
              ),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (draft != null)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Draft: ',
                    style: TextStyle(
                      color: p.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: draft),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium,
            )
          else
            Text(
              e.preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(
                color: unread ? null : p.textMuted,
                fontStyle: e.hiddenPreview ? FontStyle.italic : null,
              ),
            ),
          if (e.isSquad)
            Text(
              examName(e.squad!.examCode),
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (e.at != null)
                Text(
                  chatTime(e.at!, now),
                  style: text.bodySmall?.copyWith(
                    color: unread ? p.primary : p.textMuted,
                  ),
                ),
              const SizedBox(height: HmSpace.xs),
              if (e.unread > 0)
                Badge(
                  key: Key('chat-unread-${e.id}'),
                  label: Text(e.unread > 99 ? '99+' : '${e.unread}'),
                  backgroundColor: e.muted ? p.textMuted : p.primary,
                  textColor: p.onPrimary,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
