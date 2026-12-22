// Moderation Desk (BOLT-0129, designs 13–16): queue, report detail and action, user safety record, appeals.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

const modReasonLabels = {
  'harassment': 'Harassment',
  'spam': 'Spam',
  'hate': 'Hate',
  'self_harm': 'Self-harm',
  'cheating': 'Cheating',
  'other': 'Other',
};

const actionLabels = {
  'dismiss': 'Dismiss',
  'hide': 'Hide content',
  'warn': 'Warn',
  'mute_24h': 'Mute 24 h',
  'mute_7d': 'Mute 7 days',
  'remove_from_squad': 'Remove from squad',
  'suspend': 'Suspend account (30 days)',
};

const sanctionLabels = {
  'warn': 'Warning',
  'mute': 'Muted',
  'remove_from_squad': 'Removed from squad',
  'suspend': 'Suspended',
};

class ModTab extends Notifier<String> {
  @override
  String build() => 'waiting';
  void set(String t) => state = t;
}

final modTabProvider = NotifierProvider<ModTab, String>(ModTab.new);

/// Where the reported item lives, in plain words.
const targetKindLabels = {
  'chat_message': 'Squad chat',
  'help_request': 'Help request',
  'profile': 'Profile',
  'post': 'Feed post',
  'post_comment': 'Comment',
};

String targetKindLabel(Object? kind) => targetKindLabels['$kind'] ?? '$kind';

/// Feed items have no squad, so "Remove from squad" does not apply to them.
bool isFeedKind(Object? kind) => kind == 'post' || kind == 'post_comment';

/// Queue filter: every case, or only posts and comments from the learners' feed.
class ModScope extends Notifier<String> {
  @override
  String build() => 'all';
  void set(String s) => state = s;
}

final modScopeProvider = NotifierProvider<ModScope, String>(ModScope.new);

final modSummaryProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).moderationSummary(),
);

final modCasesProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref
      .watch(hmApiProvider)
      .moderationCases(
        tab: ref.watch(modTabProvider),
        scope: ref.watch(modScopeProvider),
      ),
);

final modCaseProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).moderationCase(id),
    );

final modRecordProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).moderationUserRecord(id),
    );

final modAppealsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).moderationAppeals(status: 'open'),
);

List<Map<String, dynamic>> _list(Object? v) => [
  for (final i in (v as List? ?? const []))
    if (i is Map) i.cast<String, dynamic>(),
];

enum _ModView { queue, detail, record, appeals }

/// Design 13, hosting 14 (case), 15 (user record) and 16 (appeals) in place.
class ModerationScreen extends ConsumerStatefulWidget {
  const ModerationScreen({super.key});

  @override
  ConsumerState<ModerationScreen> createState() => _ModerationScreenState();
}

class _ModerationScreenState extends ConsumerState<ModerationScreen> {
  _ModView _view = _ModView.queue;
  String? _id;

  void _go(_ModView v, [String? id]) => setState(() {
    _view = v;
    _id = id;
  });

  void _back() {
    ref.invalidate(modCasesProvider);
    ref.invalidate(modSummaryProvider);
    _go(_ModView.queue);
  }

