// Ops: Question papers (BOLT-0136). Start a fetch from tnpsc.gov.in on the papers service (Render), watch it, then
// publish or hide each paper. Papers arrive hidden.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../common/desk_exams.dart';

import 'package:hm_design/hm_design.dart';

import '../../common/desk_kit.dart';
import '../../home/presentation/desk_ui.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

Map<String, String> get _exams => {...deskExams, 'tnpsc-other': 'Other'};

const _kinds = {
  'question_paper': 'Question paper',
  'answer_key': 'Answer key',
  'final_key': 'Final key',
};

/// Filters of the Desk papers list: every track, any year, status and kind.
class PapersView {
  const PapersView({
    this.status,
    this.examCode,
    this.year,
    this.kind,
    this.q,
    this.offset = 0,
  });
  final String? status;
  final String? examCode;
  final int? year;
  final String? kind;
  final String? q;
  final int offset;
  static const pageSize = 25;
  Map<String, Object?> get filter => {
    'status': status,
    'examCode': examCode,
    'year': year,
    'kind': kind,
    'q': q,
  };
  bool get active => filter.values.any((v) => v != null);
}

class PapersFilter extends Notifier<PapersView> {
  @override
  PapersView build() => const PapersView(status: 'hidden');
  void set(PapersView v) => state = v;
}

final papersFilterProvider = NotifierProvider<PapersFilter, PapersView>(
  PapersFilter.new,
);

final deskPapersProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final f = ref.watch(papersFilterProvider);
  return ref
      .watch(hmApiProvider)
      .deskPapers(
        status: f.status,
        examCode: f.examCode,
        year: f.year,
        kind: f.kind,
        q: f.q,
        offset: f.offset,
        limit: PapersView.pageSize,
      );
});

final papersServiceProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).papersServiceStatus(),
);

class PapersDeskScreen extends ConsumerStatefulWidget {
  const PapersDeskScreen({super.key});
  @override
  ConsumerState<PapersDeskScreen> createState() => _PapersDeskScreenState();
}

class _PapersDeskScreenState extends ConsumerState<PapersDeskScreen> {
  Timer? _poll;
  bool _starting = false;
  bool _rekeying = false;
  Map<String, dynamic>? _lastRekey;
  DeskSelection _sel = DeskSelection.none;

  void _view(PapersView v) {
    ref.read(papersFilterProvider.notifier).set(v);
    setState(() => _sel = DeskSelection.none);
  }

  Future<Map<String, dynamic>> _chunk(
    String action,
    PapersView f,
    String? after,
    bool dry,
    bool confirmed,
  ) {
    final api = ref.read(hmApiProvider);
    final ids = _sel.ids.toList()..sort();
    if (_sel.allMatching) {
      return api.bulkDeskPapers({
        'action': action,
        'filter': {
          for (final e in f.filter.entries)
            if (e.value != null) e.key: e.value,
        },
        'afterId': ?after,
        'limit': 100,
        'dryRun': dry,
        'confirmReviewed': confirmed,
      });
    }
    final start = int.tryParse(after ?? '0') ?? 0;
    final end = start + 200 > ids.length ? ids.length : start + 200;
    return api
        .bulkDeskPapers({
          'action': action,
          'ids': ids.sublist(start, end),
          'dryRun': dry,
          'confirmReviewed': confirmed,
        })
        .then(
          (r) => dry
              ? r
              : {...r, 'done': end >= ids.length, 'nextAfterId': '$end'},
        );
  }

