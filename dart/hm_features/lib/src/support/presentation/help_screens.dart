// Help (BOLT-0132): ask the HeyMey team for help, follow replies, and see or appeal any warning or limit.
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../../exam_hall/domain/exam_hall_models.dart' show formatIst;
import 'help_photos.dart';

const helpCategories = {
  'account': ('Sign-in or account', Icons.person_outline_rounded),
  'content_mistake': (
    'A mistake in a question or lesson',
    Icons.edit_note_rounded,
  ),
  'technical': ('Something is not working', Icons.build_circle_outlined),
  'billing': ('Payment or purchase', Icons.receipt_long_outlined),
  'other': ('Something else', Icons.chat_bubble_outline_rounded),
};

const helpStatusLabels = {
  'waiting_on_us': 'We are on it',
  'waiting_on_user': 'We replied',
  'solved': 'Solved',
};

final myTicketsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final r = await ref.watch(hmApiProvider).myTickets();
      return [
        for (final t in (r['items'] as List? ?? const []))
          if (t is Map) t.cast<String, dynamic>(),
      ];
    });

final myTicketProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).myTicket(id),
    );

final mySanctionsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final r = await ref.watch(hmApiProvider).mySanctions();
      return [
        for (final s in (r['items'] as List? ?? const []))
          if (s is Map) s.cast<String, dynamic>(),
      ];
    });

String _when(Object? iso) {
  final t = DateTime.tryParse('$iso');
  return t == null ? '' : formatIst(t);
}

/// Help home: Mey, a "New request" button, and my requests with their status.
class HelpScreen extends ConsumerWidget {
  const HelpScreen({
    super.key,
    required this.onOpenTicket,
    required this.onNewTicket,
    this.onOpenLimits,
  });

