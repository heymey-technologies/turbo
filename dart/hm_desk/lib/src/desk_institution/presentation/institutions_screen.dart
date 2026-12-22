// Institutions (plan v2 Phase 8). ADMIN sees every institution and manages plans, admins and status. An INSTITUTION_ADMIN
// sees only their own institution(s), with batches, codes, seat usage and progress. The server checks every call again:
// hiding a button here is never the security.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

final deskInstitutionsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>(
      (ref) => ref.watch(hmApiProvider).deskInstitutions(),
    );

final deskInstitutionProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).deskInstitution(id),
    );

typedef BatchKey = ({String institutionId, String batchId});

final deskBatchProgressProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, BatchKey>(
      (ref, k) => ref
          .watch(hmApiProvider)
          .deskBatchProgress(k.institutionId, k.batchId),
    );

/// The institution open on the page, or null for the list.
final openInstitutionProvider = NotifierProvider<_Open<String>, String?>(
  _Open.new,
);
final openBatchProvider = NotifierProvider<_Open<BatchKey>, BatchKey?>(
  _Open.new,
);

class _Open<T> extends Notifier<T?> {
  @override
  T? build() => null;
  // ignore: use_setters_to_change_properties
  void set(T? v) => state = v;
}

String _msg(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';
String _rupees(num paise) =>
    '₹${(paise / 100).toStringAsFixed(paise % 100 == 0 ? 0 : 2)}';
String _day(String iso) => iso.length >= 10 ? iso.substring(0, 10) : iso;
List<Map<String, dynamic>> _list(Object? v) => [
  for (final x in (v as List? ?? const []))
    if (x is Map) Map<String, dynamic>.from(x),
];

Future<void> _run(
  BuildContext context,
  Future<Object?> Function() action,
  void Function() done,
) async {
  try {
    await action();
    done();
  } on Object catch (e) {
    if (!context.mounted) return;
    HmToast.error(context, _msg(e));
  }
}

Future<bool> _confirm(
  BuildContext context,
  String title,
  String body,
  String yes,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => HmDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            key: const Key('confirm-no'),
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm-yes'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    ) ==
    true;

class InstitutionsScreen extends ConsumerWidget {
  const InstitutionsScreen({super.key, required this.isAdmin});

  /// ADMIN role. The server enforces it; this only decides which buttons to show.
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batch = ref.watch(openBatchProvider);
    final open = ref.watch(openInstitutionProvider);
    if (open != null && batch != null && batch.institutionId == open) {
      return _ProgressView(k: batch, isAdmin: isAdmin);
    }
    if (open != null) return _DetailView(id: open, isAdmin: isAdmin);
    return _ListView(isAdmin: isAdmin);
  }
}

class _ListView extends ConsumerWidget {
  const _ListView({required this.isAdmin});
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskInstitutionsProvider);
    final items = _list(data.value?['items']);
    // A person who runs one institution lands straight on it.
    if (!isAdmin && items.length == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && ref.read(openInstitutionProvider) == null) {
          ref
              .read(openInstitutionProvider.notifier)
              .set(items.first['id'] as String);
        }
      });
    }
    int sum(String k) =>
        items.fold(0, (n, i) => n + ((i[k] as num?)?.toInt() ?? 0));
    return DeskPage(
      title: 'Institutions',
      subtitle: isAdmin
          ? 'Schools, colleges and coaching centres with seat plans. Learners share progress only after they agree.'
          : 'Your institute: batches, invite codes, seats and the progress learners chose to share.',
      pic: HmPic.meySquad,
      onRefresh: () async => ref.invalidate(deskInstitutionsProvider),
      actions: [
        if (isAdmin)
          DeskButton(
            key: const Key('inst-new'),
            label: 'New institution',
            icon: Icons.add_rounded,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const _NewInstitution(),
            ).then((_) => ref.invalidate(deskInstitutionsProvider)),
          ),
      ],
      stats: [
        DeskStat(
          label: 'Institutions',
          value: data.hasValue ? '${items.length}' : '–',
          icon: Icons.school_outlined,
        ),
        DeskStat(
          label: 'Seats in plans now',
          value: data.hasValue ? '${sum('seatsTotal')}' : '–',
          icon: Icons.event_seat_outlined,
        ),
        DeskStat(
          label: 'Seats taken',
          value: data.hasValue ? '${sum('seatsUsed')}' : '–',
          icon: Icons.person_outline_rounded,
        ),
      ],
      children: [
        DeskCard(
          title: 'All institutions',
          child: data.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: _msg(e),
              onAction: () => ref.invalidate(deskInstitutionsProvider),
            ),
            data: (_) => items.isEmpty
                ? const DeskState(message: 'No institutions yet.')
                : Column(
                    children: [
                      for (final i in items)
                        DeskRow(
                          key: Key('inst-${i['id']}'),
                          title: '${i['name']}',
                          subtitle:
                              '${i['type']} · ${i['batches']} batches · ${i['seatsUsed']} of ${i['seatsTotal']} seats taken',
                          chip: DeskChip(
                            i['status'] == 'active' ? 'Active' : 'Paused',
                            color: i['status'] == 'active'
                                ? DeskColors.success
                                : DeskColors.amber,
                          ),
                          onTap: () => ref
                              .read(openInstitutionProvider.notifier)
                              .set(i['id'] as String),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _DetailView extends ConsumerWidget {
  const _DetailView({required this.id, required this.isAdmin});
  final String id;
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskInstitutionProvider(id));
    void refresh() {
      ref.invalidate(deskInstitutionProvider(id));
      ref.invalidate(deskInstitutionsProvider);
    }

    final api = ref.read(hmApiProvider);
    final d = data.value;
    final inst = d == null
        ? const <String, dynamic>{}
        : Map<String, dynamic>.from(d['institution'] as Map);
    final suspended = inst['status'] == 'suspended';
    return DeskPage(
      title: '${inst['name'] ?? 'Institution'}',
      subtitle: d == null
          ? 'Loading'
          : '${inst['type']} · ${inst['contactName']} · ${inst['contactEmail']}',
      pic: HmPic.meySquad,
      onRefresh: () async => refresh(),
      actions: [
        DeskButton(
          key: const Key('inst-back'),
          label: 'All institutions',
          icon: Icons.arrow_back_rounded,
          primary: false,
          onPressed: () => ref.read(openInstitutionProvider.notifier).set(null),
        ),
        if (isAdmin && d != null)
          DeskButton(
            key: const Key('inst-suspend'),
            label: suspended ? 'Reactivate' : 'Pause new joins',
            icon: suspended ? Icons.play_arrow_rounded : Icons.pause_rounded,
            primary: false,
            onPressed: () async {
              if (!await _confirm(
                context,
                suspended
                    ? 'Reactivate this institution?'
                    : 'Pause this institution?',
                suspended
                    ? 'Learners can join with its codes again.'
                    : 'No one new can join. Current seats keep working.',
                suspended ? 'Reactivate' : 'Pause',
              )) {
                return;
              }
              if (context.mounted) {
                await _run(
                  context,
                  () => api.updateDeskInstitution(id, {
                    'status': suspended ? 'active' : 'suspended',
                  }),
                  refresh,
                );
              }
            },
          ),
      ],
      stats: d == null
          ? const []
          : [
              DeskStat(
                label: 'Seats taken',
                value: '${inst['seatsUsed']} of ${inst['seatsTotal']}',
                icon: Icons.event_seat_outlined,
                sub: 'In plans active now',
              ),
              DeskStat(
                label: 'Batches',
                value: '${inst['batches']}',
                icon: Icons.groups_outlined,
              ),
            ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(message: _msg(e), onAction: refresh),
          data: (d) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BatchesCard(
                id: id,
                batches: _list(d['batches']),
                suspended: suspended && !isAdmin,
                onChanged: refresh,
              ),
              const SizedBox(height: 20),
              _PlansCard(
                id: id,
                plans: _list(d['seatPlans']),
                isAdmin: isAdmin,
                onChanged: refresh,
              ),
              const SizedBox(height: 20),
              _InvitesCard(id: id, isAdmin: isAdmin),
              if (isAdmin) ...[
                const SizedBox(height: 20),
                _AdminsCard(
                  id: id,
                  admins: _list(d['admins']),
                  onChanged: refresh,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BatchesCard extends ConsumerWidget {
  const _BatchesCard({
    required this.id,
    required this.batches,
    required this.suspended,
    required this.onChanged,
  });
  final String id;
  final List<Map<String, dynamic>> batches;
  final bool suspended;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.read(hmApiProvider);
    return DeskCard(
      key: const Key('batches-card'),
      title: 'Batches and invite codes',
      subtitle: suspended
          ? 'This institution is paused. You can look but not change.'
          : 'Learners join a batch with its code and choose whether to share progress.',
      trailing: suspended
          ? null
          : DeskButton(
              key: const Key('batch-new'),
              label: 'New batch',
              icon: Icons.add_rounded,
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _NewBatch(institutionId: id),
              ).then((_) => onChanged()),
            ),
      child: batches.isEmpty
          ? const DeskState(message: 'No batches yet.')
          : Column(
              children: [
                for (final b in batches)
                  Padding(
                    key: Key('batch-${b['id']}'),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: 260,
                          child: DeskRow(
                            title: '${b['name']}',
                            subtitle:
                                '${b['examCode']}${b['examDate'] != null ? ' · exam ${b['examDate']}' : ''} · ${b['learners']} learners',
                            chip: b['archived'] == true
                                ? const DeskChip(
                                    'Archived',
                                    color: DeskColors.muted,
                                  )
                                : null,
                          ),
                        ),
                        if (b['inviteCode'] != null)
                          SelectableText(
                            '${b['inviteCode']}',
                            key: Key('code-${b['id']}'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                            ),
                          ),
                        DeskButton(
                          key: Key('progress-${b['id']}'),
                          label: 'Progress',
                          icon: Icons.insights_outlined,
                          primary: false,
                          onPressed: () =>
                              ref.read(openBatchProvider.notifier).set((
                                institutionId: id,
                                batchId: b['id'] as String,
                              )),
                        ),
                        if (!suspended && b['archived'] != true) ...[
                          DeskButton(
                            key: Key('rotate-${b['id']}'),
                            label: 'New code',
                            icon: Icons.autorenew_rounded,
                            primary: false,
                            onPressed: () async {
                              if (!await _confirm(
                                context,
                                'Make a new code?',
                                'The old code stops working at once.',
                                'New code',
                              )) {
                                return;
                              }
                              if (context.mounted) {
                                await _run(
                                  context,
                                  () => api.rotateDeskBatchInvite(
                                    id,
                                    b['id'] as String,
                                  ),
                                  onChanged,
                                );
                              }
                            },
                          ),
                          DeskButton(
                            key: Key('archive-${b['id']}'),
                            label: 'Archive',
                            icon: Icons.archive_outlined,
                            primary: false,
                            onPressed: () async {
                              if (!await _confirm(
                                context,
                                'Archive this batch?',
                                'Its invite code stops working. Learners already in it stay.',
                                'Archive',
                              )) {
                                return;
                              }
                              if (context.mounted) {
                                await _run(
                                  context,
                                  () => api.updateDeskBatch(
                                    id,
                                    b['id'] as String,
                                    {'archived': true},
                                  ),
                                  onChanged,
                                );
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _PlansCard extends ConsumerWidget {
  const _PlansCard({
    required this.id,
    required this.plans,
    required this.isAdmin,
    required this.onChanged,
  });
  final String id;
  final List<Map<String, dynamic>> plans;
  final bool isAdmin;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.read(hmApiProvider);
    return DeskCard(
      key: const Key('plans-card'),
      title: 'Seat plans',
      subtitle: isAdmin
          ? 'Record a plan after the institution has paid by invoice. Seats give learners Pro until the plan ends.'
          : 'Only HeyMey Admins change seat plans.',
      trailing: isAdmin
          ? DeskButton(
              key: const Key('plan-new'),
              label: 'Add seat plan',
              icon: Icons.add_rounded,
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _NewPlan(institutionId: id),
              ).then((_) => onChanged()),
            )
          : null,
      child: plans.isEmpty
          ? const DeskState(
              message:
                  'No seat plans yet. Learners cannot join until one is added.',
            )
          : Column(
              children: [
                for (final p in plans)
                  DeskRow(
                    key: Key('plan-${p['id']}'),
                    title: '${p['seatsUsed']} of ${p['seats']} seats taken',
                    subtitle:
                        '${_day('${p['startsAt']}')} to ${_day('${p['endsAt']}')} · ${_rupees((p['pricePaise'] as num?) ?? 0)} · ${p['paidVia']} ${p['paymentRef'] ?? ''}',
                    chip: DeskChip(
                      p['status'] == 'active' ? 'Active' : 'Cancelled',
                      color: p['status'] == 'active'
                          ? DeskColors.success
                          : DeskColors.muted,
                    ),
                    trailing: null,
                    leading: isAdmin && p['status'] == 'active'
                        ? IconButton(
                            key: Key('plan-cancel-${p['id']}'),
                            tooltip: 'Cancel this plan',
                            icon: const Icon(Icons.cancel_outlined),
                            onPressed: () async {
                              if (!await _confirm(
                                context,
                                'Cancel this seat plan?',
                                'Every learner on it loses their institute seat and its Pro. This cannot be undone.',
                                'Cancel plan',
                              )) {
                                return;
                              }
                              if (context.mounted) {
                                await _run(
                                  context,
                                  () => api.cancelDeskSeatPlan(
                                    id,
                                    p['id'] as String,
                                  ),
                                  onChanged,
                                );
                              }
                            },
                          )
                        : null,
                  ),
              ],
            ),
    );
  }
}

class _AdminsCard extends ConsumerWidget {
  const _AdminsCard({
    required this.id,
    required this.admins,
    required this.onChanged,
  });
  final String id;
  final List<Map<String, dynamic>> admins;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.read(hmApiProvider);
    return DeskCard(
      key: const Key('admins-card'),
      title: 'Institution admins',
      subtitle: 'They see only this institution.',
      trailing: DeskButton(
        key: const Key('admin-add'),
        label: 'Add admin',
        icon: Icons.person_add_alt_1_rounded,
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => _AddAdmin(institutionId: id),
        ).then((_) => onChanged()),
      ),
      child: admins.isEmpty
          ? const DeskState(message: 'No admins yet.')
          : Column(
              children: [
                for (final a in admins)
                  DeskRow(
                    key: Key('admin-${a['userId']}'),
                    title: '${a['email'] ?? a['userId']}',
                    subtitle: 'Since ${_day('${a['grantedAt']}')}',
                    leading: IconButton(
                      key: Key('admin-remove-${a['userId']}'),
                      tooltip: 'Remove access',
                      icon: const Icon(Icons.person_remove_outlined),
                      onPressed: () async {
                        if (!await _confirm(
                          context,
                          'Remove this admin?',
                          'They lose access to this institution.',
                          'Remove',
                        )) {
                          return;
                        }
                        if (context.mounted) {
                          await _run(
                            context,
                            () => api.removeDeskInstitutionAdmin(
                              id,
                              a['userId'] as String,
                            ),
                            onChanged,
                          );
                        }
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ProgressView extends ConsumerWidget {
  const _ProgressView({required this.k, required this.isAdmin});
  final BatchKey k;
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskBatchProgressProvider(k));
    final api = ref.read(hmApiProvider);
    void refresh() => ref.invalidate(deskBatchProgressProvider(k));
    final p = data.value;
    final rows = _list(p?['rows']);
    return DeskPage(
      title: p == null ? 'Batch progress' : '${p['batchName']}',
      subtitle:
          'Only learners who agreed to share appear here, by display name. Study hours are for this week (Monday to Sunday, IST).',
      pic: HmPic.meySquad,
      onRefresh: () async => refresh(),
      actions: [
        DeskButton(
          key: const Key('progress-back'),
          label: 'Back',
          icon: Icons.arrow_back_rounded,
          primary: false,
          onPressed: () => ref.read(openBatchProvider.notifier).set(null),
        ),
        DeskButton(
          key: const Key('progress-export'),
          label: 'Export CSV',
          icon: Icons.download_rounded,
          onPressed: () async {
            try {
              final out = await api.exportDeskBatchProgress(
                k.institutionId,
                k.batchId,
              );
              if (!context.mounted) return;
              await showDialog<void>(
                context: context,
                builder: (_) => _CsvDialog(
                  filename: '${out['filename']}',
                  csv: '${out['csv']}',
                ),
              );
            } on Object catch (e) {
              if (context.mounted) {
                HmToast.error(context, _msg(e));
              }
            }
          },
        ),
      ],
      stats: p == null
          ? const []
          : [
              DeskStat(
                label: 'Learners sharing',
                value: '${p['learners']}',
                icon: Icons.groups_outlined,
              ),
              DeskStat(
                label: 'Studied this week',
                value: '${p['activeLearners']}',
                icon: Icons.local_fire_department_outlined,
              ),
              DeskStat(
                label: 'Study hours',
                value: '${p['studyHoursWeek']}',
                icon: Icons.timer_outlined,
              ),
              DeskStat(
                label: 'Lamps lit',
                value: '${p['lampsLit']}',
                icon: Icons.lightbulb_outline_rounded,
              ),
              DeskStat(
                label: 'Mock average',
                value: p['mockAveragePercent'] == null
                    ? '–'
                    : '${p['mockAveragePercent']}%',
                icon: Icons.fact_check_outlined,
              ),
            ],
      children: [
        DeskCard(
          title: 'Learners',
          child: data.when(
            loading: () => const DeskLoading(),
            error: (e, _) =>
                DeskState.error(message: _msg(e), onAction: refresh),
            data: (_) => rows.isEmpty
                ? const DeskState(
                    message: 'No learner has joined and agreed to share yet.',
                  )
                : Column(
                    children: [
                      for (final r in rows)
                        DeskRow(
                          key: Key('learner-${r['seatId']}'),
                          title: '${r['displayName']}',
                          subtitle:
                              '${r['studyMinutesWeek']} min this week · ${r['lampsLit']} lamps · ${r['mocksTaken']} mocks'
                              '${r['mockAveragePercent'] != null ? ' · average ${r['mockAveragePercent']}%' : ''}',
                          leading: IconButton(
                            key: Key('seat-remove-${r['seatId']}'),
                            tooltip: 'Remove this learner',
                            icon: const Icon(Icons.person_remove_outlined),
                            onPressed: () async {
                              if (!await _confirm(
                                context,
                                'Remove this learner?',
                                'They stop sharing and lose the Pro from this seat.',
                                'Remove',
                              )) {
                                return;
                              }
                              if (context.mounted) {
                                await _run(
                                  context,
                                  () => api.removeDeskSeat(
                                    k.institutionId,
                                    r['seatId'] as String,
                                  ),
                                  refresh,
                                );
                              }
                            },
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

class _CsvDialog extends StatelessWidget {
  const _CsvDialog({required this.filename, required this.csv});
  final String filename;
  final String csv;

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text(filename),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: SelectableText(
          csv,
          key: const Key('csv-text'),
          style: const TextStyle(fontFamily: 'monospace'),
        ),
      ),
    ),
    actions: [
      TextButton(
        key: const Key('csv-copy'),
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: csv));
          if (context.mounted) {
            HmToast.success(context, 'Copied. Paste it into a spreadsheet.');
          }
        },
        child: const Text('Copy'),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Close'),
      ),
    ],
  );
}

/// A small form dialog: labelled fields, an error line, Save. [submit] returns normally on success.
class _Form extends StatefulWidget {
  const _Form({
    required this.title,
    required this.fields,
    required this.submit,
    this.hint,
    this.type,
  });
  final String title;
  final String? hint;
  final List<(String key, String label)> fields;
  final Future<void> Function(Map<String, String> values) submit;
  final Widget Function(
    void Function(void Function()) set,
    String? value,
    ValueChanged<String?> change,
  )?
  type;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final Map<String, TextEditingController> _c = {
    for (final f in widget.fields) f.$1: TextEditingController(),
  };
  String? _error;
  bool _busy = false;
  String? _typeValue;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text(widget.title),
    content: SingleChildScrollView(
      child: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.hint != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(widget.hint!),
              ),
            if (widget.type != null)
              widget.type!(setState, _typeValue, (v) => _typeValue = v),
            for (final f in widget.fields)
              TextField(
                key: Key('form-${f.$1}'),
                controller: _c[f.$1],
                decoration: InputDecoration(labelText: f.$2),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  key: const Key('form-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('form-save'),
        onPressed: _busy
            ? null
            : () async {
                setState(() {
                  _busy = true;
                  _error = null;
                });
                try {
                  await widget.submit({
                    for (final e in _c.entries) e.key: e.value.text.trim(),
                    'type': ?_typeValue,
                  });
                  if (context.mounted) Navigator.of(context).pop();
                } on Object catch (e) {
                  if (mounted) {
                    setState(() {
                      _busy = false;
                      _error = _msg(e);
                    });
                  }
                }
              },
        child: Text(_busy ? 'Saving' : 'Save'),
      ),
    ],
  );
}

class _NewInstitution extends ConsumerWidget {
  const _NewInstitution();
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Form(
    title: 'New institution',
    hint:
        'The contact is emailed a set-up link as the institution administrator. The link works once and expires in 7 days.',
    fields: const [
      ('name', 'Name'),
      ('contactName', 'Administrator contact'),
      ('contactEmail', 'Administrator email'),
      ('contactPhone', 'Contact phone (optional)'),
      ('seats', 'Seats (optional)'),
      ('seatsEnd', 'Plan ends, YYYY-MM-DD (needed with seats)'),
      ('invoiceRef', 'Invoice reference (needed with seats)'),
      ('mentorEmail', 'Teacher or mentor email (optional)'),
    ],
    type: (set, value, change) => DropdownButtonFormField<String>(
      key: const Key('form-type'),
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Type'),
      items: [
        for (final t in ['school', 'college', 'coaching'])
          DropdownMenuItem(value: t, child: Text(t)),
      ],
      onChanged: (v) => set(() => change(v)),
    ),
    submit: (v) async {
      if (v['type'] == null) {
        throw const HmApiException(
          'VALIDATION_FAILED',
          'Choose school, college or coaching.',
        );
      }
      final seats = int.tryParse(v['seats'] ?? '');
      DateTime? end;
      if (seats != null) {
        end = DateTime.tryParse(v['seatsEnd'] ?? '');
        if (end == null || (v['invoiceRef'] ?? '').length < 2) {
          throw const HmApiException(
            'VALIDATION_FAILED',
            'For seats, add an end date like 2027-11-30 and an invoice reference.',
          );
        }
      }
      final today = DateTime.now().toUtc();
      await ref.read(hmApiProvider).onboardDeskInstitution({
        'name': v['name'],
        'type': v['type'],
        'contactName': v['contactName'],
        'contactEmail': v['contactEmail'],
        if ((v['contactPhone'] ?? '').isNotEmpty)
          'contactPhone': v['contactPhone'],
        if (seats != null && end != null)
          'seatPlan': {
            'seats': seats,
            'startsAt': DateTime.utc(
              today.year,
              today.month,
              today.day,
            ).toIso8601String(),
            'endsAt': end.toUtc().toIso8601String(),
            'invoiceRef': v['invoiceRef'],
          },
        if ((v['mentorEmail'] ?? '').isNotEmpty)
          'mentors': [
            {'email': v['mentorEmail']},
          ],
      });
    },
  );
}

class _NewBatch extends ConsumerWidget {
  const _NewBatch({required this.institutionId});
  final String institutionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Form(
    title: 'New batch',
    hint:
        'The exam track is the track code, for example tnpsc-group-4. A first invite code is made for you.',
    fields: const [
      ('name', 'Batch name'),
      ('examCode', 'Exam track code'),
      ('examDate', 'Exam date, YYYY-MM-DD (optional)'),
    ],
    submit: (v) => ref.read(hmApiProvider).createDeskBatch(institutionId, {
      'name': v['name'],
      'examCode': v['examCode'],
      if ((v['examDate'] ?? '').isNotEmpty) 'examDate': v['examDate'],
    }),
  );
}

class _NewPlan extends ConsumerWidget {
  const _NewPlan({required this.institutionId});
  final String institutionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Form(
    title: 'Add seat plan',
    hint:
        'Enter this only after the invoice is paid. Leave the price empty to use seats times the default seat price from Settings.',
    fields: const [
      ('seats', 'Number of seats'),
      ('startsAt', 'Starts, YYYY-MM-DD'),
      ('endsAt', 'Ends, YYYY-MM-DD'),
      ('price', 'Total price in rupees (optional)'),
      ('invoiceRef', 'Invoice number'),
    ],
    submit: (v) {
      final seats = int.tryParse(v['seats'] ?? '');
      final start = DateTime.tryParse('${v['startsAt']}T00:00:00+05:30');
      final end = DateTime.tryParse('${v['endsAt']}T23:59:59+05:30');
      final rupees = (v['price'] ?? '').isEmpty
          ? null
          : double.tryParse(v['price']!);
      if (seats == null ||
          start == null ||
          end == null ||
          ((v['price'] ?? '').isNotEmpty && rupees == null)) {
        throw const HmApiException(
          'VALIDATION_FAILED',
          'Check the seats, the dates and the price.',
        );
      }
      return ref.read(hmApiProvider).createDeskSeatPlan(institutionId, {
        'seats': seats,
        'startsAt': start.toUtc().toIso8601String(),
        'endsAt': end.toUtc().toIso8601String(),
        if (rupees != null) 'pricePaise': (rupees * 100).round(),
        'invoiceRef': v['invoiceRef'],
      });
    },
  );
}

class _AddAdmin extends ConsumerWidget {
  const _AddAdmin({required this.institutionId});
  final String institutionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Form(
    title: 'Add institution admin',
    hint: 'They sign in to Desk with this email and see only this institution.',
    fields: const [('email', 'Email')],
    submit: (v) => ref
        .read(hmApiProvider)
        .addDeskInstitutionAdmin(institutionId, '${v['email']}'),
  );
}

// ---------------------------------------------------------------- onboarding invitations (r22)

final _onboardingProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).deskInstitutionOnboarding(id),
    );

class _InvitesCard extends ConsumerWidget {
  const _InvitesCard({required this.id, required this.isAdmin});
  final String id;
  final bool isAdmin;

  static const _status = {
    'not_invited': 'Nobody invited yet',
    'invited': 'Invited',
    'accepted': 'Accepted',
    'active': 'Active',
  };

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    Future<Map<String, dynamic>> Function() run,
    String done,
  ) async {
    final messenger = HmToast.of(context);
    try {
      final r = await run();
      ref.invalidate(_onboardingProvider(id));
      messenger.show(
        r['delivered'] == false
            ? 'Saved, but the email could not be sent. Try Resend.'
            : done,
        kind: HmToastKind.error,
      );
    } on Object catch (e) {
      messenger.show(_msg(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_onboardingProvider(id));
    final api = ref.read(hmApiProvider);
    return DeskCard(
      key: const Key('inst-invites'),
      title: 'Onboarding',
      subtitle:
          'Invitations are emailed with a single-use link that expires in 7 days.',
      trailing: data.hasValue
          ? DeskChip(
              _status['${data.value!['status']}'] ?? '${data.value!['status']}',
            )
          : null,
      child: data.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: _msg(e),
          onAction: () => ref.invalidate(_onboardingProvider(id)),
        ),
        data: (d) {
          final invites = [
            for (final i in (d['invites'] as List? ?? const []))
              if (i is Map) i.cast<String, dynamic>(),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (invites.isEmpty)
                const Text(
                  'No invitations yet.',
                  style: TextStyle(color: DeskColors.muted),
                ),
              for (final i in invites)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${i['email']}'),
                  subtitle: Text(
                    '${i['role'] == 'MENTOR' ? 'Mentor' : 'Administrator'} · ${i['status']} · sent ${i['sendCount']}× · expires ${_day('${i['expiresAt']}')}',
                  ),
                  trailing: Wrap(
                    children: [
                      if (i['status'] == 'invited' || i['status'] == 'expired')
                        TextButton(
                          key: Key('invite-${i['id']}-resend'),
                          onPressed: () => _act(
                            context,
                            ref,
                            () => api.resendDeskInstitutionInvite(
                              id,
                              '${i['id']}',
                            ),
                            'Sent again with a fresh link.',
                          ),
                          child: const Text('Resend'),
                        ),
                      if (i['status'] == 'invited' || i['status'] == 'expired')
                        TextButton(
                          key: Key('invite-${i['id']}-revoke'),
                          onPressed: () => _act(
                            context,
                            ref,
                            () => api.revokeDeskInstitutionInvite(
                              id,
                              '${i['id']}',
                            ),
                            'Invitation cancelled.',
                          ),
                          child: const Text('Revoke'),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              DeskButton(
                key: const Key('invite-new'),
                label: 'Invite someone',
                icon: Icons.mail_outline_rounded,
                primary: false,
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => _Form(
                    title: 'Invite someone',
                    fields: const [
                      ('email', 'Email'),
                      ('name', 'Name (optional)'),
                    ],
                    type: (set, value, change) =>
                        DropdownButtonFormField<String>(
                          initialValue: value,
                          decoration: const InputDecoration(labelText: 'Role'),
                          items: [
                            if (isAdmin)
                              const DropdownMenuItem(
                                value: 'INSTITUTION_ADMIN',
                                child: Text('Administrator'),
                              ),
                            const DropdownMenuItem(
                              value: 'MENTOR',
                              child: Text('Teacher or mentor'),
                            ),
                          ],
                          onChanged: (v) => set(() => change(v)),
                        ),
                    submit: (v) async {
                      if (v['type'] == null) {
                        throw const HmApiException(
                          'VALIDATION_FAILED',
                          'Choose a role.',
                        );
                      }
                      await api.inviteDeskInstitutionPerson(
                        id,
                        email: '${v['email']}',
                        role: '${v['type']}',
                        contactName: (v['name'] ?? '').isEmpty
                            ? null
                            : v['name'],
                      );
                    },
                  ),
                ).then((_) => ref.invalidate(_onboardingProvider(id))),
              ),
            ],
          );
        },
      ),
    );
  }
}
