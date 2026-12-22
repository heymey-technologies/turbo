// Ops Desk (BOLT-0130, designs 25, 27, 28): Ops home, Exam Alerts (drafts with a second approver, sent list),
// feature flags and emergency switches. Admin: audit log (design 36).
import '../../common/desk_kit.dart';
import 'flags_parts.dart';

import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../common/desk_exams.dart';

import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';
import 'app_updates_card.dart';
import 'settings_card.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

const alertKinds = {
  'notification': 'New notification',
  'date_change': 'Date change',
  'admit_card': 'Admit card',
  'result': 'Result',
  'answer_key': 'Answer key',
  'other': 'Other',
};

Map<String, String> get opsExams => deskExams;

final opsSummaryProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).opsSummary(),
);

final alertDraftsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
      (ref) => ref.watch(hmApiProvider).alertDrafts(),
    );

final sentAlertsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
      (ref) => ref.watch(hmApiProvider).sentAlerts(),
    );

final flagsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).listFlags(),
);

/// Design 25.
class OpsHomeScreen extends ConsumerWidget {
  const OpsHomeScreen({
    super.key,
    required this.onExamChanges,
    required this.onAlerts,
    required this.onFlags,
  });
  final VoidCallback onExamChanges;
  final VoidCallback onAlerts;
  final VoidCallback onFlags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(opsSummaryProvider);
    String n(String k) => s.whenOrNull(data: (m) => '${m[k] ?? 0}') ?? '–';
    final sources = [
      for (final x in (s.value?['sources'] as List? ?? const []))
        if (x is Map) x,
    ];
    return DeskPage(
      title: 'Ops',
      subtitle:
          'Exam data from official pages, Exam Alerts, and the switches that keep the app safe.',
      pic: HmPic.meyCalendar,
      onRefresh: () async => ref.invalidate(opsSummaryProvider),
      actions: [
        DeskButton(
          key: const Key('ops-open-changes'),
          label: 'Exam changes',
          onPressed: onExamChanges,
        ),
        DeskButton(
          key: const Key('ops-open-alerts'),
          label: 'Write an alert',
          primary: false,
          onPressed: onAlerts,
        ),
      ],
      stats: [
        DeskStat(
          label: 'Exam changes to approve',
          value: n('pendingChanges'),
          icon: Icons.public_rounded,
          onTap: onExamChanges,
        ),
        DeskStat(
          label: 'Alerts waiting approval',
          value: n('draftsWaiting'),
          icon: Icons.mark_email_unread_outlined,
          onTap: onAlerts,
        ),
        DeskStat(
          label: 'Alerts sent this week',
          value: n('sentThisWeek'),
          icon: Icons.campaign_outlined,
          onTap: onAlerts,
        ),
        DeskStat(
          label: 'Flags on',
          value: n('flagsOn'),
          icon: Icons.toggle_on_outlined,
          onTap: onFlags,
        ),
        DeskStat(
          label: 'Emergency switches on',
          value: n('switchesOn'),
          icon: Icons.emergency_outlined,
          valueColor: (s.value?['switchesOn'] ?? 0) == 0
              ? DeskColors.success
              : DeskColors.danger,
          onTap: onFlags,
        ),
      ],
      children: [
        DeskGrid(
          flex: const [3, 2],
          children: [
            DeskCard(
              title: 'Official pages watched',
              subtitle:
                  'Pages the watcher has reported changes from, newest first.',
              child: s.when(
                loading: () => const DeskLoading(),
                error: (e, _) => DeskState.error(
                  message: _err(e),
                  onAction: () => ref.invalidate(opsSummaryProvider),
                ),
                data: (_) => sources.isEmpty
                    ? const DeskState(
                        message:
                            'No changes reported yet. They appear here when the watcher sees an official page change.',
                      )
                    : Column(
                        children: [
                          for (final x in sources)
                            DeskRow(
                              title: '${x['url']}',
                              subtitle:
                                  '${x['changes']} changes · last ${deskAgo('${x['lastChangeAt']}')}',
                              chip: (x['pending'] as int? ?? 0) > 0
                                  ? DeskChip(
                                      '${x['pending']} to check',
                                      color: DeskColors.warning,
                                    )
                                  : const DeskChip(
                                      'OK',
                                      color: DeskColors.success,
                                    ),
                              onTap: onExamChanges,
                            ),
                        ],
                      ),
              ),
            ),
            const DeskCard(
              title: 'Rules',
              child: Text(
                '• Every alert links an official page.\n'
                '• Someone other than the author publishes it.\n'
                '• Exam changes reach users only after approval.\n'
                '• Money flags change only with the founder.',
                style: TextStyle(color: DeskColors.text, height: 1.6),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Design 27.
class ExamAlertsScreen extends ConsumerStatefulWidget {
  const ExamAlertsScreen({super.key});

  @override
  ConsumerState<ExamAlertsScreen> createState() => _ExamAlertsScreenState();
}

class _ExamAlertsScreenState extends ConsumerState<ExamAlertsScreen> {
  String _tab = 'waiting';

  void _refresh() {
    ref.invalidate(alertDraftsProvider);
    ref.invalidate(sentAlertsProvider);
    ref.invalidate(opsSummaryProvider);
  }

  Future<void> _compose() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const _ComposeAlert(),
    );
    if (ok == true) _refresh();
  }

  Future<void> _act(String id, bool approve) async {
    final messenger = HmToast.of(context);
    if (approve) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => HmDialog(
          title: const Text('Publish this alert?'),
          content: const Text(
            'Everyone following this exam gets it now. Check the official page first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('alert-publish-confirm'),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Publish'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    try {
      final api = ref.read(hmApiProvider);
      if (approve) {
        await api.approveAlertDraft(id);
      } else {
        await api.discardAlertDraft(id);
      }
      messenger.success(approve ? 'Published.' : 'Discarded.');
      _refresh();
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final drafts = ref.watch(alertDraftsProvider);
    final sent = ref.watch(sentAlertsProvider);
    return DeskPage(
      title: 'Exam Alerts',
      subtitle:
          'Write an alert from an official page. A second person checks and publishes it.',
      pic: HmPic.envelope,
      onRefresh: () async => _refresh(),
      actions: [
        DeskButton(
          key: const Key('alert-new'),
          label: 'Write an alert',
          icon: Icons.edit_rounded,
          onPressed: _compose,
        ),
      ],
      stats: [
        DeskStat(
          label: 'Waiting approval',
          value: drafts.whenOrNull(data: (d) => '${d.length}') ?? '–',
          icon: Icons.hourglass_top_rounded,
        ),
        DeskStat(
          label: 'Sent (latest 50)',
          value: sent.whenOrNull(data: (d) => '${d.length}') ?? '–',
          icon: Icons.campaign_outlined,
        ),
      ],
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'waiting', label: Text('Waiting approval')),
            ButtonSegment(value: 'sent', label: Text('Sent')),
          ],
          selected: {_tab},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        if (_tab == 'waiting')
          DeskCard(
            child: drafts.when(
              loading: () => const DeskLoading(),
              error: (e, _) =>
                  DeskState.error(message: _err(e), onAction: _refresh),
              data: (list) => list.isEmpty
                  ? const DeskState(message: 'No alerts waiting.')
                  : Column(
                      children: [
                        for (final d in list)
                          _DraftRow(
                            d: d,
                            onApprove: () => _act('${d['id']}', true),
                            onDiscard: () => _act('${d['id']}', false),
                          ),
                      ],
                    ),
            ),
          )
        else
          DeskCard(
            child: sent.when(
              loading: () => const DeskLoading(),
              error: (e, _) =>
                  DeskState.error(message: _err(e), onAction: _refresh),
              data: (list) => list.isEmpty
                  ? const DeskState(message: 'No alerts sent yet.')
                  : Column(
                      children: [
                        for (final a in list)
                          DeskRow(
                            title: '${a['title']}',
                            subtitle:
                                '${opsExams[a['examCode']] ?? a['examCode']} · ${alertKinds[a['kind']] ?? a['kind']} · ${a['officialUrl']}',
                            chip: DeskChip(
                              a['fromWatcher'] == true ? 'Watcher' : 'Ops',
                              color: DeskColors.muted,
                            ),
                            trailing: deskIst('${a['publishedAt']}'),
                          ),
                      ],
                    ),
            ),
          ),
      ],
    );
  }
}

class _DraftRow extends StatelessWidget {
  const _DraftRow({
    required this.d,
    required this.onApprove,
    required this.onDiscard,
  });
  final Map<String, dynamic> d;
  final VoidCallback onApprove;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final mine = d['mine'] == true;
    return Container(
      key: Key('draft-${d['id']}'),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DeskColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${d['title']}',
            style: const TextStyle(
              color: DeskColors.text,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${d['summary']}',
            style: const TextStyle(color: DeskColors.text),
          ),
          const SizedBox(height: 4),
          SelectableText(
            '${d['officialUrl']}',
            style: const TextStyle(color: DeskColors.amber),
          ),
          const SizedBox(height: 4),
          Text(
            '${opsExams[d['examCode']] ?? d['examCode']} · ${alertKinds[d['kind']] ?? d['kind']} · written ${deskAgo('${d['createdAt']}')}${mine ? ' by you' : ''}',
            style: const TextStyle(color: DeskColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DeskButton(
                key: Key('draft-${d['id']}-approve'),
                label: 'Approve and publish',
                onPressed: mine ? null : onApprove,
              ),
              TextButton(
                key: Key('draft-${d['id']}-discard'),
                onPressed: onDiscard,
                child: const Text('Discard'),
              ),
              if (mine)
                const Text(
                  'Someone else must approve your alert.',
                  style: TextStyle(color: DeskColors.muted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComposeAlert extends ConsumerStatefulWidget {
  const _ComposeAlert();
  @override
  ConsumerState<_ComposeAlert> createState() => _ComposeAlertState();
}

class _ComposeAlertState extends ConsumerState<_ComposeAlert> {
  String _exam = deskExams.keys.first;
  String _kind = 'notification';
  final _title = TextEditingController();
  final _summary = TextEditingController();
  final _url = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _summary.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final url = _url.text.trim();
    if (_title.text.trim().length < 5 || _summary.text.trim().length < 10) {
      setState(() => _error = 'Write a title (5+) and a summary (10+).');
      return;
    }
    if (!url.startsWith('https://')) {
      setState(() => _error = 'Link the official page (https://).');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(hmApiProvider)
          .createAlertDraft(
            examCode: _exam,
            kind: _kind,
            title: _title.text.trim(),
            summary: _summary.text.trim(),
            officialUrl: url,
          );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      setState(() {
        _busy = false;
        _error = _err(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: const Text('Write an Exam Alert'),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _exam,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Exam'),
                    items: [
                      for (final e in opsExams.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => setState(() => _exam = v ?? _exam),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _kind,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kind'),
                    items: [
                      for (final k in alertKinds.entries)
                        DropdownMenuItem(value: k.key, child: Text(k.value)),
                    ],
                    onChanged: (v) => setState(() => _kind = v ?? _kind),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('alert-title'),
              controller: _title,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              key: const Key('alert-summary'),
              controller: _summary,
              maxLength: 600,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'Summary'),
            ),
            TextField(
              key: const Key('alert-url'),
              controller: _url,
              decoration: const InputDecoration(
                labelText: 'Official page (required)',
                hintText: 'https://www.tnpsc.gov.in/…',
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(HmSpace.lg),
              decoration: BoxDecoration(
                color: DeskColors.raised,
                borderRadius: BorderRadius.circular(HmRadius.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HmPicture(HmPic.logo, width: 28, height: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _title.text.isEmpty ? 'Alert title' : _title.text,
                          style: const TextStyle(
                            color: DeskColors.text,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _summary.text.isEmpty
                              ? 'The summary shows here, as on the phone.'
                              : _summary.text,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: DeskColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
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
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('alert-save'),
        onPressed: _busy ? null : _save,
        child: const Text('Send for approval'),
      ),
    ],
  );
}

/// Design 28.
class FlagsScreen extends ConsumerWidget {
  const FlagsScreen({super.key, required this.isAdmin});
  final bool isAdmin;

  Future<void> _flag(
    BuildContext context,
    WidgetRef ref,
    String key,
    bool v,
  ) async {
    final messenger = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).setFlag(key, v);
      ref.invalidate(flagsProvider);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  Future<void> _switch(
    BuildContext context,
    WidgetRef ref,
    String key,
    bool on,
  ) async {
    String? reason;
    if (on) {
      reason = await showDialog<String>(
        context: context,
        builder: (_) => const _ReasonPrompt(),
      );
      if (reason == null) return;
    }
    if (!context.mounted) return;
    final messenger = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).setSwitch(key, on, reason: reason);
      ref.invalidate(flagsProvider);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(flagsProvider);
    final q = ref.watch(flagsSearchProvider);
    final flags = [
      for (final x in deskItemsOf(f.value?['flags']))
        if (matchesSearch(q, [
          x['key'],
          x['description'],
          x['effect'],
          x['group'],
        ]))
          x,
    ];
    final switches = [
      for (final x in deskItemsOf(f.value?['switches']))
        if (matchesSearch(q, [
          x['key'],
          x['description'],
          x['effect'],
          x['group'],
        ]))
          x,
    ];
    return DeskPage(
      title: 'Flags and switches',
      subtitle:
          'Turn features on or off. Emergency switches pause games or the store at once.',
      pic: HmPic.meyThink,
      onRefresh: () async {
        ref
          ..invalidate(flagsProvider)
          ..invalidate(appUpdatesProvider)
          ..invalidate(settingsProvider);
      },
      actions: const [DeskTourButton(tour: flagsTour)],
      children: [
        DeskTourGate(
          tour: flagsTour,
          child: DeskCard(
            child: DeskSearchField(
              key: const Key('flags-search'),
              label: 'Search flags, switches and settings',
              width: 420,
              initial: q,
              onChanged: (v) => ref.read(flagsSearchProvider.notifier).set(v),
            ),
          ),
        ),
        f.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(flagsProvider),
          ),
          data: (_) => DeskGrid(
            children: [
              DeskCard(
                title: 'Emergency switches',
                child: Column(
                  children: [
                    for (final s in switches)
                      SwitchListTile(
                        key: Key('switch-${s['key']}'),
                        value: s['on'] == true,
                        activeThumbColor: DeskColors.danger,
                        title: Text('${s['description']}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s['on'] == true
                                  ? 'On: ${s['reason'] ?? ''}'
                                  : '${s['key']}',
                            ),
                            Text('${s['effect']}'),
                            Text(
                              changedLine(s),
                              style: const TextStyle(fontSize: 12),
                            ),
                            enforcedBadge(s),
                            TextButton(
                              key: Key('history-switch-${s['key']}'),
                              onPressed: () => showChangesDialog(
                                context,
                                ref,
                                'switch',
                                '${s['key']}',
                              ),
                              child: const Text('History'),
                            ),
                          ],
                        ),
                        onChanged: (v) =>
                            _switch(context, ref, '${s['key']}', v),
                      ),
                  ],
                ),
              ),
              DeskCard(
                title: 'Feature flags',
                subtitle: isAdmin
                    ? 'Only Admins change flags. Money flags are locked.'
                    : 'Only Admins change flags.',
                child: Column(
                  children: [
                    if (flags.isEmpty)
                      const Text('No flag matches your search.'),
                    for (final g in groupItems(flags).entries) ...[
                      GroupHeading(g.key),
                      for (final x in g.value)
                        SwitchListTile(
                          key: Key('flag-${x['key']}'),
                          value: x['enabled'] == true,
                          title: Text('${x['key']}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                x['locked'] == true
                                    ? '${x['description']} (Founder approval required)'
                                    : '${x['description']}',
                              ),
                              Text('${x['effect']}'),
                              Text(
                                changedLine(x),
                                style: const TextStyle(fontSize: 12),
                              ),
                              enforcedBadge(x),
                              TextButton(
                                key: Key('history-flag-${x['key']}'),
                                onPressed: () => showChangesDialog(
                                  context,
                                  ref,
                                  'flag',
                                  '${x['key']}',
                                ),
                                child: const Text('History'),
                              ),
                            ],
                          ),
                          secondary: x['locked'] == true
                              ? const Icon(Icons.lock_outline_rounded)
                              : null,
                          onChanged: isAdmin && x['locked'] != true
                              ? (v) => _flag(context, ref, '${x['key']}', v)
                              : null,
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        AppUpdatesCard(isAdmin: isAdmin),
        SettingsCard(isAdmin: isAdmin),
      ],
    );
  }
}

class _ReasonPrompt extends StatefulWidget {
  const _ReasonPrompt();
  @override
  State<_ReasonPrompt> createState() => _ReasonPromptState();
}

class _ReasonPromptState extends State<_ReasonPrompt> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: const Text('Why are you turning this on?'),
    content: TextField(
      key: const Key('switch-reason'),
      controller: _c,
      decoration: const InputDecoration(hintText: 'At least 5 characters'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_c.text.trim().length >= 5) {
            Navigator.pop(context, _c.text.trim());
          }
        },
        child: const Text('Turn on'),
      ),
    ],
  );
}

// ------------------------------------------------------------------ audit log (design 36)

class AuditLogScreen extends ConsumerStatefulWidget {
  const AuditLogScreen({super.key});
  @override
  ConsumerState<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends ConsumerState<AuditLogScreen> {
  final _action = TextEditingController();
  String? _severity;
  final _rows = <Map<String, dynamic>>[];
  String? _next;
  bool _loading = false;
  Object? _error;
  final _open = <String>{};

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  @override
  void dispose() {
    _action.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(hmApiProvider)
          .searchAudit(
            q: _action.text.trim().isEmpty ? null : _action.text.trim(),
            severity: _severity,
            before: reset ? null : _next,
          );
      setState(() {
        if (reset) _rows.clear();
        _rows.addAll([
          for (final r in (page['items'] as List? ?? const []))
            if (r is Map) r.cast<String, dynamic>(),
        ]);
        _next = page['nextBefore'] as String?;
      });
    } on Object catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(deskExamsProvider); // every track, not only TNPSC
    final err = _error;
    return DeskPage(
      title: 'Audit log',
      subtitle:
          'Every staff and system action, newest first. Read-only: nothing here can be edited or deleted.',
      pic: HmPic.meyReading,
      onRefresh: () => _load(reset: true),
      actions: [
        DeskButton(
          key: const Key('audit-export'),
          label: 'Export CSV',
          icon: Icons.copy_rounded,
          primary: false,
          onPressed: _rows.isEmpty
              ? null
              : () async {
                  final messenger = HmToast.of(context);
                  try {
                    final out = await ref
                        .read(hmApiProvider)
                        .exportAudit(
                          q: _action.text.trim().isEmpty
                              ? null
                              : _action.text.trim(),
                          severity: _severity,
                        );
                    await Clipboard.setData(
                      ClipboardData(text: '${out['csv']}'),
                    );
                    messenger.success(
                      'Copied ${out['rows']} rows${out['truncated'] == true ? ' (the newest 5,000)' : ''}. The export is in the log.',
                    );
                  } on Object catch (e) {
                    messenger.show(_err(e), kind: HmToastKind.error);
                  }
                },
        ),
      ],
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 320,
              child: TextField(
                key: const Key('audit-action'),
                controller: _action,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search action, target or request id',
                  isDense: true,
                ),
                onSubmitted: (_) => _load(reset: true),
              ),
            ),
            for (final sv in [
              (null, 'All'),
              ('critical', 'Critical'),
              ('warning', 'Warning'),
              ('notice', 'Notice'),
              ('info', 'Info'),
            ])
              ChoiceChip(
                key: Key('audit-sev-${sv.$1}'),
                label: Text(sv.$2),
                selected: _severity == sv.$1,
                onSelected: (_) {
                  _severity = sv.$1;
                  _load(reset: true);
                },
              ),
            for (final p in [
              'role.',
              'auth.',
              'review.',
              'support.',
              'moderation.',
              'exam_alert.',
              'sticker',
            ])
              ActionChip(
                label: Text(p),
                onPressed: () {
                  _action.text = p;
                  _load(reset: true);
                },
              ),
          ],
        ),
        DeskCard(
          child: Column(
            children: [
              if (err != null)
                DeskState.error(
                  message: _err(err),
                  onAction: () => _load(reset: true),
                )
              else if (_rows.isEmpty && !_loading)
                const DeskState(message: 'No entries.')
              else
                for (final r in _rows)
                  _AuditRow(
                    r: r,
                    open: _open.contains(r['id']),
                    onTap: () => setState(
                      () => _open.contains(r['id'])
                          ? _open.remove(r['id'])
                          : _open.add('${r['id']}'),
                    ),
                  ),
              if (_loading) const DeskLoading(),
              if (_next != null && !_loading)
                TextButton(
                  key: const Key('audit-more'),
                  onPressed: _load,
                  child: const Text('Load older'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({required this.r, required this.open, required this.onTap});
  final Map<String, dynamic> r;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const enc = JsonEncoder.withIndent('  ');
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: DeskColors.border)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    deskIst('${r['at']}'),
                    style: const TextStyle(color: DeskColors.muted),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${r['action']}  ${r['target'] ?? ''}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DeskColors.text,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: DeskChip(
                    '${r['severity'] ?? 'info'}',
                    color: switch (r['severity']) {
                      'critical' => DeskColors.danger,
                      'warning' => DeskColors.warning,
                      'notice' => DeskColors.info,
                      _ => DeskColors.muted,
                    },
                  ),
                ),
                Flexible(
                  child: Text(
                    '${r['actorEmail'] ?? (r['actorId'] == null ? 'system' : 'user')} · ${r['actorRole']}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: DeskColors.muted),
                  ),
                ),
                Icon(
                  open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  color: DeskColors.muted,
                ),
              ],
            ),
            if (open)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(HmSpace.md),
                decoration: BoxDecoration(
                  color: DeskColors.raised,
                  borderRadius: BorderRadius.circular(HmRadius.sm),
                ),
                child: SelectableText(
                  'device: ${r['userAgent'] ?? 'unknown'} · network ${r['ipHash'] ?? 'unknown'} · request ${r['requestId'] ?? '–'}\nbefore: ${enc.convert(r['before'])}\nafter: ${enc.convert(r['after'])}',
                  style: const TextStyle(
                    color: DeskColors.text,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

List<Map<String, dynamic>> deskItemsOf(Object? v) => [
  for (final i in (v as List? ?? const []))
    if (i is Map) i.cast<String, dynamic>(),
];
