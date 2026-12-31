// Questions (r22): every question in the bank with filters, paging and bulk actions. Reviewers verify or reject many at
// once, Ops and reviewers move questions to another topic. Each bulk run first shows what would change, then runs in
// chunks on the server (idempotent, audited). Content editors see only their own questions.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/desk_exams.dart';
import '../../common/desk_kit.dart';
import '../../desk_studio/presentation/studio_screens.dart'
    show studioTopicsProvider;
import '../../home/presentation/desk_home.dart';
import '../../home/presentation/desk_ui.dart';
import '../../sign_in/application/desk_sign_in_controller.dart';

const _statusLabels = {
  'draft': 'Draft',
  'in_review': 'Waiting',
  'published': 'Live',
  'retired': 'Rejected',
};

const _sourceLabels = {
  'pyq': 'Official past paper',
  'textbook': 'Textbook',
  'official': 'Government page',
  'original': 'Original',
};

/// The question filters. Only set fields are sent.
class QuestionBankFilter {
  const QuestionBankFilter({
    this.examCode,
    this.subjectCode,
    this.topicId,
    this.status,
    this.difficulty,
    this.language,
    this.sourceKind,
    this.year,
    this.hasImage,
    this.q,
    this.offset = 0,
  });
  final String? examCode;
  final String? subjectCode;
  final String? topicId;
  final String? status;
  final int? difficulty;
  final String? language;
  final String? sourceKind;
  final int? year;
  final String? hasImage;
  final String? q;
  final int offset;

  static const pageSize = 25;

  Map<String, Object?> get query => {
    'examCode': examCode,
    'subjectCode': subjectCode,
    'topicId': topicId,
    'status': status,
    'difficulty': difficulty,
    'language': language,
    'sourceKind': sourceKind,
    'year': year,
    'hasImage': hasImage,
    'q': q,
  };

  bool get active => query.values.any((v) => v != null);

  QuestionBankFilter copy({
    Object? examCode = _keep,
    Object? subjectCode = _keep,
    Object? topicId = _keep,
    Object? status = _keep,
    Object? difficulty = _keep,
    Object? language = _keep,
    Object? sourceKind = _keep,
    Object? year = _keep,
    Object? hasImage = _keep,
    Object? q = _keep,
    int offset = 0,
  }) {
    T? pick<T>(Object? v, T? old) => identical(v, _keep) ? old : v as T?;
    return QuestionBankFilter(
      examCode: pick(examCode, this.examCode),
      subjectCode: pick(subjectCode, this.subjectCode),
      topicId: pick(topicId, this.topicId),
      status: pick(status, this.status),
      difficulty: pick(difficulty, this.difficulty),
      language: pick(language, this.language),
      sourceKind: pick(sourceKind, this.sourceKind),
      year: pick(year, this.year),
      hasImage: pick(hasImage, this.hasImage),
      q: pick(q, this.q),
      offset: offset,
    );
  }
}

const Object _keep = Object();

class QuestionBankFilterNotifier extends Notifier<QuestionBankFilter> {
  @override
  QuestionBankFilter build() => const QuestionBankFilter();
  void set(QuestionBankFilter f) => state = f;
}

final questionBankFilterProvider =
    NotifierProvider<QuestionBankFilterNotifier, QuestionBankFilter>(
      QuestionBankFilterNotifier.new,
    );

final questionBankProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final f = ref.watch(questionBankFilterProvider);
  return ref
      .watch(hmApiProvider)
      .deskQuestions(
        filter: f.query,
        offset: f.offset,
        limit: QuestionBankFilter.pageSize,
      );
});

