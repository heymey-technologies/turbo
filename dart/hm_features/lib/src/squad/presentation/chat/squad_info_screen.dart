import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/feedback.dart';
import '../../../common/ports.dart';
import '../../../tracks/application/tracks_provider.dart';
import '../join_requests_screen.dart';
import '../squads_screens.dart';
import 'chat_extras_screens.dart';
import 'squad_icons.dart';

/// Squad info, WhatsApp style: icon and description (admins edit), invite code, mute, members with admin badges and
/// admin tools, who is studying, and leave or delete.
class SquadInfoScreen extends ConsumerStatefulWidget {
  const SquadInfoScreen({
    super.key,
    required this.id,
    required this.onLeft,
    this.onOpenRankings,
  });

  final String id;
  final VoidCallback onLeft;
  final ValueChanged<String>? onOpenRankings;

  @override
  ConsumerState<SquadInfoScreen> createState() => _SquadInfoScreenState();
}

class _SquadInfoScreenState extends ConsumerState<SquadInfoScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    if (_busy) return;
    final toast = HmToast.of(context);
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(squadDetailProvider(widget.id));
      if (done != null) toast.success(done);
    } on Object catch (e) {
      toast.failure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeIcon(String current) async {
    final key = await pickSquadIcon(context, current: current);
    if (key == null || key == current) return;
    await _run(
      () => ref.read(hmApiProvider).updateSquadInfo(widget.id, iconKey: key),
      done: 'Group icon changed.',
    );
  }

  Future<void> _editDescription(String current) async {
    final controller = TextEditingController(text: current);
    final text = await showDialog<String>(
      context: context,
      builder: (c) => HmDialog(
        title: const Text('Squad description'),
        content: TextField(
          key: const Key('desc-input'),
          controller: controller,
          maxLength: 300,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'What is this squad about? No phone numbers or links.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('desc-save'),
            onPressed: () => Navigator.pop(c, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (text == null) return;
    await _run(
      () =>
          ref.read(hmApiProvider).updateSquadInfo(widget.id, description: text),
      done: 'Description saved.',
    );
  }

  Future<void> _confirm({
    required String title,
    required String body,
    required String action,
    required Key actionKey,
    required Future<void> Function() onYes,
    bool danger = false,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => HmDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: actionKey,
            style: danger
                ? FilledButton.styleFrom(backgroundColor: context.hm.error)
                : null,
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (ok == true) await onYes();
  }

  Future<void> _leave() => _confirm(
    title: 'Leave this squad?',
    body:
        'You can join again later if it has room. If you are the only admin, the member who has been here longest becomes admin.',
    action: 'Leave',
    actionKey: const Key('squad-leave-confirm'),
    onYes: () async {
      final toast = HmToast.of(context);
      try {
        await ref.read(hmApiProvider).leaveSquad(widget.id);
        ref.invalidate(mySquadsProvider);
        widget.onLeft();
      } on Object catch (e) {
        toast.failure(e);
      }
    },
  );

  Future<void> _deleteSquad() => _confirm(
    title: 'Delete this squad?',
    body:
        'This removes the squad, its messages and photos for everyone. It cannot be undone.',
    action: 'Delete squad',
    actionKey: const Key('squad-delete-confirm'),
    danger: true,
    onYes: () async {
      final toast = HmToast.of(context);
      try {
        await ref.read(hmApiProvider).deleteSquad(widget.id);
        ref.invalidate(mySquadsProvider);
        widget.onLeft();
      } on Object catch (e) {
        toast.failure(e);
      }
    },
  );

  Future<void> _addMembers(String myUserId, Set<String> existing) async {
    final toast = HmToast.of(context);
    final ids = await showHmSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (c) => _AddMembersSheet(
        api: ref.read(hmApiProvider),
        myUserId: myUserId,
        existing: existing,
      ),
    );
    if (ids == null || ids.isEmpty) return;
    await _run(() async {
      final r = await ref.read(hmApiProvider).addSquadMembers(widget.id, ids);
      final added = (r['added'] as List? ?? const []).length;
      final skipped = (r['skipped'] as List? ?? const []).length;
      toast.success(
        skipped == 0
            ? 'Added $added.'
            : 'Added $added. $skipped could not be added: they need to follow you back, or their squads are full.',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(squadDetailProvider(widget.id));
    return HmScreen(
      title: 'Squad info',
      body: detail.when(
        loading: () => const HmLoadingView(),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(squadDetailProvider(widget.id)),
        ),
        data: _content,
      ),
    );
  }

  Widget _content(Map<String, dynamic> d) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final s = (d['squad'] as Map).cast<String, dynamic>();
    final isAdmin = d['isAdmin'] == true;
    final members = [
      for (final m in (d['members'] as List? ?? const []))
        if (m is Map) m.cast<String, dynamic>(),
    ];
    final me = members.where((m) => m['isMe'] == true).firstOrNull;
    final amCaptain = me?['role'] == 'captain';
    final iconKey = '${s['iconKey'] ?? 'lamp'}';
    final studying = members.where((m) => m['studyingNow'] == true).length;
    final desc = '${s['description'] ?? ''}';

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(squadDetailProvider(widget.id)),
      child: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    SquadIconAvatar(iconKey: iconKey, size: 96),
                    if (isAdmin)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: IconButton.filled(
                          key: const Key('change-icon'),
                          tooltip: 'Change group icon',
                          onPressed: _busy ? null : () => _changeIcon(iconKey),
                          icon: const Icon(Icons.edit_rounded, size: 18),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: HmSpace.md),
                Text(
                  '${s['name']}',
                  textAlign: TextAlign.center,
                  style: text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  [
                    examName(s['examCode']),
                    if (s['district'] != null) '${s['district']}',
                    '${s['memberCount']}/${s['capacity']} members',
                    s['isOpen'] == true ? 'Anyone can join' : 'Invite only',
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: HmSpace.lg),
          HmCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Description', style: text.labelLarge),
                      const SizedBox(height: HmSpace.xs),
                      Text(
                        desc.isEmpty
                            ? (isAdmin
                                  ? 'Add a description so people know what this squad is for.'
                                  : 'No description yet.')
                            : desc,
                        style: text.bodyLarge?.copyWith(
                          color: desc.isEmpty ? p.textMuted : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isAdmin)
                  IconButton(
                    key: const Key('edit-description'),
                    tooltip: 'Edit description',
                    onPressed: _busy ? null : () => _editDescription(desc),
                    icon: const Icon(Icons.edit_outlined),
                  ),
              ],
            ),
          ),
          const SizedBox(height: HmSpace.md),
          HmCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Invite code', style: text.labelLarge),
                      SelectableText(
                        '${s['inviteCode'] ?? ''}',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('squad-copy-code'),
                  tooltip: 'Copy invite code',
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () {
                    unawaited(
                      Clipboard.setData(
                        ClipboardData(text: '${s['inviteCode'] ?? ''}'),
                      ),
                    );
                    HmToast.of(context).success('Invite code copied.');
                  },
                ),
                IconButton(
                  key: const Key('squad-share'),
                  tooltip: 'Share invite',
                  icon: const Icon(Icons.share_rounded),
                  onPressed: () => ref
                      .read(shareServiceProvider)
                      .shareText(
                        'Join my HeyMey squad "${s['name']}". Open HeyMey, go to Squads, tap the key icon and enter ${s['inviteCode']}.',
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: HmSpace.sm),
          SwitchListTile(
            key: const Key('squad-mute'),
            contentPadding: EdgeInsets.zero,
            value: d['muted'] == true,
            title: const Text('Mute notifications'),
            subtitle: const Text(
              'The chat stays in your list but stops adding to the unread badge.',
            ),
            onChanged: _busy
                ? null
                : (v) => _run(
                    () => ref.read(hmApiProvider).muteSquad(widget.id, v),
                  ),
          ),
          SwitchListTile(
            key: const Key('squad-privacy'),
            contentPadding: EdgeInsets.zero,
            value: d['myShowStudying'] == true,
            title: const Text('Show when I am studying'),
            subtitle: const Text(
              'Squad mates see "studying now" and your weekly hours. Turn off to keep them private.',
            ),
            onChanged: _busy
                ? null
                : (v) => _run(
                    () => ref.read(hmApiProvider).setSquadPrivacy(widget.id, v),
                  ),
          ),
          ListTile(
            key: const Key('open-starred'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star_outline_rounded),
            title: const Text('Starred messages'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const StarredMessagesScreen()),
            ),
          ),
          ListTile(
            key: const Key('open-chat-privacy'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lock_outline_rounded),
            title: const Text('Chat privacy'),
            subtitle: const Text('Last seen and read receipts'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const ChatPrivacyScreen()),
            ),
          ),
          if (widget.onOpenRankings != null)
            ListTile(
              key: const Key('squad-open-rankings'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.leaderboard_outlined),
              title: const Text('Study hours board'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => widget.onOpenRankings!(widget.id),
            ),
          const SizedBox(height: HmSpace.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${members.length} members${studying > 0 ? ' · $studying studying now' : ''}',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (isAdmin)
                TextButton.icon(
                  key: const Key('add-members'),
                  onPressed: _busy
                      ? null
                      : () => _addMembers('${me?['userId']}', {
                          for (final m in members) '${m['userId']}',
                        }),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Add'),
                ),
            ],
          ),
          if (isAdmin)
            ListTile(
              key: const Key('squad-join-requests'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.how_to_reg_outlined),
              title: const Text('Join requests'),
              subtitle: const Text('Accept or reject people who asked to join'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SquadJoinRequestsScreen(squadId: widget.id),
                ),
              ),
            ),
          for (final m in members)
            _memberTile(m, isAdmin: isAdmin, amCaptain: amCaptain),
          const SizedBox(height: HmSpace.lg),
          HmSecondaryButton(
            key: const Key('squad-leave'),
            label: 'Leave squad',
            icon: Icons.logout_rounded,
            onPressed: _busy ? null : _leave,
          ),
          if (isAdmin) ...[
            const SizedBox(height: HmSpace.sm),
            TextButton.icon(
              key: const Key('squad-delete'),
              style: TextButton.styleFrom(foregroundColor: p.error),
              onPressed: _busy ? null : _deleteSquad,
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Delete squad'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _memberTile(
    Map<String, dynamic> m, {
    required bool isAdmin,
    required bool amCaptain,
  }) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final role = '${m['role']}';
    final isMe = m['isMe'] == true;
    final memberAdmin = role == 'captain' || role == 'admin';
    final name = '${m['displayName']}';
    final canManage =
        isAdmin && !isMe && role != 'captain' && (role != 'admin' || amCaptain);
    final online = m['online'] == true;
    final lastSeen = DateTime.tryParse('${m['lastSeenAt'] ?? ''}')?.toLocal();
    final subtitle = m['studyingNow'] == true
        ? 'Studying ${m['studyingSubject'] ?? ''} now'
        : online
        ? 'Active now'
        : lastSeen != null
        ? 'Last seen ${_ago(lastSeen)}'
        : (m['weekFocusMinutes'] == null
              ? 'Keeps study time private'
              : 'This week: ${_hoursText(m['weekFocusMinutes'])}');
    return ListTile(
      key: Key('member-${m['userId']}'),
      contentPadding: EdgeInsets.zero,
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundColor: p.primary.withValues(alpha: 0.15),
            child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
          ),
          if (online || m['studyingNow'] == true)
            Positioned(
              right: 0,
              bottom: 0,
              child: Semantics(
                label: 'Active',
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: p.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.background, width: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              '$name${isMe ? ' (you)' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          if (memberAdmin) ...[
            const SizedBox(width: HmSpace.sm),
            Container(
              key: Key('admin-badge-${m['userId']}'),
              padding: const EdgeInsets.symmetric(
                horizontal: HmSpace.sm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: p.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(HmRadius.pill),
              ),
              child: Text(
                'Admin',
                style: text.labelSmall?.copyWith(
                  color: p.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(subtitle),
      trailing: canManage
          ? PopupMenuButton<String>(
              key: Key('manage-${m['userId']}'),
              tooltip: 'Manage $name',
              onSelected: (v) async {
                final api = ref.read(hmApiProvider);
                final id = '${m['userId']}';
                if (v == 'admin') {
                  await _run(
                    () => api.setSquadAdmin(widget.id, id, true),
                    done: '$name is now an admin.',
                  );
                }
                if (v == 'unadmin') {
                  await _run(
                    () => api.setSquadAdmin(widget.id, id, false),
                    done: '$name is no longer an admin.',
                  );
                }
                if (v == 'remove') {
                  await _confirm(
                    title: 'Remove $name?',
                    body:
                        '$name will leave the squad. They can join again with the invite code.',
                    action: 'Remove',
                    actionKey: const Key('remove-confirm'),
                    onYes: () => _run(
                      () => api.removeSquadMember(widget.id, id),
                      done: 'Removed $name.',
                    ),
                  );
                }
                if (v == 'nudge') {
                  await _run(
                    () => api.nudgeSquadMate(widget.id, id),
                    done: 'Nudge sent to $name.',
                  );
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: memberAdmin ? 'unadmin' : 'admin',
                  child: Text(memberAdmin ? 'Remove as admin' : 'Make admin'),
                ),
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove from squad'),
                ),
              ],
            )
          : (isMe || m['studyingNow'] == true
                ? null
                : IconButton(
                    key: Key('nudge-${m['userId']}'),
                    tooltip: 'Wake-up nudge',
                    icon: const Icon(Icons.alarm_add_rounded),
                    onPressed: () => _run(
                      () => ref
                          .read(hmApiProvider)
                          .nudgeSquadMate(widget.id, '${m['userId']}'),
                      done: 'Nudge sent to $name.',
                    ),
                  )),
    );
  }

  static String _hoursText(Object? minutes) {
    final m = (minutes as num?)?.toInt() ?? 0;
    final h = m ~/ 60;
    final r = m % 60;
    return h == 0 ? '${r}m' : (r == 0 ? '${h}h' : '${h}h ${r}m');
  }

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }
}

class _AddMembersSheet extends StatefulWidget {
  const _AddMembersSheet({
    required this.api,
    required this.myUserId,
    required this.existing,
  });

  final HmApi api;
  final String myUserId;
  final Set<String> existing;

  @override
  State<_AddMembersSheet> createState() => _AddMembersSheetState();
}

class _AddMembersSheetState extends State<_AddMembersSheet> {
  final _chosen = <String>{};
  List<Map<String, dynamic>>? _people;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final r = await widget.api.listFollowing(widget.myUserId);
      setState(
        () => _people = [
          for (final i in (r['items'] as List? ?? const []))
            if (i is Map && !widget.existing.contains('${i['id']}'))
              i.cast<String, dynamic>(),
        ],
      );
    } on Object catch (e) {
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _people;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(HmSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add people',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              'People you follow who follow you back. Others cannot be added; share the invite code instead.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.hm.textMuted),
            ),
            const SizedBox(height: HmSpace.sm),
            Flexible(
              child: _error != null
                  ? HmErrorView(message: messageOf(_error!), onRetry: _load)
                  : p == null
                  ? const SizedBox(height: 160, child: HmLoadingView())
                  : p.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(HmSpace.lg),
                      child: Text(
                        'Nobody to add yet. Follow people from the feed, and share the invite code in the meantime.',
                      ),
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final x in p)
                          CheckboxListTile(
                            key: Key('add-${x['id']}'),
                            value: _chosen.contains('${x['id']}'),
                            title: Text('${x['displayName']}'),
                            onChanged: (v) => setState(() {
                              if (v == true && _chosen.length < 10) {
                                _chosen.add('${x['id']}');
                              } else {
                                _chosen.remove('${x['id']}');
                              }
                            }),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: HmSpace.sm),
            HmPrimaryButton(
              key: const Key('add-confirm'),
              label: _chosen.isEmpty ? 'Pick people' : 'Add ${_chosen.length}',
              icon: Icons.person_add_alt_1_rounded,
              onPressed: _chosen.isEmpty
                  ? null
                  : () => Navigator.pop(context, _chosen.toList()),
            ),
          ],
        ),
      ),
    );
  }
}