  Future<void> _lookup() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) => const _LookupDialog(),
    );
    if (email == null || !mounted) return;
    final messenger = HmToast.of(context);
    try {
      final id = await ref.read(hmApiProvider).moderationLookup(email);
      _go(_ModView.record, id);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  Future<void> _quick(String caseId, String action, String? reason) async {
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .moderationDecide(caseId, action: action, reasonShown: reason);
      messenger.success('${actionLabels[action]}: done.');
      ref.invalidate(modCasesProvider);
      ref.invalidate(modSummaryProvider);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_view) {
      case _ModView.detail:
        return CaseScreen(
          id: _id!,
          onBack: _back,
          onOpenUser: (u) => _go(_ModView.record, u),
        );
      case _ModView.record:
        return UserRecordScreen(userId: _id!, onBack: _back);
      case _ModView.appeals:
        return AppealsScreen(onBack: _back);
      case _ModView.queue:
        break;
    }
    final summary = ref.watch(modSummaryProvider);
    final cases = ref.watch(modCasesProvider);
    final tab = ref.watch(modTabProvider);
    String n(String k) =>
        summary.whenOrNull(data: (m) => '${m[k] ?? 0}') ?? '–';
    final scope = ref.watch(modScopeProvider);
    final items = _list(cases.value?['items']);
    final guidelines = [
      for (final g in (cases.value?['guidelines'] as List? ?? const [])) '$g',
    ];
    return DeskPage(
      title: 'Moderation',
      subtitle:
          'Reports from squads, help requests and the feed. A person decides every case; the user sees the guideline reason.',
      pic: HmPic.meyPuzzled,
      onRefresh: () async {
        ref.invalidate(modCasesProvider);
        ref.invalidate(modSummaryProvider);
      },
      actions: [
        DeskButton(
          key: const Key('mod-appeals'),
          label: 'Appeals',
          onPressed: () => _go(_ModView.appeals),
        ),
        DeskButton(
          key: const Key('mod-lookup'),
          label: 'Find a user',
          icon: Icons.person_search_rounded,
          primary: false,
          onPressed: _lookup,
        ),
      ],
      stats: [
        DeskStat(
          label: 'Waiting',
          value: n('waiting'),
          icon: Icons.flag_outlined,
        ),
        DeskStat(
          label: 'Auto-flagged',
          value: n('autoFlagged'),
          icon: Icons.priority_high_rounded,
          valueColor: DeskColors.danger,
          sub: 'Includes self-harm alerts',
        ),
        DeskStat(
          label: 'Actioned today',
          value: n('actionedToday'),
          icon: Icons.gavel_rounded,
        ),
        DeskStat(
          label: 'Appeals open',
          value: n('appealsOpen'),
          icon: Icons.balance_rounded,
          onTap: () => _go(_ModView.appeals),
        ),
      ],
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'waiting', label: Text('Waiting')),
            ButtonSegment(value: 'auto', label: Text('Auto-flagged')),
            ButtonSegment(value: 'done', label: Text('Done')),
          ],
          selected: {tab},
          showSelectedIcon: false,
          onSelectionChanged: (s) =>
              ref.read(modTabProvider.notifier).set(s.first),
        ),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              key: const Key('mod-scope-feed'),
              label: const Text('Feed posts and comments only'),
              selected: scope == 'feed',
              onSelected: (on) =>
                  ref.read(modScopeProvider.notifier).set(on ? 'feed' : 'all'),
            ),
          ],
        ),
        cases.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(modCasesProvider),
          ),
          data: (_) => items.isEmpty
              ? const DeskCard(
                  child: DeskState(message: 'All clear. Nothing waiting.'),
                )
              : Column(
                  children: [
                    for (final c in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _CaseCard(
                          c: c,
                          guidelines: guidelines,
                          onOpen: () => _go(_ModView.detail, '${c['id']}'),
                          onQuick: (a, r) => _quick('${c['id']}', a, r),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({
    required this.c,
    required this.guidelines,
    required this.onOpen,
    required this.onQuick,
  });
  final Map<String, dynamic> c;
  final List<String> guidelines;
  final VoidCallback onOpen;
  final void Function(String action, String? reason) onQuick;

  Future<void> _ask(BuildContext context, String action) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => ModReasonDialog(action: action, guidelines: guidelines),
    );
    if (reason != null) onQuick(action, reason);
  }

  @override
  Widget build(BuildContext context) {
    final waiting = c['status'] == 'waiting';
    final reasons = [for (final r in (c['reasons'] as List? ?? const [])) '$r'];
    return DeskCard(
      key: Key('case-${c['id']}'),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DeskChip(
                targetKindLabel(c['targetKind']),
                color: isFeedKind(c['targetKind'])
                    ? DeskColors.info
                    : DeskColors.muted,
              ),
              for (final r in reasons)
                DeskChip(
                  modReasonLabels[r] ?? r,
                  color: r == 'self_harm'
                      ? DeskColors.danger
                      : DeskColors.amber,
                ),
              Text(
                '${c['reporterCount']} reporter${c['reporterCount'] == 1 ? '' : 's'}',
                style: const TextStyle(color: DeskColors.muted),
              ),
              if (c['squadName'] != null)
                Text(
                  '· ${c['squadName']}',
                  style: const TextStyle(color: DeskColors.muted),
                ),
              Text(
                '· ${deskAgo('${c['createdAt']}')}',
                style: const TextStyle(color: DeskColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(HmSpace.lg),
            decoration: BoxDecoration(
              color: DeskColors.raised,
              borderRadius: BorderRadius.circular(HmRadius.md),
              border: Border.all(color: const Color(0x66F0645A)),
            ),
            child: Text(
              '${c['snapshot']}',
              style: const TextStyle(color: DeskColors.text, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
          if (waiting)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  key: Key('case-${c['id']}-dismiss'),
                  onPressed: () => onQuick('dismiss', null),
                  child: const Text('Dismiss'),
                ),
                for (final a in ['hide', 'warn', 'mute_24h'])
                  OutlinedButton(
                    key: Key('case-${c['id']}-$a'),
                    onPressed: () => _ask(context, a),
                    child: Text(actionLabels[a]!),
                  ),
                TextButton(onPressed: onOpen, child: const Text('More…')),
              ],
            )
          else
            Text(
              '${actionLabels[c['action']] ?? c['action']} · ${c['reasonShown'] ?? ''}',
              style: const TextStyle(color: DeskColors.success),
            ),
        ],
      ),
    );
  }
}

