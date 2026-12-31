// Studio (BOLT-0127, designs 21–24): my drafts, question editor, lesson editor, bulk import. Drafts only; publishing
// happens only when a reviewer verifies an item.
import 'question_form.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../common/desk_exams.dart';

import 'package:hm_design/hm_design.dart';

import '../../desk_review/presentation/review_screens.dart' show shortId;
import '../../home/presentation/desk_ui.dart';

String _err(Object e) {
  if (e is HmApiException) {
    final p = e.problems;
    return p.isEmpty ? e.message : '${e.message}\n• ${p.join('\n• ')}';
  }
  return 'Something went wrong. Please try again.';
}

Map<String, String> get studioExams => deskExams;

/// What a save did, from the status the server answers with.
String studioSavedText(Object? status) => switch (status) {
  'published' => 'Published. Learners can see it now.',
  'in_review' => 'Saved. It waits for a reviewer.',
  _ => 'Draft saved.',
};

const _statusLabel = {
  'draft': 'Draft',
  'in_review': 'Waiting',
  'published': 'Live',
  'retired': 'Rejected',
  'superseded': 'Rejected',
};

Color _statusColor(String s, bool hasNote) => switch (s) {
  'draft' when hasNote => DeskColors.danger,
  'draft' => DeskColors.muted,
  'published' => DeskColors.success,
  'in_review' => DeskColors.amber,
  _ => DeskColors.muted,
};

class StudioStatusFilter extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? s) => state = s;
}

final studioStatusProvider = NotifierProvider<StudioStatusFilter, String?>(
  StudioStatusFilter.new,
);

final studioSummaryProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).studioSummary(),
);

final studioItemsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref
      .watch(hmApiProvider)
      .studioItems(status: ref.watch(studioStatusProvider), limit: 50),
);

final studioTopicsProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>(
      (ref, exam) => ref.watch(hmApiProvider).studioTopics(exam),
    );

enum _View { list, question, lesson, import }

/// Design 21 (my drafts) hosting 22–24 in place.
class StudioScreen extends ConsumerStatefulWidget {
  const StudioScreen({super.key});

