import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/feedback.dart';
import '../../../common/ports.dart';
import '../../application/chat_models.dart';
import 'message_bubble.dart';

final starredMessagesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
      (ref) => ref.watch(hmApiProvider).starredChatMessages(),
    );

/// Every message I starred, across my squads, newest first.
class StarredMessagesScreen extends ConsumerWidget {
  const StarredMessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final starred = ref.watch(starredMessagesProvider);
    return HmScreen(
      title: 'Starred messages',
      body: starred.when(
        loading: () => const HmLoadingView(),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(starredMessagesProvider),
        ),
        data: (rows) => rows.isEmpty
            ? const HmEmptyView(
                title: 'Nothing starred yet',
                message:
                    'Long-press a message in a squad chat and tap the star to keep it here.',
              )
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(starredMessagesProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(HmSpace.lg),
                  itemCount: rows.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: HmSpace.sm),
                  itemBuilder: (_, i) {
                    final r = rows[i];
                    final m = ChatMsg.fromJson(
                      (r['message'] as Map).cast<String, dynamic>(),
                    );
                    return HmCard(
                      key: Key('starred-${m.id}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${m.mine ? 'You' : m.displayName} in ${r['squadName']}',
                            style: text.labelMedium?.copyWith(
                              color: p.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: HmSpace.xs),
                          if (m.kind == 'share' && m.share != null)
                            ChatShareCard(share: m.share!)
                          else
                            Text(m.preview, style: text.bodyLarge),
                          const SizedBox(height: HmSpace.xs),
                          Row(
                            children: [
                              Text(
                                '${messageDay(m.createdAt, DateTime.now())}, ${messageClock(m.createdAt)}',
                                style: text.labelSmall?.copyWith(
                                  color: p.textMuted,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                key: Key('unstar-${m.id}'),
                                tooltip: 'Remove star',
                                icon: Icon(Icons.star_rounded, color: p.gold),
                                onPressed: () async {
                                  final toast = HmToast.of(context);
                                  try {
                                    await ref
                                        .read(hmApiProvider)
                                        .starSquadMessage(m.id, false);
                                    ref.invalidate(starredMessagesProvider);
                                  } on Object catch (e) {
                                    toast.failure(e);
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}

/// Who has got and who has seen one of my messages.
class MessageInfoScreen extends ConsumerWidget {
  const MessageInfoScreen({super.key, required this.message});

  final ChatMsg message;

  static final _provider = FutureProvider.autoDispose
      .family<Map<String, dynamic>, String>(
        (ref, id) => ref.watch(hmApiProvider).squadMessageInfo(id),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final info = ref.watch(_provider(message.id));
    return HmScreen(
      title: 'Message info',
      body: info.when(
        loading: () => const HmLoadingView(),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(_provider(message.id)),
        ),
        data: (i) {
          List<Map<String, dynamic>> list(String k) => [
            for (final x in (i[k] as List? ?? const []))
              if (x is Map) x.cast<String, dynamic>(),
          ];
          final seen = list('seen');
          final delivered = list('delivered');
          final waiting = list('waiting');
          Widget section(
            String title,
            IconData icon,
            Color color,
            List<Map<String, dynamic>> rows,
          ) {
            if (rows.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: HmSpace.lg,
                    bottom: HmSpace.xs,
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: 18, color: color),
                      const SizedBox(width: HmSpace.sm),
                      Text(
                        title,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final r in rows)
                  ListTile(
                    key: Key('info-${r['userId']}'),
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: p.primary.withValues(alpha: 0.15),
                      child: Text(
                        '${r['displayName']}'.isEmpty
                            ? '?'
                            : '${r['displayName']}'[0].toUpperCase(),
                      ),
                    ),
                    title: Text('${r['displayName']}'),
                  ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(HmSpace.lg),
            children: [
              HmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(message.preview, style: text.bodyLarge),
                    const SizedBox(height: HmSpace.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          messageClock(message.createdAt),
                          style: text.labelSmall?.copyWith(color: p.textMuted),
                        ),
                        const SizedBox(width: 4),
                        ChatTicks(
                          tick: switch (i['tick']) {
                            'seen' => ChatTick.seen,
                            'delivered' => ChatTick.delivered,
                            _ => ChatTick.sent,
                          },
                          pending: false,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (i['receiptsOn'] != true)
                Padding(
                  padding: const EdgeInsets.only(top: HmSpace.md),
                  child: Text(
                    'Your read receipts are off, so you do not see who has read this. You can turn them on in Chat privacy.',
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ),
              section('Read by', Icons.done_all_rounded, p.gold, seen),
              section(
                'Delivered to',
                Icons.done_all_rounded,
                p.textMuted,
                delivered,
              ),
              section(
                'Not delivered yet',
                Icons.done_rounded,
                p.textMuted,
                waiting,
              ),
              if (seen.isEmpty && delivered.isEmpty && waiting.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: HmSpace.lg),
                  child: Text(
                    'Nobody else was in this squad when you sent it.',
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Pick up to 5 of my squads and chats to forward messages to.
Future<List<Map<String, String>>?> pickForwardTargets(
  BuildContext context,
  WidgetRef ref,
) {
  final api = ref.read(hmApiProvider);
  return showHmSheet<List<Map<String, String>>>(
    context: context,
    isScrollControlled: true,
    builder: (c) => _ForwardSheet(api: api),
  );
}

Future<void> showForwardSheet(
  BuildContext context,
  WidgetRef ref, {
  required List<String> messageIds,
}) async {
  final api = ref.read(hmApiProvider);
  final toast = HmToast.of(context);
  final picked = await pickForwardTargets(context, ref);
  if (picked == null || picked.isEmpty) return;
  try {
    final r = await api.forwardChatMessages(messageIds, picked);
    final sent = (r['sent'] as num?)?.toInt() ?? 0;
    toast.success(sent == 0 ? 'Nothing could be forwarded.' : 'Forwarded.');
  } on Object catch (e) {
    toast.failure(e);
  }
}

class _ForwardSheet extends StatefulWidget {
  const _ForwardSheet({required this.api});
  final HmApi api;

  @override
  State<_ForwardSheet> createState() => _ForwardSheetState();
}

class _ForwardSheetState extends State<_ForwardSheet> {
  final _chosen = <String, Map<String, String>>{};
  List<(String, String, Map<String, String>)>? _targets;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final squads = await widget.api.mySquads();
      // Direct chats are for adults only; an under-18 account simply has none to show.
      final directs = await widget.api
          .directChats()
          .then<List<Map<String, dynamic>>>(
            (r) => [
              for (final i in (r['items'] as List? ?? const []))
                if (i is Map) i.cast<String, dynamic>(),
            ],
          )
          .catchError((Object _) => <Map<String, dynamic>>[]);
      setState(
        () => _targets = [
          for (final s in squads)
            (
              'squad:${s['id']}',
              '${s['name']}',
              {'targetType': 'squad', 'targetId': '${s['id']}'},
            ),
          for (final d in directs)
            (
              'direct:${d['chatId']}',
              '${(d['person'] as Map?)?['displayName'] ?? 'Chat'}',
              {'targetType': 'direct', 'targetId': '${d['chatId']}'},
            ),
        ],
      );
    } on Object catch (e) {
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _targets;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(HmSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Forward to',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: HmSpace.sm),
            Flexible(
              child: _error != null
                  ? HmErrorView(message: messageOf(_error!), onRetry: _load)
                  : t == null
                  ? const SizedBox(height: 160, child: HmLoadingView())
                  : t.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(HmSpace.lg),
                      child: Text('You have no other chats to forward to yet.'),
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final e in t)
                          CheckboxListTile(
                            key: Key('fwd-${e.$1}'),
                            value: _chosen.containsKey(e.$1),
                            title: Text(e.$2),
                            onChanged: (v) => setState(() {
                              if (v == true && _chosen.length < 5) {
                                _chosen[e.$1] = e.$3;
                              } else {
                                _chosen.remove(e.$1);
                              }
                            }),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: HmSpace.sm),
            HmPrimaryButton(
              key: const Key('fwd-send'),
              label: _chosen.isEmpty
                  ? 'Pick a chat'
                  : 'Forward to ${_chosen.length}',
              icon: Icons.send_rounded,
              onPressed: _chosen.isEmpty
                  ? null
                  : () => Navigator.pop(context, _chosen.values.toList()),
            ),
          ],
        ),
      ),
    );
  }
}

/// Last seen and read receipts.
class ChatPrivacyScreen extends ConsumerStatefulWidget {
  const ChatPrivacyScreen({super.key});

  @override
  ConsumerState<ChatPrivacyScreen> createState() => _ChatPrivacyScreenState();
}

class _ChatPrivacyScreenState extends ConsumerState<ChatPrivacyScreen> {
  Map<String, dynamic>? _s;
  Object? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final s = await ref.read(hmApiProvider).chatPrivacy();
      if (mounted) setState(() => _s = s);
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _save({String? visibility, bool? receipts}) async {
    final toast = HmToast.of(context);
    setState(() => _saving = true);
    try {
      final s = await ref
          .read(hmApiProvider)
          .setChatPrivacy(
            lastSeenVisibility: visibility,
            readReceipts: receipts,
          );
      if (mounted) setState(() => _s = s);
    } on Object catch (e) {
      toast.failure(e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final s = _s;
    return HmScreen(
      title: 'Chat privacy',
      body: _error != null && s == null
          ? HmErrorView(message: messageOf(_error!), onRetry: _load)
          : s == null
          ? const HmLoadingView()
          : ListView(
              padding: const EdgeInsets.all(HmSpace.lg),
              children: [
                Text(
                  'Last seen and active',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  'Who can see when you were last active. If you choose Nobody, you will not see anyone else\'s last seen either.',
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
                const SizedBox(height: HmSpace.sm),
                RadioGroup<String>(
                  groupValue: '${s['lastSeenVisibility']}',
                  onChanged: (v) {
                    if (v != null && !_saving) unawaited(_save(visibility: v));
                  },
                  child: Column(
                    children: [
                      for (final o in const [
                        (
                          'everyone',
                          'Everyone',
                          'Anyone in your squads or chats.',
                        ),
                        (
                          'contacts',
                          'My contacts',
                          'People who follow you and whom you follow.',
                        ),
                        (
                          'nobody',
                          'Nobody',
                          'No one sees your last seen or active dot.',
                        ),
                      ])
                        RadioListTile<String>(
                          key: Key('seen-${o.$1}'),
                          contentPadding: EdgeInsets.zero,
                          value: o.$1,
                          title: Text(o.$2),
                          subtitle: Text(o.$3),
                        ),
                    ],
                  ),
                ),
                const Divider(height: HmSpace.xl),
                SwitchListTile(
                  key: const Key('read-receipts'),
                  contentPadding: EdgeInsets.zero,
                  value: s['readReceipts'] == true,
                  title: const Text('Read receipts'),
                  subtitle: const Text(
                    'When this is off, you do not send "seen" ticks and you do not see them on your own messages.',
                  ),
                  onChanged: _saving ? null : (v) => _save(receipts: v),
                ),
                const SizedBox(height: HmSpace.md),
                Text(
                  'Accounts under 18 never show last seen.',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
    );
  }
}
