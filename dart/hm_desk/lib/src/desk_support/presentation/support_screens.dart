// Support Desk (BOLT-0128, designs 10–12): inbox, ticket detail and reply, saved replies.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';
import 'guardian_link_screen.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

const ticketCategories = {
  'billing': 'Billing',
  'account': 'Account',
  'content_mistake': 'Content mistake',
  'technical': 'Technical',
  'other': 'Other',
};

const ticketStatuses = {
  'waiting_on_us': 'Waiting on us',
  'waiting_on_user': 'Waiting on user',
  'solved': 'Solved',
};

Color priorityColor(String p) => switch (p) {
  'high' => DeskColors.danger,
  'low' => DeskColors.success,
  _ => DeskColors.amber,
};

/// Inbox view and category filter.
typedef SupportView = ({String view, String? category});

class SupportViewNotifier extends Notifier<SupportView> {
  @override
  SupportView build() => (view: 'open', category: null);
  void set(SupportView v) => state = v;
}

final supportViewProvider = NotifierProvider<SupportViewNotifier, SupportView>(
  SupportViewNotifier.new,
);

final supportSummaryProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).supportSummary(),
);

final supportInboxProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final v = ref.watch(supportViewProvider);
  return ref
      .watch(hmApiProvider)
      .supportInbox(view: v.view, category: v.category);
});

final supportTicketProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).supportTicket(id),
    );

final savedRepliesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
      (ref) => ref.watch(hmApiProvider).savedReplies(),
    );