  @override
  ConsumerState<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends ConsumerState<StudioScreen> {
  _View _view = _View.list;
  String? _editId;

  void _open(_View v, [String? id]) => setState(() {
    _view = v;
    _editId = id;
  });

  void _back() {
    ref.invalidate(studioItemsProvider);
    ref.invalidate(studioSummaryProvider);
    _open(_View.list);
  }

  @override
  Widget build(BuildContext context) {
    switch (_view) {
      case _View.question:
        return QuestionEditor(id: _editId, onDone: _back);
      case _View.lesson:
        return LessonEditor(id: _editId, onDone: _back);
      case _View.import:
        return ImportScreen(onDone: _back);
      case _View.list:
        break;
    }
    final summary = ref.watch(studioSummaryProvider);
    final items = ref.watch(studioItemsProvider);
    final status = ref.watch(studioStatusProvider);
    String s(String k) =>
        summary.whenOrNull(data: (m) => '${m[k] ?? 0}') ?? '–';
    final rows = [
      for (final i in (items.value?['items'] as List? ?? const []))
        if (i is Map) i.cast<String, dynamic>(),
    ];
    return DeskPage(
      title: 'Studio',
      subtitle:
          'Write original questions and lessons from allowed sources. An item goes live when it passes the automatic checks, marked as not yet verified until someone checks it.',
      pic: HmPic.meyPencil,
      onRefresh: () async {
        ref.invalidate(studioItemsProvider);
        ref.invalidate(studioSummaryProvider);
      },
      actions: [
        DeskButton(
          key: const Key('studio-new-question'),
          label: 'New question',
          icon: Icons.add_rounded,
          onPressed: () => _open(_View.question),
        ),
        DeskButton(
          key: const Key('studio-new-lesson'),
          label: 'New lesson',
          primary: false,
          onPressed: () => _open(_View.lesson),
        ),
        DeskButton(
          key: const Key('studio-import'),
          label: 'Import',
          primary: false,
          icon: Icons.upload_file_rounded,
          onPressed: () => _open(_View.import),
        ),
      ],
      stats: [
        DeskStat(
          label: 'Drafts',
          value: s('drafts'),
          icon: Icons.edit_note_rounded,
        ),
        DeskStat(
          label: 'Waiting',
          value: s('inReview'),
          icon: Icons.hourglass_top_rounded,
        ),
        DeskStat(
          label: 'Needs changes',
          value: s('needsChanges'),
          icon: Icons.feedback_outlined,
          valueColor: DeskColors.danger,
        ),
        DeskStat(
          label: 'Live',
          value: s('verified'),
          icon: Icons.verified_outlined,
          valueColor: DeskColors.success,
        ),
      ],
      children: [
        DeskCard(
          title: 'My items',
          trailing: DropdownButton<String?>(
            value: status,
            underline: const SizedBox.shrink(),
            dropdownColor: DeskColors.raised,
            items: const [
              DropdownMenuItem(value: null, child: Text('All')),
              DropdownMenuItem(value: 'draft', child: Text('Drafts')),
              DropdownMenuItem(value: 'in_review', child: Text('Waiting')),
              DropdownMenuItem(value: 'published', child: Text('Live')),
              DropdownMenuItem(value: 'retired', child: Text('Rejected')),
            ],
            onChanged: (v) => ref.read(studioStatusProvider.notifier).set(v),
          ),
          child: items.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: _err(e),
              onAction: () => ref.invalidate(studioItemsProvider),
            ),
            data: (_) => rows.isEmpty
                ? const DeskState(
                    message:
                        'Nothing here yet. Start with a new question or lesson.',
                    pic: HmPic.meyPencil,
                  )
                : Column(
                    children: [
                      for (final r in rows)
                        _StudioRow(
                          row: r,
                          onOpen: () => _open(
                            r['kind'] == 'lesson'
                                ? _View.lesson
                                : _View.question,
                            '${r['id']}',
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

class _StudioRow extends StatelessWidget {
  const _StudioRow({required this.row, required this.onOpen});
  final Map<String, dynamic> row;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final status = '${row['status']}';
    final note = row['reviewNote'] as String?;
    final needsChanges = status == 'draft' && note != null;
    return DeskRow(
      key: Key('studio-row-${row['id']}'),
      leading: Icon(
        row['kind'] == 'lesson'
            ? Icons.menu_book_outlined
            : Icons.quiz_outlined,
        color: DeskColors.amber,
      ),
      title: '${shortId('${row['kind']}', '${row['id']}')}  ${row['title']}',
      subtitle: note == null ? null : 'Reviewer: $note',
      chip: DeskChip(
        needsChanges ? 'Needs changes' : _statusLabel[status] ?? status,
        color: _statusColor(status, note != null),
      ),
      trailing: deskAgo('${row['updatedAt']}'),
      onTap: onOpen,
    );
  }
}

/// Header used by the editors: back link, title, and whether the item can still be edited.
class _EditorFrame extends StatelessWidget {
  const _EditorFrame({
    required this.title,
    required this.onBack,
    required this.left,
    required this.right,
    required this.footer,
  });
  final String title;
  final VoidCallback onBack;
  final Widget left;
  final Widget right;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1100;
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
              Row(
                children: [
                  TextButton.icon(
                    key: const Key('studio-back'),
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back to Studio'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DeskColors.text,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: DeskColors.bg,
            border: Border(top: BorderSide(color: DeskColors.border)),
          ),
          child: SafeArea(top: false, child: footer),
        ),
      ],
    );
  }
}

/// Exam then topic picker.
class _TopicPicker extends ConsumerWidget {
  const _TopicPicker({
    required this.exam,
    required this.topicId,
    required this.onExam,
    required this.onTopic,
    this.enabled = true,
  });
  final String exam;
  final String? topicId;
  final ValueChanged<String> onExam;
  final ValueChanged<String?> onTopic;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topics = ref.watch(studioTopicsProvider(exam));
    final list = topics.value ?? const <Map<String, dynamic>>[];
    final known = list.any((t) => t['id'] == topicId);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        SizedBox(
          width: 220,
          child: DropdownButtonFormField<String>(
            initialValue: exam,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Exam'),
            items: [
              for (final e in studioExams.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: enabled ? (v) => onExam(v ?? exam) : null,
          ),
        ),
        SizedBox(
          width: 360,
          child: topics.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) =>
                Text(_err(e), style: const TextStyle(color: DeskColors.danger)),
            data: (_) => DropdownButtonFormField<String>(
              key: const Key('studio-topic'),
              initialValue: known ? topicId : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Topic'),
              items: [
                for (final t in list)
                  DropdownMenuItem(
                    value: '${t['id']}',
                    child: Text(
                      '${t['subject']} · ${t['name']}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: enabled ? onTopic : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _EditorButtons extends StatelessWidget {
  const _EditorButtons({
    required this.busy,
    required this.enabled,
    required this.onSave,
    required this.onSubmit,
  });
  final bool busy;
  final bool enabled;
  final VoidCallback onSave;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
    spacing: 12,
    runSpacing: 8,
    children: [
      DeskButton(
        key: const Key('studio-save'),
        label: 'Save draft',
        primary: false,
        onPressed: enabled && !busy ? onSave : null,
      ),
      DeskButton(
        key: const Key('studio-submit'),
        label: 'Publish',
        busy: busy,
        onPressed: enabled ? onSubmit : null,
      ),
    ],
  );
}

class _Problems extends StatelessWidget {
  const _Problems(this.problems);
  final List<String> problems;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('studio-problems'),
    width: double.infinity,
    padding: const EdgeInsets.all(HmSpace.lg),
    decoration: BoxDecoration(
      color: DeskColors.danger.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(HmRadius.md),
      border: Border.all(color: DeskColors.danger),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in problems)
          Text('• $p', style: const TextStyle(color: DeskColors.danger)),
      ],
    ),
  );
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.all(HmSpace.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(HmRadius.xl),
        border: Border.all(color: const Color(0xFF0E0C09), width: 7),
      ),
      child: child,
    ),
  );
}

/// Design 23.
class LessonEditor extends ConsumerStatefulWidget {
  const LessonEditor({super.key, this.id, required this.onDone});
  final String? id;
  final VoidCallback onDone;

  @override
  ConsumerState<LessonEditor> createState() => _LessonEditorState();
}

class _LessonEditorState extends ConsumerState<LessonEditor> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _citation = TextEditingController();
  final _url = TextEditingController();
  String _exam = deskExams.keys.first;
  String? _topicId;
  bool _loading = false;
  bool _busy = false;
  bool _editable = true;
  List<String> _problems = const [];

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    _body.addListener(() => setState(() {}));
    if (widget.id != null) _load(widget.id!);
  }

  Future<void> _load(String id) async {
    setState(() => _loading = true);
    try {
      final l = await ref.read(hmApiProvider).studioLesson(id);
      setState(() {
        _title.text = '${l['title']}';
        _body.text = '${l['bodyMarkdown']}';
        _citation.text = '${l['sourceCitation']}';
        _url.text = '${l['sourceUrl'] ?? ''}';
        _topicId = '${l['topicId']}';
        _editable = l['status'] == 'draft';
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      HmToast.error(context, _err(e));
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _body, _citation, _url]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _minutes {
    final words = _body.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    return (words / 180).round().clamp(1, 999);
  }

  List<String> _check() => [
    if (_topicId == null) 'Pick a topic.',
    if (_title.text.trim().length < 3) 'Give the lesson a title.',
    if (_body.text.trim().length < 50)
      'Write the lesson (at least 50 characters).',
    if (_citation.text.trim().length < 3)
      'Cite the source the lesson was written from.',
    if (_url.text.trim().isNotEmpty && !_url.text.trim().startsWith('https://'))
      'The source link must start with https://.',
  ];

  Future<void> _save({required bool submit}) async {
    final p = _check();
    setState(() => _problems = p);
    if (p.isNotEmpty || _busy) return;
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    try {
      final saved = await ref
          .read(hmApiProvider)
          .studioSaveLesson(
            {
              'topicId': _topicId!,
              'title': _title.text.trim(),
              'bodyMarkdown': _body.text.trim(),
              'sourceCitation': _citation.text.trim(),
              if (_url.text.trim().isNotEmpty) 'sourceUrl': _url.text.trim(),
            },
            id: widget.id,
            submit: submit,
          );
      messenger.success(studioSavedText(saved['status']));
      widget.onDone();
    } on Object catch (e) {
      if (e is HmApiException && e.problems.isNotEmpty) {
        setState(() => _problems = e.problems);
      }
      messenger.show(_err(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(deskExamsProvider); // every track, not only TNPSC
    if (_loading) return const DeskLoading();
    final enabled = _editable && !_busy;
    return _EditorFrame(
      title: widget.id == null
          ? 'New lesson'
          : 'Edit ${shortId('lesson', widget.id!)}',
      onBack: widget.onDone,
      left: DeskCard(
        title: 'Lesson',
        subtitle: 'Write in your own words from the textbook or official page.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_editable)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'This lesson is no longer a draft, so it cannot be edited.',
                  style: TextStyle(color: DeskColors.warning),
                ),
              ),
            _TopicPicker(
              exam: _exam,
              topicId: _topicId,
              enabled: enabled && widget.id == null,
              onExam: (e) => setState(() {
                _exam = e;
                _topicId = null;
              }),
              onTopic: (t) => setState(() => _topicId = t),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('lesson-title'),
              controller: _title,
              enabled: enabled,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('lesson-body'),
              controller: _body,
              enabled: enabled,
              minLines: 12,
              maxLines: 30,
              decoration: const InputDecoration(
                labelText: 'Lesson (Markdown: # heading, - bullet, **bold**)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'About $_minutes min read',
              style: const TextStyle(color: DeskColors.muted),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('lesson-citation'),
              controller: _citation,
              enabled: enabled,
              decoration: const InputDecoration(
                labelText: 'Source title (required)',
                hintText: 'TN Class 10 Social Science, Unit 3',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _url,
              enabled: enabled,
              decoration: const InputDecoration(
                labelText: 'Source link (https://)',
              ),
            ),
            if (_problems.isNotEmpty) ...[
              const SizedBox(height: 14),
              _Problems(_problems),
            ],
          ],
        ),
      ),
      right: DeskCard(
        title: 'Preview',
        child: _PhoneFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title.text.isEmpty ? 'Lesson title' : _title.text,
                style: const TextStyle(
                  color: Color(0xFF2B2418),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              if (_body.text.trim().isEmpty)
                const Text(
                  'Your lesson appears here.',
                  style: TextStyle(color: Color(0xFF2B2418), height: 1.45),
                )
              else
                // The same parser and renderer as the app's lesson reader, in its warm light theme.
                Theme(
                  data: HmTheme.light(),
                  child: HmMarkdown(blocks: parseMarkdown(_body.text)),
                ),
            ],
          ),
        ),
      ),
      footer: _EditorButtons(
        busy: _busy,
        enabled: _editable,
        onSave: () => _save(submit: false),
        onSubmit: () => _save(submit: true),
      ),
    );
  }
}

// ------------------------------------------------------------------ bulk import (design 24)

/// Columns of the CSV template, in order.
const importColumns = [
  'topic_id',
  'question',
  'option_a',
  'option_b',
  'option_c',
  'option_d',
  'correct',
  'explanation',
  'difficulty',
  'language',
  'source_kind',
  'source_title',
  'source_url',
  'exam',
  'year',
  'question_no',
];

/// RFC 4180-style CSV: quoted fields, doubled quotes, commas and newlines inside quotes.
List<List<String>> parseCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        field.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      row.add(field.toString());
      field.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(field.toString());
      field.clear();
      if (row.any((f) => f.trim().isNotEmpty)) rows.add(row);
      row = <String>[];
    } else {
      field.write(c);
    }
  }
  row.add(field.toString());
  if (row.any((f) => f.trim().isNotEmpty)) rows.add(row);
  return rows;
}

/// One parsed row: the draft to send, or the reasons it cannot be sent.
typedef ImportRow = ({
  int row,
  Map<String, Object>? draft,
  List<String> problems,
});

const _letters = ['a', 'b', 'c', 'd'];
final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

List<ImportRow> rowsFromCsv(String text) {
  final all = parseCsv(text);
  if (all.isEmpty) return const [];
  final header = [for (final h in all.first) h.trim().toLowerCase()];
  final hasHeader = header.contains('question');
  final cols = hasHeader ? header : importColumns;
  final body = hasHeader ? all.skip(1) : all;
  var n = 0;
  return [
    for (final r in body)
      () {
        n++;
        String v(String c) {
          final i = cols.indexOf(c);
          return i >= 0 && i < r.length ? r[i].trim() : '';
        }

        final p = <String>[];
        if (!_uuid.hasMatch(v('topic_id'))) {
          p.add('topic_id must be a topic id.');
        }
        if (v('question').length < 10) p.add('Question is too short.');
        final opts = [
          v('option_a'),
          v('option_b'),
          v('option_c'),
          v('option_d'),
        ];
        if (opts.any((o) => o.isEmpty)) p.add('All four options are needed.');
        final correct = v('correct').toLowerCase();
        if (!_letters.contains(correct)) p.add('correct must be A, B, C or D.');
        if (v('explanation').length < 10) p.add('Explanation is too short.');
        final difficulty = int.tryParse(v('difficulty')) ?? 3;
        if (difficulty < 1 || difficulty > 5) {
          p.add('difficulty must be 1 to 5.');
        }
        final kind = v('source_kind').isEmpty ? 'textbook' : v('source_kind');
        if (!['pyq', 'textbook', 'official', 'original'].contains(kind)) {
          p.add('source_kind must be pyq, textbook, official or original.');
        }
        if (v('source_title').length < 3) p.add('source_title is required.');
        final url = v('source_url');
        if (url.isNotEmpty && !url.startsWith('https://')) {
          p.add('source_url must start with https://.');
        }
        final year = int.tryParse(v('year'));
        if (kind == 'pyq' && (year == null || v('exam').isEmpty)) {
          p.add('A past-paper row needs exam and year.');
        }
        return (
          row: n,
          problems: p,
          draft: p.isNotEmpty
              ? null
              : <String, Object>{
                  'topicId': v('topic_id'),
                  'stem': v('question'),
                  'options': [
                    for (var i = 0; i < 4; i++)
                      {'id': _letters[i], 'text': opts[i]},
                  ],
                  'correctOptionIds': [correct],
                  'explanationMarkdown': v('explanation'),
                  'difficulty': difficulty,
                  'language': v('language') == 'ta' ? 'ta' : 'en',
                  'source': {
                    'citation': v('source_title'),
                    if (url.isNotEmpty) 'url': url,
                    'kind': kind,
                  },
                  if (kind == 'pyq')
                    'pyq': {
                      'examCode': v('exam'),
                      'year': ?year,
                      'number': ?int.tryParse(v('question_no')),
                    },
                },
        );
      }(),
  ];
}

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _csv = TextEditingController();
  List<ImportRow> _rows = const [];
  Map<String, dynamic>? _result;
  bool _busy = false;

  @override
  void dispose() {
    _csv.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final valid = [for (final r in _rows) ?r.draft];
    if (valid.isEmpty || _busy) return;
    if (valid.length > 200) {
      HmToast.success(context, 'Import up to 200 rows at a time.');
      return;
    }
    setState(() => _busy = true);
    try {
      final r = await ref.read(hmApiProvider).studioImport(valid);
      setState(() => _result = r);
    } on Object catch (e) {
      if (mounted) {
        HmToast.error(context, _err(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ok = _rows.where((r) => r.draft != null).length;
    final bad = _rows.length - ok;
    final result = _result;
    return DeskPage(
      title: 'Bulk import',
      subtitle:
          'Paste rows from a spreadsheet saved as CSV. Valid rows become drafts; nothing is published by import.',
      pic: HmPic.meyReading,
      actions: [
        DeskButton(
          label: 'Back to Studio',
          primary: false,
          onPressed: widget.onDone,
        ),
      ],
      stats: [
        DeskStat(
          label: 'Rows',
          value: '${_rows.length}',
          icon: Icons.table_rows_outlined,
        ),
        DeskStat(
          label: 'Ready',
          value: '$ok',
          icon: Icons.check_circle_outline_rounded,
          valueColor: DeskColors.success,
        ),
        DeskStat(
          label: 'Need fixing',
          value: '$bad',
          icon: Icons.error_outline_rounded,
          valueColor: bad > 0 ? DeskColors.danger : null,
        ),
      ],
      children: [
        DeskCard(
          title: 'Paste CSV',
          subtitle:
              'Columns: ${importColumns.join(', ')}. A header row is optional.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('import-csv'),
                controller: _csv,
                minLines: 8,
                maxLines: 16,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'topic_id,question,option_a,…',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                children: [
                  DeskButton(
                    key: const Key('import-check'),
                    label: 'Check rows',
                    primary: false,
                    onPressed: () => setState(() {
                      _rows = rowsFromCsv(_csv.text);
                      _result = null;
                    }),
                  ),
                  DeskButton(
                    key: const Key('import-go'),
                    label: 'Import $ok as drafts',
                    busy: _busy,
                    onPressed: ok == 0 ? null : _import,
                  ),
                ],
              ),
            ],
          ),
        ),
        if (result != null)
          DeskCard(
            key: const Key('import-result'),
            title: 'Imported ${result['created']} questions',
            child: Text(
              (result['errors'] as List? ?? const []).isEmpty
                  ? 'Every row passed the checks. See their status under My items.'
                  : 'Some rows were skipped by the server: ${(result['errors'] as List).map((e) => 'row ${(e as Map)['row']}').join(', ')}.',
              style: const TextStyle(color: DeskColors.text),
            ),
          ),
        const _TopicIds(),
        if (bad > 0)
          DeskCard(
            title: 'Validation report',
            child: Column(
              children: [
                for (final r in _rows.where((r) => r.draft == null))
                  DeskRow(
                    title: 'Row ${r.row}',
                    subtitle: r.problems.join(' '),
                    chip: const DeskChip('Fix', color: DeskColors.danger),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Topic ids for the CSV, per exam, so creators can copy them.
class _TopicIds extends ConsumerStatefulWidget {
  const _TopicIds();
  @override
  ConsumerState<_TopicIds> createState() => _TopicIdsState();
}

class _TopicIdsState extends ConsumerState<_TopicIds> {
  String _exam = deskExams.keys.first;

  @override
  Widget build(BuildContext context) {
    ref.watch(deskExamsProvider); // every track, not only TNPSC
    final topics = ref.watch(studioTopicsProvider(_exam));
    return DeskCard(
      title: 'Topic ids',
      subtitle: 'Copy the id of the topic each row belongs to.',
      trailing: DropdownButton<String>(
        value: _exam,
        underline: const SizedBox.shrink(),
        dropdownColor: DeskColors.raised,
        items: [
          for (final e in studioExams.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) => setState(() => _exam = v ?? _exam),
      ),
      child: topics.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: _err(e),
          onAction: () => ref.invalidate(studioTopicsProvider(_exam)),
        ),
        data: (list) => list.isEmpty
            ? const DeskState(message: 'No topics for this exam yet.')
            : SizedBox(
                height: 260,
                child: ListView(
                  children: [
                    for (final t in list)
                      ListTile(
                        dense: true,
                        title: Text('${t['subject']} · ${t['name']}'),
                        subtitle: SelectableText('${t['id']}'),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