/// Picks the Community Guidelines reason the user will see for an action.
class ModReasonDialog extends StatefulWidget {
  const ModReasonDialog({
    super.key,
    required this.action,
    required this.guidelines,
  });
  final String action;
  final List<String> guidelines;

  @override
  State<ModReasonDialog> createState() => ModReasonDialogState();
}

class ModReasonDialogState extends State<ModReasonDialog> {
  String? _reason;

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text('${actionLabels[widget.action]}: reason shown to the user'),
    content: SizedBox(
      width: 520,
      child: RadioGroup<String>(
        groupValue: _reason,
        onChanged: (v) => setState(() => _reason = v),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final g in widget.guidelines)
              RadioListTile<String>(
                value: g,
                title: Text(g),
                contentPadding: EdgeInsets.zero,
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('reason-confirm'),
        onPressed: _reason == null
            ? null
            : () => Navigator.pop(context, _reason),
        child: const Text('Apply'),
      ),
    ],
  );
}

class _LookupDialog extends StatefulWidget {
  const _LookupDialog();
  @override
  State<_LookupDialog> createState() => _LookupDialogState();
}

class _LookupDialogState extends State<_LookupDialog> {
  final _email = TextEditingController();
  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: const Text('Find a user'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('mod-lookup-email'),
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
            onSubmitted: (v) => Navigator.pop(context, v.trim()),
          ),
          const SizedBox(height: 8),
          const Text(
            'Looking someone up is recorded in the audit log.',
            style: TextStyle(color: DeskColors.muted, fontSize: 12),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _email.text.trim()),
        child: const Text('Open record'),
      ),
    ],
  );
}

/// Design 14.
class CaseScreen extends ConsumerStatefulWidget {
  const CaseScreen({
    super.key,
    required this.id,
    required this.onBack,
    required this.onOpenUser,
  });
  final String id;
  final VoidCallback onBack;
  final ValueChanged<String> onOpenUser;

  @override
  ConsumerState<CaseScreen> createState() => _CaseScreenState();
}

