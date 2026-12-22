// Ops: Paper coverage (r23). For each exam, how far its official papers have gone: found on the site, downloaded,
// parsed, drafted, approved by a reviewer and live for learners, with a "Run now" link per source that feeds it.
// Below: papers the crawler could not place on an exam (assign one, or accept the suggestions in bulk), and a form to
// add an official paper by its address when a site refuses crawlers (UPSC). Every action is audited by the API.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) => e is HmApiException
    ? e.message
    : 'Could not reach the server. Check the connection and try again.';

final paperCoverageProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskPaperCoverage(),
);

final unplacedPapersProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskUnplacedPapers(),
);

List<Map<String, dynamic>> _list(Object? v) => [
  for (final i in (v as List? ?? const [])) Map<String, dynamic>.from(i as Map),
];

int _n(Object? v) => (v as num?)?.toInt() ?? 0;

/// The six stages, in pipeline order.
const coverageStages = [
  ('found', 'Found'),
  ('downloaded', 'Downloaded'),
  ('parsed', 'Parsed'),
  ('drafted', 'Drafted'),
  ('approved', 'Approved'),
  ('live', 'Live'),
];

class PaperCoverageScreen extends ConsumerWidget {
  const PaperCoverageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(paperCoverageProvider);
    final totals = Map<String, dynamic>.from(
      data.value?['totals'] as Map? ?? const {},
    );
    final items = _list(data.value?['items']);
    return DeskPage(
      title: 'Paper coverage',
      subtitle:
          'How far each exam\'s official papers have gone, from found on the '
          'site to live for learners. Run a source again, place papers the '
          'crawler could not, or add a paper by its official address.',
      pic: HmPic.meyReading,
      onRefresh: () async {
        ref.invalidate(paperCoverageProvider);
        ref.invalidate(unplacedPapersProvider);
      },
      stats: [
        DeskStat(
          label: 'Exams',
          value: '${items.length}',
          icon: Icons.layers_outlined,
        ),
        DeskStat(
          label: 'Drafted',
          value: '${_n(totals['drafted'])}',
          icon: Icons.quiz_outlined,
        ),
        DeskStat(
          label: 'Live',
          value: '${_n(totals['live'])}',
          icon: Icons.check_circle_outline,
        ),
      ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(paperCoverageProvider),
          ),
          data: (_) => items.isEmpty
              ? const DeskState(
                  message:
                      'No papers found yet. Run a source on Paper sources, or '
                      'add one below.',
                )
              : LayoutBuilder(
                  builder: (context, box) {
                    final wide = box.maxWidth >= 900;
                    final w = wide ? (box.maxWidth - 16) / 2 : box.maxWidth;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final r in items)
                          SizedBox(
                            width: w,
                            child: CoverageCard(row: r),
                          ),
                      ],
                    );
                  },
                ),
        ),
        const SizedBox(height: 24),
        const UnplacedPapersCard(),
        const SizedBox(height: 16),
        const AddPaperCard(),
      ],
    );
  }
}

/// One exam's progress. Public so tests can pump it.
class CoverageCard extends ConsumerStatefulWidget {
  const CoverageCard({super.key, required this.row});
  final Map<String, dynamic> row;

  @override
  ConsumerState<CoverageCard> createState() => _CoverageCardState();
}

class _CoverageCardState extends ConsumerState<CoverageCard> {
  String? _busy;
  String? _note;
  bool _failed = false;