/// Design 10 with 11 (ticket) and 12 (saved replies) opened in place.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  String? _selected;
  String? _openTicket;
  bool _replies = false;
  bool _guardian = false;
  final _checked = <String>{};

  void _refresh() {
    ref.invalidate(supportInboxProvider);
    ref.invalidate(supportSummaryProvider);
  }

  Future<void> _bulk({String? status, bool assignToMe = false}) async {
    if (_checked.isEmpty) return;
    final messenger = HmToast.of(context);
    try {
      final n = await ref
          .read(hmApiProvider)
          .supportUpdate(
            _checked.toList(),
            status: status,
            assignToMe: assignToMe,
          );
      messenger.success('Updated $n tickets.');
      setState(_checked.clear);
      _refresh();
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_guardian) {
      return GuardianLinkScreen(
        onBack: () => setState(() => _guardian = false),
      );
    }
    if (_replies) {
      return SavedRepliesScreen(onBack: () => setState(() => _replies = false));
    }
    final open = _openTicket;
    if (open != null) {
      return TicketScreen(
        id: open,
        onBack: () {
          setState(() => _openTicket = null);
          _refresh();
        },
      );
    }
    final summary = ref.watch(supportSummaryProvider);
    final inbox = ref.watch(supportInboxProvider);
    final view = ref.watch(supportViewProvider);
    final s = summary.value;
    String n(String k) => summary.hasValue ? '${s?[k] ?? 0}' : '–';
    final median = s?['medianFirstReplyMinutes'];
    final rows = [
      for (final t in (inbox.value?['items'] as List? ?? const []))
        if (t is Map) t.cast<String, dynamic>(),
    ];
    final width = MediaQuery.sizeOf(context).width;
    final threePane = width >= 1300;
    final filters = _Filters(
      view: view,
      summary: s,
      onPick: (v) {
        ref.read(supportViewProvider.notifier).set(v);
        setState(() {
          _selected = null;
          _checked.clear();
        });
      },
    );
    final list = DeskCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _checked.isEmpty
                    ? 'Select tickets for bulk actions'
                    : '${_checked.length} selected',
                style: const TextStyle(color: DeskColors.muted),
              ),
              OutlinedButton(
                key: const Key('support-bulk-assign'),
                onPressed: _checked.isEmpty
                    ? null
                    : () => _bulk(assignToMe: true),
                child: const Text('Assign to me'),
              ),
              OutlinedButton(
                key: const Key('support-bulk-close'),
                onPressed: _checked.isEmpty
                    ? null
                    : () => _bulk(status: 'solved'),
                child: const Text('Close'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          inbox.when(
            loading: () => const DeskLoading(),
            error: (e, _) =>
                DeskState.error(message: _err(e), onAction: _refresh),
            data: (_) => rows.isEmpty
                ? const DeskState(message: 'All clear. No tickets here.')
                : Column(
                    children: [
                      for (final t in rows)
                        _TicketRow(
                          ticket: t,
                          checked: _checked.contains(t['id']),
                          selected: _selected == t['id'],
                          onCheck: (v) => setState(
                            () => v
                                ? _checked.add('${t['id']}')
                                : _checked.remove('${t['id']}'),
                          ),
                          onTap: () => threePane
                              ? setState(() => _selected = '${t['id']}')
                              : setState(() => _openTicket = '${t['id']}'),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
    final selected = _selected;
    return DeskPage(
      title: 'Support',
      subtitle: 'Reply to aspirants\' help requests. Billing first.',
      pic: HmPic.meyWink,
      onRefresh: () async => _refresh(),
      actions: [
        DeskButton(
          key: const Key('support-saved-replies'),
          label: 'Saved replies',
          onPressed: () => setState(() => _replies = true),
        ),
        DeskButton(
          key: const Key('support-guardian-links'),
          label: 'Guardian links',
          primary: false,
          onPressed: () => setState(() => _guardian = true),
        ),
      ],
      stats: [
        DeskStat(label: 'Open', value: n('open'), icon: Icons.inbox_outlined),
        DeskStat(
          label: 'Waiting on us',
          value: n('waitingOnUs'),
          icon: Icons.hourglass_top_rounded,
          valueColor: DeskColors.amber,
        ),
        DeskStat(
          label: 'Waiting on user',
          value: n('waitingOnUser'),
          icon: Icons.person_outline_rounded,
        ),
        DeskStat(
          label: 'Median first reply',
          value: median is int ? _duration(median) : '–',
          icon: Icons.timer_outlined,
          sub: 'This week · goal under 30m',
        ),
        DeskStat(
          label: 'Solved this week',
          value: n('solvedThisWeek'),
          icon: Icons.check_circle_outline_rounded,
          valueColor: DeskColors.success,
        ),
      ],
      children: [
        if (threePane)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: 240, child: filters),
                const SizedBox(width: 20),
                Expanded(flex: 3, child: list),
                const SizedBox(width: 20),
                Expanded(
                  flex: 2,
                  child: selected == null
                      ? const DeskCard(
                          child: DeskState(
                            message: 'Pick a ticket to preview it.',
                          ),
                        )
                      : _Preview(
                          key: ValueKey(selected),
                          id: selected,
                          onOpen: () => setState(() => _openTicket = selected),
                          onChanged: _refresh,
                        ),
                ),
              ],
            ),
          )
        else ...[
          filters,
          list,
        ],
      ],
    );
  }
}

String _duration(int minutes) => minutes < 60
    ? '${minutes}m'
    : minutes < 1440
    ? '${(minutes / 60).toStringAsFixed(1)}h'
    : '${(minutes / 1440).toStringAsFixed(1)}d';

class _Filters extends StatelessWidget {
  const _Filters({
    required this.view,
    required this.summary,
    required this.onPick,
  });
  final SupportView view;
  final Map<String, dynamic>? summary;
  final ValueChanged<SupportView> onPick;