class QuestionBankScreen extends ConsumerStatefulWidget {
  const QuestionBankScreen({super.key});

  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen> {
  DeskSelection _sel = DeskSelection.none;
  String? _open;

  void _setFilter(QuestionBankFilter f) {
    ref.read(questionBankFilterProvider.notifier).set(f);
    setState(() => _sel = DeskSelection.none);
  }

  /// One bulk request for the selection: chosen ids go in slices of 200, a whole-filter selection walks the filter.
  Future<Map<String, dynamic>> _chunk(
    String action,
    QuestionBankFilter f,
    String? after,
    bool dry,
    Map<String, Object?> extra,
  ) async {
    final api = ref.read(hmApiProvider);
    if (_sel.allMatching) {
      final filter = {
        for (final e in f.query.entries)
          if (e.value != null) e.key: e.value,
      };
      return api.bulkDeskQuestions({
        'action': action,
        'filter': filter,
        'afterId': ?after,
        'limit': 100,
        'dryRun': dry,
        ...extra,
      });
    }
    final ids = _sel.ids.toList()..sort();
    if (dry) {
      final merged = <String, dynamic>{
        'matched': 0,
        'changed': 0,
        'skipped': <Map<String, dynamic>>[],
        'done': true,
      };
      for (var i = 0; i < ids.length; i += 200) {
        final part = await api.bulkDeskQuestions({
          'action': action,
          'ids': ids.sublist(i, i + 200 > ids.length ? ids.length : i + 200),
          'dryRun': true,
          ...extra,
        });
        merged['matched'] =
            deskInt(merged['matched']) + deskInt(part['matched']);
        (merged['skipped'] as List).addAll(
          (part['skipped'] as List? ?? const []).cast<Map<String, dynamic>>(),
        );
      }
      return merged;
    }
    final start = int.tryParse(after ?? '0') ?? 0;
    final end = start + 200 > ids.length ? ids.length : start + 200;
    final r = await api.bulkDeskQuestions({
      'action': action,
      'ids': ids.sublist(start, end),
      'dryRun': false,
      ...extra,
    });
    return {...r, 'done': end >= ids.length, 'nextAfterId': '$end'};
  }

  Future<void> _bulk(String action) async {
    final f = ref.read(questionBankFilterProvider);
    final count = _sel.allMatching
        ? deskInt(ref.read(questionBankProvider).value?['total'])
        : _sel.ids.length;
    final note = TextEditingController();
    final target = ValueNotifier<String?>(null);
    final verb = switch (action) {
      'verify' => 'Mark as checked',
      'reject' => 'Reject',
      _ => 'Move',
    };
    final totals = await showDeskBulkDialog(
      context,
      title: '$verb $count ${count == 1 ? 'question' : 'questions'}?',
      confirmLabel: verb,
      unit: 'questions',
      readyListenable: Listenable.merge([note, target]),
      extraReady: () => switch (action) {
        'reject' => note.text.trim().length >= 3,
        'retrack' => target.value != null,
        _ => true,
      },
      extra: switch (action) {
        'verify' => const Text(
          'Use this after you have read the questions. Learners stop seeing '
          '"not yet verified" on them, and any that were waiting go live. A '
          'question with no source or no marked answer is skipped.',
          style: TextStyle(color: DeskColors.muted),
        ),
        'reject' => TextField(
          key: const Key('bulk-note'),
          controller: note,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Why (shown to the writer)',
          ),
        ),
        _ => _MoveTarget(target: target),
      },
      preview: () => _chunk(action, f, null, true, {
        if (action == 'retrack' && target.value != null)
          'targetTopicId': target.value,
        if (action == 'reject' && note.text.trim().isNotEmpty)
          'note': note.text.trim(),
      }),
      runChunk: (after) => _chunk(action, f, after, false, {
        if (action == 'retrack') 'targetTopicId': target.value,
        if (action == 'reject') 'note': note.text.trim(),
      }),
    );
    note.dispose();
    target.dispose();
    if (totals != null && mounted) {
      setState(() => _sel = DeskSelection.none);
      ref.invalidate(questionBankProvider);
      HmToast.success(context, '${totals.changed} questions changed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = ref.watch(questionBankFilterProvider);
    final page = ref.watch(questionBankProvider);
    final held = ref.watch(deskSignInProvider).me?.roles ?? const <String>[];
    final canVerify = held.any(const {'REVIEWER', 'ADMIN'}.contains);
    final canMove = held.any(const {'REVIEWER', 'OPS', 'ADMIN'}.contains);
    final exams = ref.watch(deskExamsProvider).value ?? deskExams;
    final topics = f.examCode == null
        ? const AsyncData<List<Map<String, dynamic>>>([])
        : ref.watch(studioTopicsProvider(f.examCode!));
    final topicList = topics.value ?? const <Map<String, dynamic>>[];
    final subjects = <String, String>{
      for (final t in topicList) '${t['subjectCode']}': '${t['subject']}',
    };
    final rows = deskItems(page.value);
    final total = deskInt(page.value?['total']);
    final counts = (page.value?['counts'] as Map?) ?? const {};
    int c(String k) => deskInt(counts[k]);
    return DeskPage(
      title: 'Questions',
      subtitle:
          'Every question in the bank. Filter by track, subject, topic, status '
          'and source, then mark as checked, reject or move many at once. '
          'Nothing goes live without a cited source and a marked answer.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(questionBankProvider),
      actions: [
        if (held.any(const {'CREATOR', 'ADMIN'}.contains))
          DeskButton(
            key: const Key('bank-new'),
            label: 'New question',
            icon: Icons.add_rounded,
            onPressed: () =>
                ref.read(deskSectionProvider.notifier).go(DeskSection.studio),
          ),
      ],
      stats: [
        DeskStat(
          label: 'Draft',
          value: page.hasValue ? '${c('draft')}' : '–',
          icon: Icons.edit_note_rounded,
        ),
        DeskStat(
          label: 'Waiting',
          value: page.hasValue ? '${c('in_review')}' : '–',
          icon: Icons.hourglass_top_rounded,
        ),
        DeskStat(
          label: 'Live',
          value: page.hasValue ? '${c('published')}' : '–',
          icon: Icons.verified_outlined,
          valueColor: DeskColors.success,
        ),
        DeskStat(
          label: 'Rejected',
          value: page.hasValue ? '${c('retired')}' : '–',
          icon: Icons.block_outlined,
        ),
      ],
      children: [
        DeskCard(
          title: 'Find questions',
          child: DeskFilterBar(
            onClear: f.active
                ? () => _setFilter(const QuestionBankFilter())
                : null,
            children: [
              DeskPicker<String>(
                key: const Key('bank-track'),
                label: 'Track',
                width: 240,
                value: f.examCode,
                choices: [
                  for (final e in exams.entries) DeskChoice(e.key, e.value),
                ],
                onChanged: (v) => _setFilter(
                  f.copy(examCode: v, subjectCode: null, topicId: null),
                ),
              ),
              DeskPicker<String>(
                key: const Key('bank-subject'),
                label: 'Subject',
                enabled: f.examCode != null,
                loading: topics.isLoading,
                emptyText: 'This track has no subjects yet.',
                value: f.subjectCode,
                choices: [
                  for (final e in subjects.entries) DeskChoice(e.key, e.value),
                ],
                onChanged: (v) =>
                    _setFilter(f.copy(subjectCode: v, topicId: null)),
              ),
              DeskPicker<String>(
                key: const Key('bank-topic'),
                label: 'Topic',
                enabled: f.examCode != null,
                loading: topics.isLoading,
                emptyText: 'This track has no topics yet.',
                value: f.topicId,
                choices: [
                  for (final t in topicList)
                    if (f.subjectCode == null ||
                        t['subjectCode'] == f.subjectCode)
                      DeskChoice(
                        '${t['id']}',
                        '${t['name']}',
                        hint: '${t['subject']}',
                      ),
                ],
                onChanged: (v) => _setFilter(f.copy(topicId: v)),
              ),
              DeskSelect<String>(
                key: const Key('bank-status'),
                label: 'Status',
                value: f.status,
                options: _statusLabels,
                onChanged: (v) => _setFilter(f.copy(status: v)),
              ),
              DeskSelect<int>(
                key: const Key('bank-difficulty'),
                label: 'Difficulty',
                value: f.difficulty,
                options: const {
                  1: '1 easiest',
                  2: '2',
                  3: '3',
                  4: '4',
                  5: '5 hardest',
                },
                onChanged: (v) => _setFilter(f.copy(difficulty: v)),
              ),
              DeskSelect<String>(
                key: const Key('bank-source'),
                label: 'Source',
                value: f.sourceKind,
                options: _sourceLabels,
                onChanged: (v) => _setFilter(f.copy(sourceKind: v)),
              ),
              DeskSelect<String>(
                key: const Key('bank-language'),
                label: 'Language',
                value: f.language,
                options: const {'en': 'English', 'ta': 'Tamil'},
                onChanged: (v) => _setFilter(f.copy(language: v)),
              ),
              DeskSelect<String>(
                key: const Key('bank-picture'),
                label: 'Picture',
                value: f.hasImage,
                options: const {'yes': 'Has a picture', 'no': 'No picture'},
                onChanged: (v) => _setFilter(f.copy(hasImage: v)),
              ),
              DeskSearchField(
                key: const Key('bank-year'),
                label: 'Paper year',
                width: 140,
                onChanged: (v) => _setFilter(f.copy(year: int.tryParse(v))),
              ),
              DeskSearchField(
                key: const Key('bank-search'),
                label: 'Search the question text',
                width: 300,
                onChanged: (v) => _setFilter(f.copy(q: v.isEmpty ? null : v)),
              ),
            ],
          ),
        ),
        DeskCard(
          title: 'Questions',
          subtitle: page.hasValue ? '$total found' : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (canVerify || canMove) ...[
                DeskBulkBar(
                  selection: _sel,
                  pageIds: [for (final r in rows) '${r['id']}'],
                  total: total,
                  onChanged: (s) => setState(() => _sel = s),
                  actions: [
                    if (canVerify)
                      DeskButton(
                        key: const Key('bulk-verify'),
                        label: 'Mark as checked',
                        icon: Icons.verified_outlined,
                        onPressed: () => _bulk('verify'),
                      ),
                    if (canVerify)
                      DeskButton(
                        key: const Key('bulk-reject'),
                        label: 'Reject',
                        primary: false,
                        icon: Icons.block_outlined,
                        onPressed: () => _bulk('reject'),
                      ),
                    if (canMove)
                      DeskButton(
                        key: const Key('bulk-move'),
                        label: 'Move to topic',
                        primary: false,
                        icon: Icons.drive_file_move_outline,
                        onPressed: () => _bulk('retrack'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              page.when(
                loading: () => const DeskLoading(),
                error: (e, _) => DeskState.error(
                  message: deskError(e),
                  onAction: () => ref.invalidate(questionBankProvider),
                ),
                data: (_) => rows.isEmpty
                    ? DeskState(
                        message: f.active
                            ? 'No questions match these filters.'
                            : 'No questions yet.',
                        actionLabel: f.active ? 'Clear filters' : null,
                        onAction: f.active
                            ? () => _setFilter(const QuestionBankFilter())
                            : null,
                      )
                    : Column(
                        children: [
                          for (final r in rows)
                            _QuestionRow(
                              row: r,
                              selectable: canVerify || canMove,
                              selected: _sel.contains('${r['id']}'),
                              expanded: _open == '${r['id']}',
                              onSelect: () => setState(
                                () => _sel = _sel.toggle('${r['id']}'),
                              ),
                              onToggle: () => setState(
                                () => _open = _open == '${r['id']}'
                                    ? null
                                    : '${r['id']}',
                              ),
                            ),
                          DeskPager(
                            offset: f.offset,
                            limit: QuestionBankFilter.pageSize,
                            total: total,
                            onOffset: (o) => ref
                                .read(questionBankFilterProvider.notifier)
                                .set(f.copy(offset: o)),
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
}

Color _statusColor(String s) => switch (s) {
  'published' => DeskColors.success,
  'in_review' => DeskColors.warning,
  'retired' => DeskColors.danger,
  _ => DeskColors.info,
};

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.row,
    required this.selectable,
    required this.selected,
    required this.expanded,
    required this.onSelect,
    required this.onToggle,
  });
  final Map<String, dynamic> row;
  final bool selectable;
  final bool selected;
  final bool expanded;
  final VoidCallback onSelect;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final status = '${row['status']}';
    final chips = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DeskChip(_statusLabels[status] ?? status, color: _statusColor(status)),
        Text(
          'Level ${row['difficulty']}',
          style: const TextStyle(color: DeskColors.muted, fontSize: 13),
        ),
        if (row['sourceKind'] != null)
          Text(
            _sourceLabels['${row['sourceKind']}'] ?? '${row['sourceKind']}',
            style: const TextStyle(color: DeskColors.muted, fontSize: 13),
          ),
        if (row['year'] != null)
          Text(
            '${row['year']}',
            style: const TextStyle(color: DeskColors.muted, fontSize: 13),
          ),
        if (row['hasImage'] == true)
          const Icon(Icons.image_outlined, size: 16, color: DeskColors.muted),
      ],
    );
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${row['stem']}',
          maxLines: expanded ? null : 2,
          overflow: expanded ? null : TextOverflow.ellipsis,
          style: const TextStyle(
            color: DeskColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${row['topicLabel'] ?? 'Unknown topic'}',
          style: const TextStyle(color: DeskColors.muted, fontSize: 13),
        ),
        if (expanded) ...[
          if (row['sourceCitation'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Source: ${row['sourceCitation']}',
                style: const TextStyle(color: DeskColors.text),
              ),
            ),
          if (row['reviewNote'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Reviewer note: ${row['reviewNote']}',
                style: const TextStyle(color: DeskColors.warning),
              ),
            ),
        ],
        if (!wide) ...[const SizedBox(height: 8), chips],
      ],
    );
    return InkWell(
      key: Key('question-${row['id']}'),
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? DeskColors.amber.withValues(alpha: 0.07) : null,
          border: const Border(bottom: BorderSide(color: DeskColors.border)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selectable)
              Checkbox(
                key: Key('pick-q-${row['id']}'),
                value: selected,
                onChanged: (_) => onSelect(),
              ),
            Expanded(flex: 5, child: main),
            if (wide) ...[
              const SizedBox(width: 16),
              Expanded(flex: 3, child: chips),
            ],
            Icon(
              expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              color: DeskColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Track then topic, for moving questions.
class _MoveTarget extends ConsumerStatefulWidget {
  const _MoveTarget({required this.target});
  final ValueNotifier<String?> target;

  @override
  ConsumerState<_MoveTarget> createState() => _MoveTargetState();
}

class _MoveTargetState extends ConsumerState<_MoveTarget> {
  String? _exam;

  @override
  Widget build(BuildContext context) {
    final exams = ref.watch(deskExamsProvider).value ?? deskExams;
    final topics = _exam == null
        ? const AsyncData<List<Map<String, dynamic>>>([])
        : ref.watch(studioTopicsProvider(_exam!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DeskPicker<String>(
          key: const Key('move-track'),
          label: 'Move to track',
          width: 420,
          value: _exam,
          choices: [for (final e in exams.entries) DeskChoice(e.key, e.value)],
          onChanged: (v) => setState(() {
            _exam = v;
            widget.target.value = null;
          }),
        ),
        const SizedBox(height: 12),
        DeskPicker<String>(
          key: const Key('move-topic'),
          label: 'Move to topic',
          width: 420,
          enabled: _exam != null,
          loading: topics.isLoading,
          value: widget.target.value,
          choices: [
            for (final t in topics.value ?? const <Map<String, dynamic>>[])
              DeskChoice('${t['id']}', '${t['name']}', hint: '${t['subject']}'),
          ],
          onChanged: (v) => setState(() => widget.target.value = v),
        ),
      ],
    );
  }
}