  final ValueChanged<String> onOpenTicket;
  final VoidCallback onNewTicket;
  final VoidCallback? onOpenLimits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(myTicketsProvider);
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Help',
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myTicketsProvider),
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            const HmMeySays(
              text:
                  'Tell us what happened. A person from the HeyMey team reads every request and replies here.',
              pose: HmPic.meyWave,
            ),
            const SizedBox(height: HmSpace.lg),
            HmPrimaryButton(
              key: const Key('help-new'),
              label: 'Ask for help',
              icon: Icons.add_comment_outlined,
              onPressed: onNewTicket,
            ),
            if (onOpenLimits != null) ...[
              const SizedBox(height: HmSpace.sm),
              HmSecondaryButton(
                key: const Key('help-limits'),
                label: 'Warnings and appeals',
                icon: Icons.shield_outlined,
                onPressed: onOpenLimits,
              ),
            ],
            const SizedBox(height: HmSpace.lg),
            const HmSectionTitle('My requests'),
            tickets.when(
              loading: () =>
                  const HmSkeletonList(label: 'Loading your requests'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(myTicketsProvider),
              ),
              data: (list) => list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(HmSpace.lg),
                      child: Text(
                        'No requests yet.',
                        textAlign: TextAlign.center,
                        style: text.bodyLarge?.copyWith(color: p.textMuted),
                      ),
                    )
                  : Column(
                      children: [
                        for (final t in list)
                          Padding(
                            padding: const EdgeInsets.only(bottom: HmSpace.sm),
                            child: HmCard(
                              key: Key('help-ticket-${t['id']}'),
                              onTap: () => onOpenTicket('${t['id']}'),
                              semanticLabel:
                                  '${t['subject']}. ${helpStatusLabels[t['status']] ?? ''}',
                              child: Row(
                                children: [
                                  Icon(
                                    helpCategories[t['category']]?.$2 ??
                                        Icons.chat_bubble_outline_rounded,
                                    color: p.primary,
                                  ),
                                  const SizedBox(width: HmSpace.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${t['subject']}',
                                          style: text.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          '#${t['number']} · ${_when(t['updatedAt'])}',
                                          style: text.bodySmall?.copyWith(
                                            color: p.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  HmTag(
                                    label:
                                        helpStatusLabels[t['status']] ??
                                        '${t['status']}',
                                    color: t['status'] == 'waiting_on_user'
                                        ? p.primary
                                        : null,
                                    textColor: t['status'] == 'waiting_on_user'
                                        ? p.onPrimary
                                        : null,
                                    dense: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// New request: pick what it is about, a short subject and what happened.
class NewTicketScreen extends ConsumerStatefulWidget {
  const NewTicketScreen({super.key, required this.onCreated});
  final ValueChanged<String> onCreated;

  @override
  ConsumerState<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends ConsumerState<NewTicketScreen> {
  String _category = 'technical';
  final _subject = TextEditingController();
  final _body = TextEditingController();
  final _photos = HelpPhotos();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _photos.dispose();
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_subject.text.trim().length < 3) {
      setState(() => _error = 'Write a short subject (3 letters or more).');
      return;
    }
    if (_body.text.trim().length < 2) {
      setState(() => _error = 'Tell us what happened.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final api = ref.read(hmApiProvider);
      final imageIds = await _photos.uploadAll(api);
      final r = await api.openTicket(
        subject: _subject.text.trim(),
        category: _category,
        body: _body.text.trim(),
        imageIds: imageIds,
      );
      ref.invalidate(myTicketsProvider);
      widget.onCreated('${(r['ticket'] as Map)['id']}');
    } on Object catch (e) {
      setState(() {
        _busy = false;
        _error = messageOf(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Ask for help',
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          Text(
            'What is it about?',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.sm),
          for (final c in helpCategories.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.xs),
              child: HmCard(
                key: Key('help-cat-${c.key}'),
                highlighted: _category == c.key,
                padding: const EdgeInsets.symmetric(
                  horizontal: HmSpace.md,
                  vertical: HmSpace.sm,
                ),
                onTap: () => setState(() => _category = c.key),
                semanticLabel: c.value.$1,
                child: Row(
                  children: [
                    Icon(c.value.$2, color: p.primary),
                    const SizedBox(width: HmSpace.md),
                    Expanded(child: Text(c.value.$1)),
                    if (_category == c.key)
                      Icon(Icons.check_circle_rounded, color: p.primary),
                  ],
                ),
              ),
            ),
          if (_category == 'billing')
            Padding(
              padding: const EdgeInsets.only(top: HmSpace.xs),
              child: Text(
                'Never share card numbers, UPI PINs or OTPs. We will never ask for them.',
                style: text.bodySmall?.copyWith(color: p.error),
              ),
            ),
          const SizedBox(height: HmSpace.md),
          TextField(
            key: const Key('help-subject'),
            controller: _subject,
            maxLength: 120,
            decoration: const InputDecoration(labelText: 'Subject'),
          ),
          TextField(
            key: const Key('help-body'),
            controller: _body,
            minLines: 4,
            maxLines: 10,
            maxLength: 4000,
            decoration: const InputDecoration(
              labelText: 'What happened?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: HmSpace.sm),
          HelpPhotoField(photos: _photos),
          const SizedBox(height: HmSpace.md),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.sm),
              child: Text(_error!, style: TextStyle(color: p.error)),
            ),
          HmPrimaryButton(
            key: const Key('help-send'),
            label: 'Send',
            busy: _busy,
            onPressed: _busy ? null : _send,
          ),
        ],
      ),
    );
  }
}

/// One request: the conversation and a reply box. A reply reopens a solved request.
class TicketThreadScreen extends ConsumerStatefulWidget {
  const TicketThreadScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<TicketThreadScreen> createState() => _TicketThreadScreenState();
}

class _TicketThreadScreenState extends ConsumerState<TicketThreadScreen> {
  final _reply = TextEditingController();
  final _replyPhotos = HelpPhotos();
  bool _busy = false;

  @override
  void dispose() {
    _reply.dispose();
    _replyPhotos.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _reply.text.trim();
    if (body.length < 2 || _busy || _replyPhotos.preparing) return;
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    try {
      final api = ref.read(hmApiProvider);
      final ids = await _replyPhotos.uploadAll(api);
      await api.replyToMyTicket(widget.id, body, imageIds: ids);
      _replyPhotos.items.clear();
      _reply.clear();
      ref.invalidate(myTicketProvider(widget.id));
      ref.invalidate(myTicketsProvider);
    } on Object catch (e) {
      messenger.failure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final thread = ref.watch(myTicketProvider(widget.id));
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title:
          thread.whenOrNull(
            data: (d) => '#${(d['ticket'] as Map)['number']}',
          ) ??
          'Help',
      body: thread.when(
        loading: () => const HmLoadingView(),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(myTicketProvider(widget.id)),
        ),
        data: (d) {
          final ticket = (d['ticket'] as Map).cast<String, dynamic>();
          final msgs = [
            for (final m in (d['messages'] as List? ?? const []))
              if (m is Map) m,
          ];
          final images = [
            for (final i in (d['images'] as List? ?? const []))
              if (i is Map && i['url'] is String) i['url'] as String,
          ];
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(myTicketProvider(widget.id)),
                  child: ListView(
                    padding: const EdgeInsets.all(HmSpace.lg),
                    children: [
                      Text(
                        '${ticket['subject']}',
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      HmTag(
                        label:
                            helpStatusLabels[ticket['status']] ??
                            '${ticket['status']}',
                        dense: true,
                      ),
                      const SizedBox(height: HmSpace.lg),
                      for (final m in msgs)
                        Align(
                          alignment: m['kind'] == 'user'
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 480),
                            margin: const EdgeInsets.only(bottom: HmSpace.sm),
                            padding: const EdgeInsets.all(HmSpace.md),
                            decoration: BoxDecoration(
                              color: m['kind'] == 'user'
                                  ? p.primary.withValues(alpha: 0.14)
                                  : p.surface,
                              borderRadius: BorderRadius.circular(HmRadius.lg),
                              border: Border.all(color: p.outline),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m['kind'] == 'user' ? 'You' : 'HeyMey team',
                                  style: text.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: p.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text('${m['body']}', style: text.bodyLarge),
                                const SizedBox(height: 2),
                                Text(
                                  _when(m['createdAt']),
                                  style: text.bodySmall?.copyWith(
                                    color: p.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (images.isNotEmpty) ...[
                        Text(
                          'Photos you sent',
                          style: text.labelLarge?.copyWith(color: p.textMuted),
                        ),
                        const SizedBox(height: HmSpace.xs),
                        Wrap(
                          spacing: HmSpace.sm,
                          runSpacing: HmSpace.sm,
                          children: [
                            for (final (i, url) in images.indexed)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  HmRadius.md,
                                ),
                                child: Semantics(
                                  image: true,
                                  label:
                                      'Photo ${i + 1} of ${images.length} you sent',
                                  child: Image.network(
                                    url,
                                    width: 96,
                                    height: 96,
                                    cacheWidth: 192,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 96,
                                      height: 96,
                                      color: p.surface,
                                      child: const Icon(
                                        Icons.broken_image_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(HmSpace.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HelpPhotoField(photos: _replyPhotos),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const Key('help-reply'),
                              controller: _reply,
                              minLines: 1,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                hintText: 'Write a reply',
                              ),
                            ),
                          ),
                          const SizedBox(width: HmSpace.sm),
                          IconButton.filled(
                            key: const Key('help-reply-send'),
                            tooltip: 'Send',
                            onPressed: _busy ? null : _send,
                            icon: const Icon(Icons.send_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

const _sanctionLabels = {
  'warn': 'Warning',
  'mute': 'Muted in squads',
  'remove_from_squad': 'Removed from a squad',
  'suspend': 'Account paused',
};

/// Warnings and limits on my account, with a one-time appeal for each.
class MyLimitsScreen extends ConsumerWidget {
  const MyLimitsScreen({super.key});

  Future<void> _appeal(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> s,
  ) async {
    final message = await showDialog<String>(
      context: context,
      builder: (_) => const _AppealDialog(),
    );
    if (message == null || !context.mounted) return;
    final messenger = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).appealSanction('${s['id']}', message);
      messenger.success('Appeal sent. A different moderator will decide.');
      ref.invalidate(mySanctionsProvider);
    } on Object catch (e) {
      messenger.failure(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(mySanctionsProvider);
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Warnings and appeals',
      body: list.when(
        loading: () => const HmLoadingView(),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(mySanctionsProvider),
        ),
        data: (items) => items.isEmpty
            ? const HmEmptyView(
                title: 'All good',
                message:
                    'You have no warnings or limits. Thanks for keeping squads kind.',
              )
            : ListView(
                padding: const EdgeInsets.all(HmSpace.lg),
                children: [
                  for (final s in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: HmSpace.md),
                      child: HmCard(
                        key: Key('limit-${s['id']}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _sanctionLabels[s['kind']] ??
                                        '${s['kind']}',
                                    style: text.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                HmTag(
                                  label: s['active'] == true
                                      ? 'Active'
                                      : 'Ended',
                                  dense: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: HmSpace.xs),
                            Text('${s['reason']}', style: text.bodyLarge),
                            const SizedBox(height: HmSpace.xs),
                            Text(
                              s['until'] == null
                                  ? 'Given ${_when(s['createdAt'])}'
                                  : 'Until ${_when(s['until'])}',
                              style: text.bodySmall?.copyWith(
                                color: p.textMuted,
                              ),
                            ),
                            const SizedBox(height: HmSpace.sm),
                            if (s['appeal'] is Map)
                              Text(
                                switch ((s['appeal'] as Map)['status']) {
                                  'open' =>
                                    'Appeal sent. Waiting for a moderator.',
                                  'overturned' =>
                                    'Appeal accepted. The limit was lifted.',
                                  _ => 'Appeal reviewed. The decision stands.',
                                },
                                style: text.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            else
                              HmSecondaryButton(
                                key: Key('limit-${s['id']}-appeal'),
                                label: 'Appeal',
                                onPressed: () => _appeal(context, ref, s),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _AppealDialog extends StatefulWidget {
  const _AppealDialog();
  @override
  State<_AppealDialog> createState() => _AppealDialogState();
}

class _AppealDialogState extends State<_AppealDialog> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: const Text('Appeal'),
    content: TextField(
      key: const Key('appeal-message'),
      controller: _c,
      minLines: 3,
      maxLines: 6,
      maxLength: 2000,
      decoration: const InputDecoration(
        hintText: 'Tell us why this should be changed (10 letters or more).',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('appeal-send'),
        onPressed: () {
          if (_c.text.trim().length >= 10) {
            Navigator.pop(context, _c.text.trim());
          }
        },
        child: const Text('Send appeal'),
      ),
    ],
  );
}