  Future<void> _run(String id) async {
    setState(() {
      _busy = id;
      _note = null;
      _failed = false;
    });
    try {
      final r = await ref.read(hmApiProvider).runDeskPaperSource(id);
      _note = r['queued'] == true
          ? 'Crawl of $id queued. New papers appear within a few minutes.'
          : 'A crawl of $id was just queued. Wait a minute before asking again.';
    } on Object catch (e) {
      _note = _err(e);
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.row;
    final text = Theme.of(context).textTheme;
    final found = _n(r['found']);
    final sources = _list(r['sources']);
    return DeskCard(
      title: '${r['examCode']}',
      subtitle:
          '${_n(r['papersFound'])} papers and ${_n(r['keysFound'])} keys found',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (key, label) in coverageStages)
            _StageBar(
              label: label,
              value: _n(r[key]),
              // Files are counted against files found; questions against questions drafted.
              of: key == 'approved' || key == 'live'
                  ? _n(r['drafted'])
                  : key == 'drafted'
                  ? 0
                  : found,
            ),
          const SizedBox(height: 10),
          if (sources.isEmpty)
            Text('No source linked yet.', style: text.bodySmall)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final s in sources)
                  TextButton.icon(
                    key: Key('cov-run-${r['examCode']}-${s['id']}'),
                    onPressed: _busy != null || s['enabled'] != true
                        ? null
                        : () => _run('${s['id']}'),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(
                      s['enabled'] == true
                          ? 'Run ${s['id']} now'
                          : '${s['id']} is off',
                    ),
                  ),
                if (_busy != null)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: HmSpinner(size: 20),
                  ),
              ],
            ),
          if (_note != null)
            Text(
              _note!,
              style: _failed
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : text.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _StageBar extends StatelessWidget {
  const _StageBar({required this.label, required this.value, required this.of});
  final String label;
  final int value;
  final int of;

  @override
  Widget build(BuildContext context) {
    final share = of > 0 ? (value / of).clamp(0.0, 1.0) : null;
    return Semantics(
      label: share == null ? '$label $value' : '$label $value of $of',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(flex: 3, child: Text(label)),
            Expanded(
              flex: 5,
              child: share == null
                  ? const SizedBox.shrink()
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(HmRadius.pill),
                      child: LinearProgressIndicator(
                        value: share,
                        minHeight: 8,
                        color: DeskColors.success,
                        backgroundColor: DeskColors.muted.withValues(
                          alpha: 0.2,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Text('$value', style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

/// Papers on tnpsc-other or trb-tn-other: pick some, then accept their suggestions or put them all on one exam.
class UnplacedPapersCard extends ConsumerStatefulWidget {
  const UnplacedPapersCard({super.key});

  @override
  ConsumerState<UnplacedPapersCard> createState() => _UnplacedState();
}

class _UnplacedState extends ConsumerState<UnplacedPapersCard> {
  final _picked = <String>{};
  final _exam = TextEditingController();
  bool _busy = false;
  String? _note;
  bool _failed = false;

  @override
  void dispose() {
    _exam.dispose();
    super.dispose();
  }

  Future<void> _assign({required bool suggested}) async {
    setState(() {
      _busy = true;
      _note = null;
      _failed = false;
    });
    try {
      final r = await ref
          .read(hmApiProvider)
          .assignDeskPapers(
            _picked.toList(),
            examCode: suggested ? null : _exam.text.trim(),
          );
      final skipped = (r['skipped'] as List? ?? const []).length;
      _note =
          'Placed ${_n(r['assigned'])}, queued ${_n(r['queued'])} downloads'
          '${skipped > 0 ? ', skipped $skipped with no exam' : ''}.';
      _picked.clear();
      ref.invalidate(unplacedPapersProvider);
      ref.invalidate(paperCoverageProvider);
    } on Object catch (e) {
      _note = _err(e);
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(unplacedPapersProvider);
    final rows = _list(data.value?['items']);
    final examOk = RegExp(r'^[a-z0-9][a-z0-9-]{1,63}$').hasMatch(_exam.text);
    return DeskCard(
      title: 'Papers to place',
      subtitle:
          'The crawler could not tell which exam these belong to. Accept the '
          'suggestion from the post name, or choose the exam yourself.',
      child: data.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: _err(e),
          onAction: () => ref.invalidate(unplacedPapersProvider),
        ),
        data: (_) => rows.isEmpty
            ? Text(
                '${_note == null ? '' : '$_note '}Nothing to place. Every paper found is on an exam.',
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_n(data.value?['total'])} papers · ${_picked.length} chosen',
                  ),
                  for (final r in rows)
                    CheckboxListTile(
                      key: Key('unplaced-${r['url']}'),
                      contentPadding: EdgeInsets.zero,
                      value: _picked.contains(r['url']),
                      onChanged: _busy
                          ? null
                          : (v) => setState(
                              () => v == true
                                  ? _picked.add('${r['url']}')
                                  : _picked.remove('${r['url']}'),
                            ),
                      title: Text(
                        '${r['title']}'.isEmpty
                            ? '${r['linkText']}'
                            : '${r['title']}',
                      ),
                      subtitle: Text(
                        '${r['sourceId']} · ${r['kind']} · ${r['year'] ?? 'year unknown'} · '
                        '${r['suggestedExam'] == null ? 'no suggestion' : 'suggested ${r['suggestedExam']}'}',
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.tonal(
                        key: const Key('unplaced-accept'),
                        onPressed: _busy || _picked.isEmpty
                            ? null
                            : () => _assign(suggested: true),
                        child: const Text('Accept suggestions'),
                      ),
                      SizedBox(
                        width: 220,
                        child: TextField(
                          key: const Key('unplaced-exam'),
                          controller: _exam,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Exam code, for example trb-pg',
                          ),
                        ),
                      ),
                      FilledButton(
                        key: const Key('unplaced-assign'),
                        onPressed: _busy || _picked.isEmpty || !examOk
                            ? null
                            : () => _assign(suggested: false),
                        child: const Text('Put on this exam'),
                      ),
                    ],
                  ),
                  if (_note != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _note!,
                        style: _failed
                            ? TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Add one official paper by its address. The papers service fetches it once, with a browser agent, because a person
/// asked; then the normal pipeline runs.
class AddPaperCard extends ConsumerStatefulWidget {
  const AddPaperCard({super.key});

  @override
  ConsumerState<AddPaperCard> createState() => _AddPaperState();
}

class _AddPaperState extends ConsumerState<AddPaperCard> {
  final _source = TextEditingController(text: 'upsc');
  final _url = TextEditingController();
  final _exam = TextEditingController();
  final _year = TextEditingController();
  final _title = TextEditingController();
  String _kind = 'question_paper';
  bool _busy = false;
  String? _note;
  bool _failed = false;

  @override
  void dispose() {
    for (final c in [_source, _url, _exam, _year, _title]) {
      c.dispose();
    }
    super.dispose();
  }

  String? get _problem {
    final u = Uri.tryParse(_url.text.trim());
    if (u == null || u.scheme != 'https' || u.host.isEmpty) {
      return 'Paste the https address of the PDF on the exam body\'s site.';
    }
    if (!RegExp(r'^[a-z0-9][a-z0-9-]{1,63}$').hasMatch(_exam.text.trim())) {
      return 'Enter the exam code, for example upsc-cse.';
    }
    if (_title.text.trim().length < 3) return 'Give the paper a title.';
    final y = int.tryParse(_year.text.trim());
    if (_year.text.trim().isNotEmpty && (y == null || y < 1990 || y > 2100)) {
      return 'The year must be between 1990 and 2100, or empty.';
    }
    return null;
  }

  Future<void> _add() async {
    setState(() {
      _busy = true;
      _note = null;
      _failed = false;
    });
    try {
      final r = await ref.read(hmApiProvider).addDeskPaper({
        'sourceId': _source.text.trim(),
        'url': _url.text.trim(),
        'examCode': _exam.text.trim(),
        'kind': _kind,
        'year': int.tryParse(_year.text.trim()),
        'title': _title.text.trim(),
      });
      _note = '${r['message']}';
      _url.clear();
      ref.invalidate(paperCoverageProvider);
    } on Object catch (e) {
      _note = _err(e);
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    Widget field(String key, TextEditingController c, String label) => SizedBox(
      width: 260,
      child: TextField(
        key: Key(key),
        controller: c,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: label),
      ),
    );
    return DeskCard(
      title: 'Add an official paper',
      subtitle:
          'For sites that refuse crawlers, such as upsc.gov.in. Only addresses '
          'on the source\'s official hosts are accepted.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              field('add-source', _source, 'Source, for example upsc'),
              field('add-url', _url, 'PDF address (https)'),
              field('add-exam', _exam, 'Exam code'),
              field('add-year', _year, 'Year'),
              field('add-title', _title, 'Title'),
              SizedBox(
                width: 260,
                child: DropdownButtonFormField<String>(
                  key: const Key('add-kind'),
                  initialValue: _kind,
                  decoration: const InputDecoration(labelText: 'Kind'),
                  items: const [
                    DropdownMenuItem(
                      value: 'question_paper',
                      child: Text('Question paper'),
                    ),
                    DropdownMenuItem(
                      value: 'answer_key',
                      child: Text('Answer key'),
                    ),
                    DropdownMenuItem(
                      value: 'final_key',
                      child: Text('Final answer key'),
                    ),
                    DropdownMenuItem(
                      value: 'suggested_answer',
                      child: Text('Suggested answers'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _kind = v ?? _kind),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (problem != null && _url.text.isNotEmpty)
            Text(problem, style: Theme.of(context).textTheme.bodySmall),
          FilledButton(
            key: const Key('add-submit'),
            onPressed: _busy || problem != null ? null : _add,
            child: const Text('Queue download'),
          ),
          if (_note != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _note!,
                style: _failed
                    ? TextStyle(color: Theme.of(context).colorScheme.error)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}