  Future<void> _bulk(String action, int total) async {
    final f = ref.read(papersFilterProvider);
    final publish = action == 'publish';
    final count = _sel.allMatching ? total : _sel.ids.length;
    final ok = ValueNotifier<bool>(!publish);
    final totals = await showDeskBulkDialog(
      context,
      title: '${publish ? 'Publish' : 'Hide'} $count papers?',
      confirmLabel: publish ? 'Publish' : 'Hide',
      unit: 'papers',
      readyListenable: ok,
      extraReady: () => ok.value,
      extra: publish
          ? ValueListenableBuilder<bool>(
              valueListenable: ok,
              builder: (_, v, _) => CheckboxListTile(
                key: const Key('papers-confirm-reviewed'),
                value: v,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (x) => ok.value = x ?? false,
                title: const Text(
                  'I opened and checked these files. Papers with no year, official source or stored file are skipped.',
                ),
              ),
            )
          : null,
      preview: () => _chunk(action, f, null, true, false),
      runChunk: (after) => _chunk(action, f, after, false, publish),
    );
    ok.dispose();
    if (totals != null && mounted) {
      setState(() => _sel = DeskSelection.none);
      ref.invalidate(deskPapersProvider);
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  /// While a fetch runs, check every 15 seconds (this also keeps the free instance awake).
  void _watch() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 15), (_) async {
      ref.invalidate(papersServiceProvider);
      ref.invalidate(deskPapersProvider);
      final s = await ref
          .read(papersServiceProvider.future)
          .catchError((_) => <String, dynamic>{});
      final running =
          (s['service'] is Map) && (s['service'] as Map)['running'] == true;
      if (!running) _poll?.cancel();
    });
  }

  Future<void> _run() async {
    setState(() => _starting = true);
    final messenger = HmToast.of(context);
    try {
      final r = await ref.read(hmApiProvider).runPapersService();
      messenger.success('${r['message']}');
      _watch();
    } on HmApiException catch (e) {
      // The free instance may still be waking up; the fetch usually starts anyway. Keep watching.
      messenger.success(
        e.isNetwork
            ? 'Waking the papers service. Status updates here in a minute.'
            : e.message,
      );
      if (e.isNetwork) _watch();
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _rekey() async {
    setState(() => _rekeying = true);
    final messenger = HmToast.of(context);
    try {
      final r = await ref.read(hmApiProvider).rekeyPapersService();
      if (mounted) setState(() => _lastRekey = r);
      messenger.success('${r['message']}');
      _watch();
    } on HmApiException catch (e) {
      messenger.show(
        e.isNetwork
            ? 'The papers service is asleep. Try again in a minute.'
            : e.message,
        kind: HmToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _rekeying = false);
    }
  }

  Future<void> _set(String id, String status) async {
    final messenger = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).setPaperStatus(id, status);
      ref.invalidate(deskPapersProvider);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final papers = ref.watch(deskPapersProvider);
    final service = ref.watch(papersServiceProvider);
    final filter = ref.watch(papersFilterProvider);
    final counts = papers.value?['counts'] as Map?;
    final svc = service.value;
    final run = svc?['service'] is Map ? svc!['service'] as Map : null;
    final items = deskItems(papers.value);
    final total = deskInt(papers.value?['total']);
    final facets = papers.value?['facets'] as Map?;
    return DeskPage(
      title: 'Question papers',
      subtitle:
          'Official papers and answer keys for every track, from the exam bodies own sites, stored on Cloudinary. New papers arrive hidden. Publish after checking: only papers with an official source, a stored file and a year can go live.',
      pic: HmPic.meyReading,
      onRefresh: () async {
        ref.invalidate(deskPapersProvider);
        ref.invalidate(papersServiceProvider);
      },
      actions: [
        DeskButton(
          key: const Key('papers-run'),
          label: 'Fetch new papers',
          icon: Icons.cloud_download_outlined,
          busy: _starting,
          onPressed: svc?['configured'] == false ? null : _run,
        ),
        DeskButton(
          key: const Key('papers-rekey'),
          label: 'Re-read answer keys',
          icon: Icons.key_outlined,
          busy: _rekeying,
          onPressed: svc?['configured'] == false ? null : _rekey,
        ),
      ],
      stats: [
        DeskStat(
          label: 'Published',
          value: '${counts?['published'] ?? '–'}',
          icon: Icons.public_rounded,
          valueColor: DeskColors.success,
        ),
        DeskStat(
          label: 'Hidden',
          value: '${counts?['hidden'] ?? '–'}',
          icon: Icons.visibility_off_outlined,
        ),
        DeskStat(
          label: 'Papers service',
          value: svc == null
              ? '–'
              : svc['configured'] != true
              ? 'Not set up'
              : run?['running'] == true
              ? 'Fetching'
              : svc['reachable'] == true
              ? 'Ready'
              : 'Asleep',
          icon: Icons.dns_outlined,
          sub: run?['finishedAt'] != null
              ? 'Last run ${deskAgo('${run!['finishedAt']}')}'
              : null,
        ),
      ],
      children: [
        if (svc?['configured'] == false)
          const DeskCard(
            title: 'Set up the papers service',
            child: Text(
              'Deploy services/papers on Render (see its README), then set PAPERS_SERVICE_URL and PAPERS_SERVICE_SECRET on the API in Vercel.',
              style: TextStyle(color: DeskColors.text),
            ),
          ),
        if (run != null)
          DeskCard(
            title: 'Last fetch',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Links found: ${run['found'] ?? 0} · new this run: ${run['new'] ?? 0} · stored: ${run['uploaded'] ?? 0} · errors: ${run['errors'] ?? 0}',
                  style: const TextStyle(
                    color: DeskColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final line
                    in (run['log'] as List? ?? const []).reversed.take(6))
                  Text(
                    '$line',
                    style: const TextStyle(
                      color: DeskColors.muted,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        if (_lastRekey != null)
          DeskCard(
            title: 'Last answer-key re-read',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_lastRekey!['message']}',
                  style: const TextStyle(
                    color: DeskColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                for (final e
                    in (_lastRekey!['queued'] as Map? ?? const {}).entries)
                  Text(
                    '${e.key}: ${e.value}',
                    style: const TextStyle(
                      color: DeskColors.muted,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        DeskCard(
          title: 'Papers',
          subtitle: papers.hasValue
              ? '${papers.value?['total'] ?? 0} found'
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DeskFilterBar(
                onClear: filter.active ? () => _view(const PapersView()) : null,
                children: [
                  DeskSelect<String>(
                    key: const Key('papers-status'),
                    label: 'Status',
                    value: filter.status,
                    options: const {
                      'hidden': 'Hidden',
                      'published': 'Published',
                    },
                    onChanged: (v) => _view(
                      PapersView(
                        status: v,
                        examCode: filter.examCode,
                        year: filter.year,
                        kind: filter.kind,
                        q: filter.q,
                      ),
                    ),
                  ),
                  DeskSelect<String>(
                    key: const Key('papers-track'),
                    label: 'Track',
                    value: filter.examCode,
                    options: {
                      for (final c
                          in (facets?['examCodes'] as List? ?? const []))
                        if (c is Map)
                          '${c['code']}':
                              '${_exams['${c['code']}'] ?? c['code']} (${c['count']})',
                    },
                    onChanged: (v) => _view(
                      PapersView(
                        status: filter.status,
                        examCode: v,
                        year: filter.year,
                        kind: filter.kind,
                        q: filter.q,
                      ),
                    ),
                  ),
                  DeskSelect<int>(
                    key: const Key('papers-year'),
                    label: 'Year',
                    value: filter.year,
                    width: 140,
                    options: {
                      for (final y in (facets?['years'] as List? ?? const []))
                        if (y is int) y: '$y',
                    },
                    onChanged: (v) => _view(
                      PapersView(
                        status: filter.status,
                        examCode: filter.examCode,
                        year: v,
                        kind: filter.kind,
                        q: filter.q,
                      ),
                    ),
                  ),
                  DeskSelect<String>(
                    key: const Key('papers-kind'),
                    label: 'Kind',
                    value: filter.kind,
                    options: _kinds,
                    onChanged: (v) => _view(
                      PapersView(
                        status: filter.status,
                        examCode: filter.examCode,
                        year: filter.year,
                        kind: v,
                        q: filter.q,
                      ),
                    ),
                  ),
                  DeskSearchField(
                    key: const Key('papers-search'),
                    label: 'Search titles',
                    onChanged: (v) => _view(
                      PapersView(
                        status: filter.status,
                        examCode: filter.examCode,
                        year: filter.year,
                        kind: filter.kind,
                        q: v.isEmpty ? null : v,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DeskBulkBar(
                selection: _sel,
                pageIds: [for (final p in items) '${p['id']}'],
                total: total,
                onChanged: (v) => setState(() => _sel = v),
                actions: [
                  DeskButton(
                    key: const Key('papers-bulk-publish'),
                    label: 'Publish',
                    icon: Icons.public_rounded,
                    onPressed: () => _bulk('publish', total),
                  ),
                  DeskButton(
                    key: const Key('papers-bulk-hide'),
                    label: 'Hide',
                    primary: false,
                    onPressed: () => _bulk('unpublish', total),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              papers.when(
                loading: () => const DeskLoading(),
                error: (e, _) => DeskState.error(
                  message: deskError(e),
                  onAction: () => ref.invalidate(deskPapersProvider),
                ),
                data: (_) => items.isEmpty
                    ? DeskState(
                        message: filter.active
                            ? 'No papers match these filters.'
                            : 'No papers yet. Fetch new papers to start.',
                        actionLabel: filter.active ? 'Clear filters' : null,
                        onAction: filter.active
                            ? () => _view(const PapersView())
                            : null,
                      )
                    : Column(
                        children: [
                          for (final p in items) _paperRow(p),
                          DeskPager(
                            offset: filter.offset,
                            limit: PapersView.pageSize,
                            total: total,
                            onOffset: (o) => ref
                                .read(papersFilterProvider.notifier)
                                .set(
                                  PapersView(
                                    status: filter.status,
                                    examCode: filter.examCode,
                                    year: filter.year,
                                    kind: filter.kind,
                                    q: filter.q,
                                    offset: o,
                                  ),
                                ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _paperRow(Map<String, dynamic> p) {
    final id = '${p['id']}';
    return Container(
      key: Key('desk-paper-$id'),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DeskColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            key: Key('pick-paper-$id'),
            value: _sel.contains(id),
            onChanged: (_) => setState(() => _sel = _sel.toggle(id)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${p['title']}',
                  style: const TextStyle(
                    color: DeskColors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    DeskChip(
                      _exams['${p['examCode']}'] ?? '${p['examCode']}',
                      color: DeskColors.muted,
                    ),
                    DeskChip(
                      _kinds['${p['kind']}'] ?? '${p['kind']}',
                      color: DeskColors.muted,
                    ),
                    DeskChip(
                      p['year'] == null ? 'Year unknown' : '${p['year']}',
                      color: p['year'] == null
                          ? DeskColors.warning
                          : DeskColors.muted,
                    ),
                    DeskChip(
                      p['status'] == 'published' ? 'Published' : 'Hidden',
                      color: p['status'] == 'published'
                          ? DeskColors.success
                          : DeskColors.info,
                    ),
                  ],
                ),
                SelectableText(
                  '${p['sourceUrl']}',
                  style: const TextStyle(color: DeskColors.amber, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          p['status'] == 'published'
              ? DeskButton(
                  label: 'Hide',
                  primary: false,
                  onPressed: () => _set(id, 'hidden'),
                )
              : DeskButton(
                  key: Key('publish-$id'),
                  label: 'Publish',
                  onPressed: () => _set(id, 'published'),
                ),
        ],
      ),
    );
  }
}