class _CaseScreenState extends ConsumerState<CaseScreen> {
  String _action = 'dismiss';
  String? _reason;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (_action != 'dismiss' && _reason == null) {
      HmToast.warning(context, 'Pick the reason the user will see.');
      return;
    }
    if (_action == 'suspend') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => HmDialog(
          title: const Text('Suspend this account for 30 days?'),
          content: const Text(
            'They cannot use squads or chat until it ends or an appeal is upheld.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('case-suspend-confirm'),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Suspend'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .moderationDecide(
            widget.id,
            action: _action,
            reasonShown: _action == 'dismiss' ? null : _reason,
            internalNote: _note.text,
          );
      messenger.success('${actionLabels[_action]}: done.');
      widget.onBack();
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(modCaseProvider(widget.id));
    final wide = MediaQuery.sizeOf(context).width >= 1100;
    return d.when(
      loading: () => const DeskLoading(),
      error: (e, _) => DeskState.error(
        message: _err(e),
        onAction: () => ref.invalidate(modCaseProvider(widget.id)),
      ),
      data: (m) {
        final c = (m['case'] as Map).cast<String, dynamic>();
        final reports = _list(m['reports']);
        final previous = _list(m['previous']);
        final guidelines = [for (final g in (m['guidelines'] as List)) '$g'];
        final waiting = c['status'] == 'waiting';
        final context0 = c['context'];
        final left = DeskCard(
          title: 'Reported content',
          trailing: DeskChip(
            targetKindLabel(c['targetKind']),
            color: isFeedKind(c['targetKind'])
                ? DeskColors.info
                : DeskColors.muted,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (context0 is Map && context0['before'] is List)
                for (final line in context0['before'] as List)
                  Text(
                    '$line',
                    style: const TextStyle(color: DeskColors.muted),
                  ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(HmSpace.lg),
                decoration: BoxDecoration(
                  color: const Color(0x22F0645A),
                  borderRadius: BorderRadius.circular(HmRadius.md),
                  border: Border.all(color: DeskColors.danger),
                ),
                child: Text(
                  '${m['authorName']}: ${c['snapshot']}',
                  style: const TextStyle(color: DeskColors.text),
                ),
              ),
              if (context0 is Map && context0['after'] is List)
                for (final line in context0['after'] as List)
                  Text(
                    '$line',
                    style: const TextStyle(color: DeskColors.muted),
                  ),
              const Divider(height: 28),
              const Text(
                'Reports',
                style: TextStyle(
                  color: DeskColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              for (final r in reports)
                DeskRow(
                  title: modReasonLabels['${r['reason']}'] ?? '${r['reason']}',
                  subtitle: r['automatic'] == true
                      ? 'Automatic filter'
                      : (r['note'] as String?) ?? 'No note',
                  trailing: deskAgo('${r['createdAt']}'),
                ),
              const SizedBox(height: 16),
              Text(
                'Earlier cases about ${m['authorName']}: ${previous.length}',
                style: const TextStyle(color: DeskColors.muted),
              ),
              for (final p in previous.take(5))
                DeskRow(
                  title: '${p['snapshot']}',
                  chip: DeskChip(
                    actionLabels['${p['action']}'] ?? '${p['status']}',
                    color: DeskColors.muted,
                  ),
                  trailing: deskAgo('${p['createdAt']}'),
                ),
              if (c['targetUserId'] != null)
                TextButton.icon(
                  key: const Key('case-open-user'),
                  onPressed: () => widget.onOpenUser('${c['targetUserId']}'),
                  icon: const Icon(Icons.shield_outlined),
                  label: const Text('Open safety record'),
                ),
            ],
          ),
        );
        final right = DeskCard(
          title: waiting ? 'Action' : 'Decision',
          child: !waiting
              ? Text(
                  '${actionLabels[c['action']] ?? c['action']}\n${c['reasonShown'] ?? ''}\n${c['internalNote'] ?? ''}',
                  style: const TextStyle(color: DeskColors.text),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RadioGroup<String>(
                      groupValue: _action,
                      onChanged: (v) => setState(() => _action = v ?? _action),
                      child: Column(
                        children: [
                          for (final a in actionLabels.entries)
                            if (!(a.key == 'remove_from_squad' &&
                                isFeedKind(c['targetKind'])))
                              RadioListTile<String>(
                                key: Key('case-action-${a.key}'),
                                value: a.key,
                                title: Text(a.value),
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                        ],
                      ),
                    ),
                    if (_action != 'dismiss') ...[
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        key: const Key('case-reason'),
                        initialValue: _reason,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Reason shown to the user',
                        ),
                        items: [
                          for (final g in guidelines)
                            DropdownMenuItem(
                              value: g,
                              child: Text(g, overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (v) => setState(() => _reason = v),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: _note,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Internal note (optional)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DeskButton(
                      key: const Key('case-apply'),
                      label: 'Apply action',
                      busy: _busy,
                      onPressed: _apply,
                    ),
                  ],
                ),
        );
        return ListView(
          padding: EdgeInsets.fromLTRB(wide ? 28 : 14, 16, wide ? 28 : 14, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back to queue'),
              ),
            ),
            const SizedBox(height: 8),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: left),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: right),
                ],
              )
            else ...[
              left,
              const SizedBox(height: 16),
              right,
            ],
          ],
        );
      },
    );
  }
}

/// Design 15.
class UserRecordScreen extends ConsumerWidget {
  const UserRecordScreen({
    super.key,
    required this.userId,
    required this.onBack,
  });
  final String userId;
  final VoidCallback onBack;