  @override
  Widget build(BuildContext context) {
    final byCat = summary?['byCategory'] is Map
        ? summary!['byCategory'] as Map
        : const <String, Object?>{};
    Widget item(String label, SupportView v, Object? count) {
      final active = view == v;
      return ListTile(
        key: Key('support-filter-${v.view}-${v.category}'),
        dense: true,
        selected: active,
        selectedTileColor: DeskColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HmRadius.md),
        ),
        title: Text(
          label,
          style: TextStyle(
            color: active ? DeskColors.amber : DeskColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: count == null
            ? null
            : Text('$count', style: const TextStyle(color: DeskColors.muted)),
        onTap: () => onPick(v),
      );
    }

    return DeskCard(
      padding: const EdgeInsets.all(HmSpace.md),
      child: Wrap(
        children: [
          item('All open', (view: 'open', category: null), summary?['open']),
          item('Mine', (view: 'mine', category: null), summary?['mine']),
          item('Unassigned', (
            view: 'unassigned',
            category: null,
          ), summary?['unassigned']),
          const Divider(),
          for (final c in ticketCategories.entries)
            item(c.value, (view: 'open', category: c.key), byCat[c.key] ?? 0),
          const Divider(),
          item('Solved', (view: 'solved', category: null), null),
        ],
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({
    required this.ticket,
    required this.checked,
    required this.selected,
    required this.onCheck,
    required this.onTap,
  });
  final Map<String, dynamic> ticket;
  final bool checked;
  final bool selected;
  final ValueChanged<bool> onCheck;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = '${ticket['priority']}';
    return InkWell(
      key: Key('ticket-${ticket['id']}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(HmRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0x22F5A524) : null,
          borderRadius: BorderRadius.circular(HmRadius.md),
          border: const Border(bottom: BorderSide(color: DeskColors.border)),
        ),
        child: Row(
          children: [
            Checkbox(value: checked, onChanged: (v) => onCheck(v ?? false)),
            Icon(Icons.circle, size: 10, color: priorityColor(p)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#${ticket['number']}  ${ticket['subject']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DeskColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${ticket['userName'] ?? 'Aspirant'} · ${ticketStatuses[ticket['status']] ?? ticket['status']}',
                    style: const TextStyle(
                      color: DeskColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            DeskChip(
              ticketCategories['${ticket['category']}'] ??
                  '${ticket['category']}',
              color: DeskColors.muted,
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 64,
              child: Text(
                deskAgo('${ticket['updatedAt']}'),
                textAlign: TextAlign.right,
                style: const TextStyle(color: DeskColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Right pane of the inbox: the first message and quick actions.
class _Preview extends ConsumerWidget {
  const _Preview({
    super.key,
    required this.id,
    required this.onOpen,
    required this.onChanged,
  });
  final String id;
  final VoidCallback onOpen;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(supportTicketProvider(id));
    return DeskCard(
      child: t.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: _err(e),
          onAction: () => ref.invalidate(supportTicketProvider(id)),
        ),
        data: (d) {
          final ticket = d['ticket'] as Map;
          final msgs = [
            for (final m in (d['messages'] as List? ?? const []))
              if (m is Map) m,
          ];
          final first = msgs.where((m) => m['kind'] == 'user').firstOrNull;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '#${ticket['number']}: ${ticket['subject']}',
                style: const TextStyle(
                  color: DeskColors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${(d['user'] as Map)['displayName']}',
                style: const TextStyle(color: DeskColors.muted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  DeskChip(
                    ticketCategories['${ticket['category']}'] ?? '',
                    color: DeskColors.muted,
                  ),
                  DeskChip(
                    ticketStatuses['${ticket['status']}'] ?? '',
                    color: DeskColors.amber,
                  ),
                ],
              ),
              const Divider(height: 28),
              Text(
                '${first?['body'] ?? ''}',
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: DeskColors.text, height: 1.4),
              ),
              TicketImages(images: d['images']),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (ticket['assigneeId'] == null)
                    OutlinedButton.icon(
                      key: const Key('support-assign-me'),
                      onPressed: () async {
                        await ref.read(hmApiProvider).supportUpdate([
                          id,
                        ], assignToMe: true);
                        ref.invalidate(supportTicketProvider(id));
                        onChanged();
                      },
                      icon: const Icon(Icons.person_add_alt_rounded),
                      label: const Text('Assign to me'),
                    ),
                  DeskButton(
                    key: const Key('support-open-ticket'),
                    label: 'Reply',
                    icon: Icons.reply_rounded,
                    onPressed: onOpen,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Design 11.
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.id, required this.onBack});
  final String id;
  final VoidCallback onBack;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  final _body = TextEditingController();
  bool _note = false;
  bool _busy = false;
  String? _savedReplyId;
  String? _email;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _send({required bool solve}) async {
    if (_body.text.trim().length < 2 || _busy) return;
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .supportReply(
            widget.id,
            body: _body.text.trim(),
            note: _note,
            solve: solve,
            savedReplyId: _savedReplyId,
          );
      _body.clear();
      _savedReplyId = null;
      ref.invalidate(supportTicketProvider(widget.id));
      messenger.success(
        _note
            ? 'Note added.'
            : solve
            ? 'Sent and solved.'
            : 'Reply sent.',
      );
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _insertSaved(String userName) async {
    final replies = await ref.read(hmApiProvider).savedReplies();
    if (!mounted) return;
    final picked = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (c) => SimpleDialog(
        title: const Text('Insert saved reply'),
        children: [
          if (replies.isEmpty)
            const Padding(
              padding: EdgeInsets.all(HmSpace.lg),
              child: Text('No saved replies yet.'),
            ),
          for (final r in replies)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, r),
              child: ListTile(
                title: Text('${r['title']}'),
                subtitle: Text(
                  '${r['body']}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    );
    if (picked == null) return;
    setState(() {
      _savedReplyId = '${picked['id']}';
      _body.text = fillReply('${picked['body']}', userName);
    });
  }

  Future<void> _update({String? status, bool assignToMe = false}) async {
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .supportUpdate([widget.id], status: status, assignToMe: assignToMe);
      ref.invalidate(supportTicketProvider(widget.id));
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(supportTicketProvider(widget.id));
    final wide = MediaQuery.sizeOf(context).width >= 1100;
    return t.when(
      loading: () => const DeskLoading(),
      error: (e, _) => DeskState.error(
        message: _err(e),
        onAction: () => ref.invalidate(supportTicketProvider(widget.id)),
      ),
      data: (d) {
        final ticket = (d['ticket'] as Map).cast<String, dynamic>();
        final user = (d['user'] as Map).cast<String, dynamic>();
        final msgs = [
          for (final m in (d['messages'] as List? ?? const []))
            if (m is Map) m.cast<String, dynamic>(),
        ];
        final thread = DeskCard(
          title: '#${ticket['number']}: ${ticket['subject']}',
          child: Column(
            children: [
              for (final m in msgs) _Bubble(m),
              if (msgs.isEmpty) const DeskState(message: 'No messages.'),
              TicketImages(images: d['images']),
            ],
          ),
        );
        final side = DeskCard(
          title: 'Aspirant',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${user['displayName']}',
                style: const TextStyle(
                  color: DeskColors.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (user['joinedAt'] != null)
                Text(
                  'Joined ${deskIst('${user['joinedAt']}')}',
                  style: const TextStyle(color: DeskColors.muted),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _email ?? '${user['maskedEmail'] ?? 'No email'}',
                      style: const TextStyle(color: DeskColors.text),
                    ),
                  ),
                  if (_email == null && user['maskedEmail'] != null)
                    TextButton(
                      key: const Key('support-reveal-email'),
                      onPressed: () async {
                        final e = await ref
                            .read(hmApiProvider)
                            .supportRevealEmail(widget.id);
                        setState(() => _email = e ?? 'No email');
                      },
                      child: const Text('Show email'),
                    ),
                ],
              ),
              const Text(
                'Showing an email is recorded in the audit log.',
                style: TextStyle(color: DeskColors.muted, fontSize: 12),
              ),
              const Divider(height: 28),
              DropdownButtonFormField<String>(
                key: const Key('support-status'),
                initialValue: '${ticket['status']}',
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  for (final s in ticketStatuses.entries)
                    DropdownMenuItem(value: s.key, child: Text(s.value)),
                ],
                onChanged: (v) => _update(status: v),
              ),
              const SizedBox(height: 12),
              if (ticket['assigneeId'] == null)
                OutlinedButton.icon(
                  onPressed: () => _update(assignToMe: true),
                  icon: const Icon(Icons.person_add_alt_rounded),
                  label: const Text('Assign to me'),
                )
              else
                const Text(
                  'Assigned',
                  style: TextStyle(color: DeskColors.success),
                ),
            ],
          ),
        );
        final composer = Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: DeskColors.bg,
            border: Border(top: BorderSide(color: DeskColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Reply')),
                        ButtonSegment(
                          value: true,
                          label: Text('Internal note'),
                        ),
                      ],
                      selected: {_note},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) =>
                          setState(() => _note = s.first),
                    ),
                    TextButton.icon(
                      key: const Key('support-insert-saved'),
                      onPressed: () => _insertSaved('${user['displayName']}'),
                      icon: const Icon(Icons.bolt_rounded),
                      label: const Text('Insert saved reply'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('support-reply-body'),
                  controller: _body,
                  minLines: 2,
                  maxLines: 6,
                  decoration: InputDecoration(
                    hintText: _note
                        ? 'Only staff see this note…'
                        : 'Write a reply to the aspirant…',
                    filled: _note,
                    fillColor: const Color(0x33F2C14E),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  children: [
                    DeskButton(
                      key: const Key('support-send'),
                      label: _note ? 'Add note' : 'Send',
                      primary: false,
                      busy: _busy,
                      onPressed: () => _send(solve: false),
                    ),
                    if (!_note)
                      DeskButton(
                        key: const Key('support-send-solve'),
                        label: 'Send and solve',
                        busy: _busy,
                        onPressed: () => _send(solve: true),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  wide ? 28 : 14,
                  16,
                  wide ? 28 : 14,
                  24,
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('support-back'),
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Back to inbox'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: thread),
                        const SizedBox(width: 20),
                        Expanded(flex: 2, child: side),
                      ],
                    )
                  else ...[
                    side,
                    const SizedBox(height: 16),
                    thread,
                  ],
                ],
              ),
            ),
            composer,
          ],
        );
      },
    );
  }
}

/// Fills `{display_name}` in a saved reply.
String fillReply(String body, String displayName) =>
    body.replaceAll('{display_name}', displayName);

class _Bubble extends StatelessWidget {
  const _Bubble(this.m);
  final Map<String, dynamic> m;

  @override
  Widget build(BuildContext context) {
    final kind = '${m['kind']}';
    final staff = kind != 'user';
    final note = kind == 'note';
    return Align(
      alignment: staff ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(HmSpace.lg),
        decoration: BoxDecoration(
          color: note
              ? const Color(0x33F2C14E)
              : staff
              ? const Color(0x2EF5A524)
              : DeskColors.raised,
          borderRadius: BorderRadius.circular(HmRadius.md),
          border: note ? Border.all(color: DeskColors.warning) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note)
              const Text(
                'Note: only staff see this',
                style: TextStyle(
                  color: DeskColors.warning,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            Text(
              '${m['body']}',
              style: const TextStyle(color: DeskColors.text, height: 1.4),
            ),
            const SizedBox(height: 4),
            Text(
              '${staff ? (note ? 'Staff note' : 'HeyMey Support') : 'Aspirant'} · ${deskAgo('${m['createdAt']}')}',
              style: const TextStyle(color: DeskColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

/// Design 12.
class SavedRepliesScreen extends ConsumerWidget {
  const SavedRepliesScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, [
    Map<String, dynamic>? r,
  ]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ReplyEditor(reply: r),
    );
    if (saved == true) ref.invalidate(savedRepliesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final replies = ref.watch(savedRepliesProvider);
    return DeskPage(
      title: 'Saved replies',
      subtitle:
          'Reusable answers. Use {display_name} and it becomes the aspirant\'s name.',
      pic: HmPic.meyThumbs,
      onRefresh: () async => ref.invalidate(savedRepliesProvider),
      actions: [
        DeskButton(
          key: const Key('reply-new'),
          label: 'New reply',
          icon: Icons.add_rounded,
          onPressed: () => _edit(context, ref),
        ),
        DeskButton(label: 'Back to inbox', primary: false, onPressed: onBack),
      ],
      children: [
        DeskCard(
          child: replies.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: _err(e),
              onAction: () => ref.invalidate(savedRepliesProvider),
            ),
            data: (list) => list.isEmpty
                ? const DeskState(message: 'No saved replies yet.')
                : Column(
                    children: [
                      for (final r in list)
                        DeskRow(
                          key: Key('reply-${r['id']}'),
                          title: '${r['title']}',
                          subtitle: '${r['body']}',
                          chip: DeskChip(
                            ticketCategories['${r['category']}'] ??
                                '${r['category']}',
                            color: DeskColors.muted,
                          ),
                          trailing: 'Used ${r['usageCount']}×',
                          onTap: () => _edit(context, ref, r),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _ReplyEditor extends ConsumerStatefulWidget {
  const _ReplyEditor({this.reply});
  final Map<String, dynamic>? reply;

  @override
  ConsumerState<_ReplyEditor> createState() => _ReplyEditorState();
}

class _ReplyEditorState extends ConsumerState<_ReplyEditor> {
  late final _title = TextEditingController(
    text: '${widget.reply?['title'] ?? ''}',
  );
  late final _body = TextEditingController(
    text: '${widget.reply?['body'] ?? ''}',
  );
  late String _category =
      ticketCategories.containsKey(widget.reply?['category'])
      ? '${widget.reply!['category']}'
      : 'other';
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _body.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().length < 2 || _body.text.trim().length < 5) {
      setState(() => _error = 'Give it a title and a reply of 5+ characters.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(hmApiProvider)
          .saveSavedReply(
            id: widget.reply?['id'] as String?,
            title: _title.text.trim(),
            category: _category,
            body: _body.text.trim(),
          );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      setState(() {
        _busy = false;
        _error = _err(e);
      });
    }
  }

  Future<void> _delete() async {
    final id = widget.reply?['id'] as String?;
    if (id == null) return;
    try {
      await ref.read(hmApiProvider).deleteSavedReply(id);
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      setState(() => _error = _err(e));
    }
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text(widget.reply == null ? 'New saved reply' : 'Edit saved reply'),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('reply-title'),
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final c in ticketCategories.entries)
                  DropdownMenuItem(value: c.key, child: Text(c.value)),
              ],
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('reply-body'),
              controller: _body,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(labelText: 'Reply'),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(HmSpace.md),
              decoration: BoxDecoration(
                color: DeskColors.raised,
                borderRadius: BorderRadius.circular(HmRadius.md),
              ),
              child: Text(
                'Preview: ${fillReply(_body.text, '[name]')}',
                style: const TextStyle(color: DeskColors.muted),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(color: DeskColors.danger),
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      if (widget.reply != null)
        TextButton(
          onPressed: _busy ? null : _delete,
          child: const Text(
            'Delete',
            style: TextStyle(color: DeskColors.danger),
          ),
        ),
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('reply-save'),
        onPressed: _busy ? null : _save,
        child: const Text('Save'),
      ),
    ],
  );
}

/// Photos the aspirant attached. The links are short-lived and private; tap one to see it larger.
class TicketImages extends StatelessWidget {
  const TicketImages({super.key, required this.images});

  final Object? images;

  @override
  Widget build(BuildContext context) {
    final urls = [
      for (final i in (images as List? ?? const []))
        if (i is Map && i['url'] is String) i['url'] as String,
    ];
    if (urls.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        key: const Key('ticket-images'),
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, url) in urls.indexed)
            Semantics(
              button: true,
              label: 'Open photo ${i + 1} of ${urls.length}',
              child: InkWell(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(
                    child: InteractiveViewer(
                      child: Image.network(
                        url,
                        errorBuilder: (_, _, _) => const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'This photo link has expired. Reload the ticket.',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    url,
                    width: 120,
                    height: 120,
                    cacheWidth: 240,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(
                      width: 120,
                      height: 120,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
