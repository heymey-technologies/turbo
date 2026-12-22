// Finance (r22): payments with filters and paging, one payment in detail with its refunds, revenue, items that
// need a person, and a reconciliation of Razorpay records against the access learners hold. FINANCE or ADMIN.
// Refunds are asked of Razorpay by the server only. Nothing here ever sees a key.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';
import 'plans_card.dart';

String deskInr(num? paise) {
  if (paise == null) return '–';
  final v = paise / 100;
  return '₹${v.toStringAsFixed(paise % 100 == 0 ? 0 : 2)}';
}

String _err(Object e) => e is HmApiException
    ? (e.statusCode == 403
          ? 'Your role does not include this. Ask an Admin if you need it.'
          : e.message)
    : 'Something went wrong. Please try again.';

enum FinanceView { payments, revenue, attention, reconciliation, prices }

final financeRevenueProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).financeSummary(),
);
final financeAttentionProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>(
      (ref) => ref.watch(hmApiProvider).financeAttention(),
    );
final financeReconProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).financeReconciliation(),
);

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key, this.isAdmin = false});
  final bool isAdmin;
  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  FinanceView _view = FinanceView.payments;
  String? _status;
  String? _plan;
  DateTimeRange? _range;
  final _rows = <Map<String, dynamic>>[];
  String? _next;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load(reset: true));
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
          .financePayments(
            status: _status,
            plan: _plan,
            from: _range?.start.toUtc().toIso8601String(),
            to: _range?.end
                .add(const Duration(days: 1))
                .toUtc()
                .toIso8601String(),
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

  Future<void> _export() async {
    final messenger = HmToast.of(context);
    try {
      final out = await ref
          .read(hmApiProvider)
          .exportFinancePayments(
            from: _range?.start.toUtc().toIso8601String(),
            to: _range?.end.toUtc().toIso8601String(),
          );
      await Clipboard.setData(ClipboardData(text: '${out['csv']}'));
      messenger.success(
        'Copied ${out['rows']} payments as CSV. Paste into a sheet and save as ${out['filename']}.',
      );
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  Future<void> _open(Map<String, dynamic> p) async {
    final changed = await showHmSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DeskColors.surface,
      builder: (_) => _PaymentSheet(id: '${p['id']}'),
    );
    if (changed == true) unawaited(_load(reset: true));
  }

  @override
  Widget build(BuildContext context) {
    return DeskPage(
      title: 'Finance',
      subtitle:
          'Razorpay payments at the price learners see. Learners refund their first Pro themselves within 7 days (Sparks packs are not refundable); refunds here are for everything else and go through Razorpay from the server.',
      pic: HmPic.coin,
      onRefresh: () async {
        ref.invalidate(financeRevenueProvider);
        ref.invalidate(financeAttentionProvider);
        ref.invalidate(financeReconProvider);
        await _load(reset: true);
      },
      actions: [
        DeskButton(
          key: const Key('finance-export'),
          label: 'Copy as CSV',
          icon: Icons.copy_rounded,
          primary: false,
          onPressed: _export,
        ),
      ],
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in FinanceView.values)
              if (v != FinanceView.prices || widget.isAdmin)
                ChoiceChip(
                  key: Key('finance-view-${v.name}'),
                  label: Text(switch (v) {
                    FinanceView.payments => 'Payments',
                    FinanceView.revenue => 'Revenue',
                    FinanceView.attention => 'Needs attention',
                    FinanceView.reconciliation => 'Reconciliation',
                    FinanceView.prices => 'Prices',
                  }),
                  selected: _view == v,
                  onSelected: (_) => setState(() => _view = v),
                ),
          ],
        ),
        switch (_view) {
          FinanceView.payments => _payments(),
          FinanceView.revenue => _revenue(),
          FinanceView.attention => _attention(),
          FinanceView.reconciliation => _recon(),
          FinanceView.prices => PlansCard(isAdmin: widget.isAdmin),
        },
      ],
    );
  }

  Widget _payments() {
    return DeskCard(
      title: 'Payments',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (v, l) in const [
                (null, 'All'),
                ('paid', 'Paid'),
                ('pending', 'Waiting'),
                ('failed', 'Not completed'),
                ('refunded', 'Refunded'),
              ])
                ChoiceChip(
                  label: Text(l),
                  selected: _status == v,
                  onSelected: (_) {
                    _status = v;
                    unawaited(_load(reset: true));
                  },
                ),
              for (final (v, l) in const [
                (null, 'Any plan'),
                ('pro_', 'Pro'),
                ('exam', 'Exam Pass'),
                ('sparks', 'Sparks'),
              ])
                ChoiceChip(
                  label: Text(l),
                  selected: _plan == v,
                  onSelected: (_) {
                    _plan = v;
                    unawaited(_load(reset: true));
                  },
                ),
              ActionChip(
                key: const Key('finance-dates'),
                avatar: const Icon(Icons.date_range_rounded, size: 18),
                label: Text(
                  _range == null
                      ? 'Any date'
                      : '${_range!.start.toIso8601String().substring(0, 10)} to ${_range!.end.toIso8601String().substring(0, 10)}',
                ),
                onPressed: () async {
                  final r = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2026),
                    lastDate: DateTime.now().add(const Duration(days: 1)),
                  );
                  if (r != null) {
                    _range = r;
                    unawaited(_load(reset: true));
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_error != null)
            DeskState.error(
              message: _err(_error!),
              onAction: () => _load(reset: true),
            )
          else if (_rows.isEmpty && !_loading)
            const DeskState(message: 'No payments match.', pic: HmPic.meyThink)
          else
            for (final p in _rows)
              InkWell(
                key: Key('payment-${p['id']}'),
                onTap: () => unawaited(_open(p)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(switch (p['status']) {
                        'paid' => Icons.check_circle_outline,
                        'refunded' => Icons.undo_rounded,
                        'failed' => Icons.cancel_outlined,
                        _ => Icons.hourglass_empty_rounded,
                      }),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p['productTitle']}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              '${deskIst('${p['createdAt']}')} · ${p['email'] ?? 'no email'}',
                              style: const TextStyle(color: DeskColors.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            deskInr(p['amountPaise'] as num?),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${p['status']}',
                            style: const TextStyle(color: DeskColors.muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          if (_loading) const DeskLoading(),
          if (_next != null && !_loading)
            TextButton(
              key: const Key('finance-more'),
              onPressed: () => unawaited(_load()),
              child: const Text('Load more'),
            ),
        ],
      ),
    );
  }

  Widget _revenue() {
    final data = ref.watch(financeRevenueProvider);
    return DeskCard(
      title: 'Revenue, last 30 days',
      subtitle:
          'Kept is what was taken minus refunds. Razorpay\'s fee (about 2.36%) comes off at settlement.',
      child: data.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: _err(e),
          onAction: () => ref.invalidate(financeRevenueProvider),
        ),
        data: (d) {
          final lines = [
            for (final l in (d['lines'] as List? ?? const []))
              if (l is Map) l.cast<String, dynamic>(),
          ];
          if (lines.isEmpty) {
            return const DeskState(
              message: 'No paid payments in this range yet.',
            );
          }
          Widget kv(String k, num? v) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    k,
                    style: const TextStyle(color: DeskColors.muted),
                  ),
                ),
                Text(
                  deskInr(v),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          );
          return Column(
            children: [
              kv('Taken', d['grossPaise'] as num?),
              kv('Refunded', d['refundedPaise'] as num?),
              kv('Kept', d['keptPaise'] as num?),
              const Divider(),
              for (final l in lines)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${l['title']}'),
                  subtitle: Text('${l['count']} payments'),
                  trailing: Text(deskInr(l['keptPaise'] as num?)),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _attention() {
    final data = ref.watch(financeAttentionProvider);
    const names = {
      'pending_stuck': 'Waiting on Razorpay for over 30 minutes',
      'failed_recent': 'Failed in the last 7 days',
      'refund_failed': 'Refund not accepted by Razorpay',
    };
    return DeskCard(
      title: 'Needs attention',
      child: data.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: _err(e),
          onAction: () => ref.invalidate(financeAttentionProvider),
        ),
        data: (d) {
          final items = [
            for (final i in (d['items'] as List? ?? const []))
              if (i is Map) i.cast<String, dynamic>(),
          ];
          if (items.isEmpty) {
            return const DeskState(
              message: 'Nothing needs a person right now.',
              pic: HmPic.meyCheer,
            );
          }
          return Column(
            children: [
              for (final i in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${i['title']}'),
                  subtitle: Text(
                    '${names[i['kind']] ?? i['kind']} · ${deskIst('${i['at']}')}',
                  ),
                  trailing: Text(deskInr(i['amountPaise'] as num?)),
                  onTap: () => _open({'id': i['purchaseId']}),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _recon() {
    final data = ref.watch(financeReconProvider);
    return DeskCard(
      title: 'Razorpay records against learner access',
      subtitle:
          'Last 30 days. The webhook is the source of truth for both sides.',
      child: data.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: _err(e),
          onAction: () => ref.invalidate(financeReconProvider),
        ),
        data: (d) {
          final issues = [
            for (final i in (d['issues'] as List? ?? const []))
              if (i is Map) i.cast<String, dynamic>(),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${d['matched']} of ${d['checked']} payments match.',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              if (issues.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'No differences found.',
                    style: TextStyle(color: DeskColors.muted),
                  ),
                ),
              for (final i in issues)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${i['detail']}'),
                  subtitle: SelectableText('${i['orderId']}'),
                  onTap: () => _open({'id': i['purchaseId']}),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentSheet extends ConsumerStatefulWidget {
  const _PaymentSheet({required this.id});
  final String id;
  @override
  ConsumerState<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<_PaymentSheet> {
  Map<String, dynamic>? _d;
  Object? _error;
  bool _busy = false;
  String _reason = 'duplicate_charge';
  final _note = TextEditingController();
  final _amount = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _note.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final d = await ref.read(hmApiProvider).financePayment(widget.id);
      if (mounted) setState(() => _d = d);
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _refund() async {
    if (_note.text.trim().length < 5) {
      HmToast.warning(context, 'Write a note of at least 5 characters.');
      return;
    }
    final rupees = double.tryParse(_amount.text.trim());
    setState(() => _busy = true);
    try {
      await ref
          .read(hmApiProvider)
          .refundFinancePayment(
            widget.id,
            reason: _reason,
            note: _note.text.trim(),
            amountPaise: rupees == null ? null : (rupees * 100).round(),
          );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        HmToast.error(context, _err(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _error != null
            ? DeskState.error(
                message: _err(_error!),
                onAction: () => Navigator.pop(context),
              )
            : d == null
            ? const DeskLoading()
            : SingleChildScrollView(child: _body(d)),
      ),
    );
  }

  Widget _body(Map<String, dynamic> d) {
    final p = (d['payment'] as Map).cast<String, dynamic>();
    final invoice = (d['invoice'] as Map?)?.cast<String, dynamic>();
    final ent = (d['entitlement'] as Map?)?.cast<String, dynamic>();
    final refunds = [
      for (final r in (d['refunds'] as List? ?? const []))
        if (r is Map) r.cast<String, dynamic>(),
    ];
    final canRefund = p['status'] == 'paid';
    Widget kv(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(k, style: const TextStyle(color: DeskColors.muted)),
          ),
          Expanded(child: SelectableText(v)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${p['productTitle']}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        kv('Status', '${p['status']}'),
        kv('Amount', deskInr(p['amountPaise'] as num?)),
        kv('Refunded', deskInr(p['refundedPaise'] as num?)),
        kv('Order', '${p['orderId']}'),
        kv('Payment', '${p['paymentId'] ?? 'not yet'}'),
        kv('Learner', '${p['email'] ?? p['userId']}'),
        kv('Receipt', invoice == null ? 'none' : '${invoice['number']}'),
        kv(
          'Access',
          ent == null
              ? 'none on record'
              : '${ent['kind']} until ${ent['endsAt'] ?? 'no end'}${ent['revokedAt'] != null ? ' (revoked)' : ''}',
        ),
        if (refunds.isNotEmpty) ...[
          const Divider(),
          for (final r in refunds)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${deskInr(r['amountPaise'] as num?)} · ${r['reason']} · ${r['status']}',
              ),
              subtitle: Text('${r['note']}'),
            ),
        ],
        const Divider(),
        Text(
          '${d['refundHint']}',
          style: const TextStyle(color: DeskColors.muted),
        ),
        if (canRefund) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('refund-reason'),
            initialValue: _reason,
            decoration: const InputDecoration(labelText: 'Reason'),
            items: const [
              DropdownMenuItem(
                value: 'duplicate_charge',
                child: Text('Charged twice'),
              ),
              DropdownMenuItem(
                value: 'not_delivered',
                child: Text('Paid but not delivered'),
              ),
              DropdownMenuItem(value: 'legal', child: Text('Required by law')),
              DropdownMenuItem(
                value: 'goodwill',
                child: Text('Goodwill (learner keeps Pro)'),
              ),
              DropdownMenuItem(
                value: 'other',
                child: Text('Other (Admin only)'),
              ),
            ],
            onChanged: (v) => setState(() => _reason = v ?? _reason),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('refund-amount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount in rupees (empty = whatever is left)',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('refund-note'),
            controller: _note,
            maxLength: 300,
            decoration: const InputDecoration(
              labelText: 'Note for the audit log',
            ),
          ),
          const SizedBox(height: 8),
          DeskButton(
            key: const Key('refund-go'),
            label: 'Refund through Razorpay',
            busy: _busy,
            onPressed: _busy ? null : _refund,
          ),
        ],
      ],
    );
  }
}