  Future<void> _lift(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> s,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => HmDialog(
        title: Text('Lift "${sanctionLabels[s['kind']] ?? s['kind']}" now?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('lift-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Lift'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(hmApiProvider).moderationLift('${s['id']}');
      ref.invalidate(modRecordProvider(userId));
    } on Object catch (e) {
      if (context.mounted) {
        HmToast.error(context, _err(e));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(modRecordProvider(userId));
    return r.when(
      loading: () => const DeskLoading(),
      error: (e, _) => DeskState.error(
        message: _err(e),
        onAction: () => ref.invalidate(modRecordProvider(userId)),
      ),
      data: (m) {
        final user = (m['user'] as Map).cast<String, dynamic>();
        final sanctions = _list(m['sanctions']);
        final active = sanctions.where((s) => s['active'] == true).toList();
        final cases = _list(m['cases']);
        final appeals = _list(m['appeals']);
        final timeline = <(String, String, String)>[
          for (final c in cases)
            (
              '${c['createdAt']}',
              'Report: ${modReasonLabels[(c['reasons'] as List? ?? const []).firstOrNull] ?? 'report'}',
              '${c['snapshot']}',
            ),
          for (final s in sanctions)
            (
              '${s['createdAt']}',
              sanctionLabels['${s['kind']}'] ?? '${s['kind']}',
              '${s['reason']}${s['liftedAt'] != null ? ' (lifted)' : ''}',
            ),
          for (final a in appeals)
            ('${a['createdAt']}', 'Appeal: ${a['status']}', '${a['message']}'),
        ]..sort((a, b) => b.$1.compareTo(a.$1));
        return DeskPage(
          title: '${user['displayName']}',
          subtitle: user['joinedAt'] == null
              ? 'Safety record'
              : 'Safety record · joined ${deskIst('${user['joinedAt']}')}',
          pic: HmPic.meyThink,
          onRefresh: () async => ref.invalidate(modRecordProvider(userId)),
          actions: [
            DeskButton(label: 'Back', primary: false, onPressed: onBack),
          ],
          stats: [
            DeskStat(
              label: 'Reports',
              value: '${cases.length}',
              icon: Icons.flag_outlined,
            ),
            DeskStat(
              label: 'Active limits',
              value: '${active.length}',
              icon: Icons.block_rounded,
              valueColor: active.isEmpty
                  ? DeskColors.success
                  : DeskColors.danger,
            ),
            DeskStat(
              label: 'Appeals',
              value: '${appeals.length}',
              icon: Icons.balance_rounded,
            ),
          ],
          children: [
            DeskCard(
              title: 'Current limits',
              child: active.isEmpty
                  ? const Text(
                      'None.',
                      style: TextStyle(color: DeskColors.muted),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in active)
                          InputChip(
                            key: Key('sanction-${s['id']}'),
                            label: Text(
                              '${sanctionLabels[s['kind']]} until ${deskIst('${s['until']}')}',
                            ),
                            onDeleted: () => _lift(context, ref, s),
                            deleteButtonTooltipMessage: 'Lift now',
                          ),
                      ],
                    ),
            ),
            DeskCard(
              title: 'Timeline',
              child: timeline.isEmpty
                  ? const DeskState(message: 'Nothing on record.')
                  : Column(
                      children: [
                        for (final t in timeline)
                          DeskRow(
                            title: t.$2,
                            subtitle: t.$3,
                            trailing: deskIst(t.$1),
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Design 16.
class AppealsScreen extends ConsumerWidget {
  const AppealsScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    String id,
    String decision,
  ) async {
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .moderationDecideAppeal(id, decision: decision);
      messenger.success(
        decision == 'overturn' ? 'Overturned. The limit is lifted.' : 'Upheld.',
      );
      ref.invalidate(modAppealsProvider);
      ref.invalidate(modSummaryProvider);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(modAppealsProvider);
    final items = _list(a.value?['items']);
    return DeskPage(
      title: 'Appeals',
      subtitle:
          'Users can appeal a limit once. A different moderator decides; overturning lifts the limit.',
      pic: HmPic.meyThumbs,
      onRefresh: () async => ref.invalidate(modAppealsProvider),
      actions: [
        DeskButton(label: 'Back to queue', primary: false, onPressed: onBack),
      ],
      children: [
        DeskCard(
          child: a.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: _err(e),
              onAction: () => ref.invalidate(modAppealsProvider),
            ),
            data: (_) => items.isEmpty
                ? const DeskState(message: 'No open appeals.')
                : Column(
                    children: [
                      for (final ap in items)
                        Container(
                          key: Key('appeal-${ap['id']}'),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: DeskColors.border),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '"${ap['message']}"',
                                style: const TextStyle(color: DeskColors.text),
                              ),
                              Text(
                                deskAgo('${ap['createdAt']}'),
                                style: const TextStyle(
                                  color: DeskColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  OutlinedButton(
                                    key: Key('appeal-${ap['id']}-uphold'),
                                    onPressed: () => _decide(
                                      context,
                                      ref,
                                      '${ap['id']}',
                                      'uphold',
                                    ),
                                    child: const Text('Uphold'),
                                  ),
                                  FilledButton(
                                    key: Key('appeal-${ap['id']}-overturn'),
                                    onPressed: () => _decide(
                                      context,
                                      ref,
                                      '${ap['id']}',
                                      'overturn',
                                    ),
                                    child: const Text('Overturn'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
