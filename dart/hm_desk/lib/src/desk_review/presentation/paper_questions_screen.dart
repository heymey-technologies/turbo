// Review: questions read from official papers (r21 bolt D). Each one shows the question, its options, the answer taken
// from the official key (if there was one), the cropped figure picture and its source. A reviewer fixes mistakes,
// then approves or rejects. Nothing reaches learners before approval; pictures also need the setting
// papers.publish_figures.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';
import 'paper_review_panel.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

class PaperQuestionStatusFilter extends Notifier<String> {
  @override
  String build() => 'pending';
  void set(String s) => state = s;
}

final paperQuestionStatusProvider =
    NotifierProvider<PaperQuestionStatusFilter, String>(
      PaperQuestionStatusFilter.new,
    );

/// Sort and filters on the reader's review facts, and the page the reviewer is on (a stack of cursors).
class PaperQuestionView {
  const PaperQuestionView({
    this.sort = 'default',
    this.lowOnly = false,
    this.duplicatesOnly = false,
    this.autoOnly = false,
    this.cursors = const [null],
  });
  final String sort; // default | confidence_asc | confidence_desc
  final bool lowOnly; // only drafts the reader was under 60% sure of
  final bool duplicatesOnly;
  final bool autoOnly; // only drafts that passed every automatic check
  final List<String?> cursors;
  int get page => cursors.length;
  PaperQuestionView copyWith({
    String? sort,
    bool? lowOnly,
    bool? duplicatesOnly,
    bool? autoOnly,
    List<String?>? cursors,
  }) => PaperQuestionView(
    sort: sort ?? this.sort,
    lowOnly: lowOnly ?? this.lowOnly,
    duplicatesOnly: duplicatesOnly ?? this.duplicatesOnly,
    autoOnly: autoOnly ?? this.autoOnly,
    cursors: cursors ?? const [null],
  );
}

class PaperQuestionViewNotifier extends Notifier<PaperQuestionView> {
  @override
  PaperQuestionView build() => const PaperQuestionView();
  void set(PaperQuestionView v) => state = v;
  void next(String cursor) =>
      state = state.copyWith(cursors: [...state.cursors, cursor]);
  void previous() => state = state.copyWith(
    cursors: state.cursors.sublist(0, state.cursors.length - 1),
  );
}

final paperQuestionViewProvider =
    NotifierProvider<PaperQuestionViewNotifier, PaperQuestionView>(
      PaperQuestionViewNotifier.new,
    );

final deskPaperQuestionsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
      final v = ref.watch(paperQuestionViewProvider);
      // Sorting by confidence needs offset paging on the server; a low-only filter implies it.
      final sort = v.sort == 'default' && v.lowOnly ? 'confidence_asc' : v.sort;
      return ref
          .watch(hmApiProvider)
          .deskPaperQuestions(
            status: ref.watch(paperQuestionStatusProvider),
            sort: sort,
            maxConfidence: v.lowOnly ? 0.6 : null,
            duplicatesOnly: v.duplicatesOnly,
            cursor: v.cursors.last,
            reviewState: v.autoOnly ? 'auto_checked' : null,
          );
    });

class PaperQuestionsScreen extends ConsumerWidget {
  const PaperQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskPaperQuestionsProvider);
    final status = ref.watch(paperQuestionStatusProvider);
    final counts = Map<String, dynamic>.from(
      (data.value?['counts'] as Map?) ?? const {},
    );
    return DeskPage(
      title: 'Paper questions',
      subtitle:
          'Questions read from official papers. Check each one against the '
          'PDF it came from, fix anything the reader got wrong, then approve '
          'or reject. Only approved questions reach learners.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(deskPaperQuestionsProvider),
      stats: [
        DeskStat(
          label: 'Waiting',
          value: '${counts['pending'] ?? 0}',
          icon: Icons.hourglass_empty,
        ),
        DeskStat(
          label: 'Auto-checked',
          value: '${counts['autoChecked'] ?? 0}',
          icon: Icons.fact_check_outlined,
        ),
        DeskStat(
          label: 'Approved',
          value: '${counts['approved'] ?? 0}',
          icon: Icons.check_circle_outline,
        ),
        DeskStat(
          label: 'Rejected',
          value: '${counts['rejected'] ?? 0}',
          icon: Icons.block,
        ),
      ],
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final s in const ['pending', 'approved', 'rejected'])
              ChoiceChip(
                label: Text(s[0].toUpperCase() + s.substring(1)),
                selected: status == s,
                onSelected: (_) {
                  ref.read(paperQuestionStatusProvider.notifier).set(s);
                  ref
                      .read(paperQuestionViewProvider.notifier)
                      .set(ref.read(paperQuestionViewProvider).copyWith());
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        const _ReviewFilters(),
        const SizedBox(height: 12),
        if (status == 'pending' && ((counts['autoChecked'] as num?) ?? 0) > 0)
          _AutoCheckedBatch(count: (counts['autoChecked'] as num).toInt()),
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(deskPaperQuestionsProvider),
          ),
          data: (d) {
            final items = [
              for (final i in (d['items'] as List? ?? const []))
                Map<String, dynamic>.from(i as Map),
            ];
            if (items.isEmpty) {
              return const DeskState(message: 'No questions in this list.');
            }
            final next = d['nextCursor'] as String?;
            final view = ref.watch(paperQuestionViewProvider);
            return Column(
              children: [
                for (final q in items) PaperQuestionCard(question: q),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      key: const Key('pq-prev'),
                      onPressed: view.page > 1
                          ? () => ref
                                .read(paperQuestionViewProvider.notifier)
                                .previous()
                          : null,
                      child: const Text('Previous page'),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('Page ${view.page}'),
                    ),
                    TextButton(
                      key: const Key('pq-next'),
                      onPressed: next == null
                          ? null
                          : () => ref
                                .read(paperQuestionViewProvider.notifier)
                                .next(next),
                      child: const Text('Next page'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ReviewFilters extends ConsumerWidget {
  const _ReviewFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(paperQuestionViewProvider);
    final n = ref.read(paperQuestionViewProvider.notifier);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Sort'),
        DropdownButton<String>(
          key: const Key('pq-sort'),
          value: v.sort,
          items: const [
            DropdownMenuItem(value: 'default', child: Text('Paper order')),
            DropdownMenuItem(
              value: 'confidence_asc',
              child: Text('Least sure first'),
            ),
            DropdownMenuItem(
              value: 'confidence_desc',
              child: Text('Most sure first'),
            ),
          ],
          onChanged: (s) => n.set(v.copyWith(sort: s)),
        ),
        FilterChip(
          key: const Key('pq-low-only'),
          label: const Text('Under 60% sure'),
          selected: v.lowOnly,
          onSelected: (b) => n.set(v.copyWith(lowOnly: b)),
        ),
        FilterChip(
          key: const Key('pq-dup-only'),
          label: const Text('Possible duplicates'),
          selected: v.duplicatesOnly,
          onSelected: (b) => n.set(v.copyWith(duplicatesOnly: b)),
        ),
        FilterChip(
          key: const Key('pq-auto-only'),
          label: const Text('Auto-checked'),
          selected: v.autoOnly,
          onSelected: (b) => n.set(v.copyWith(autoOnly: b)),
        ),
      ],
    );
  }
}

/// The size of one request. "Approve all" repeats it until none is left (R30), so the server is never asked for more
/// than this at a time; the whole run is one batch in the Automation log per request, each undoable there.
const autoApproveLimit = 100;

/// Pending drafts that passed every automatic check (official key answer, four or five options, clean text, figure
/// present, no duplicate). They are still pending: this card is where a reviewer approves them, after a confirmation.
class _AutoCheckedBatch extends ConsumerStatefulWidget {
  const _AutoCheckedBatch({required this.count});
  final int count;

  @override
  ConsumerState<_AutoCheckedBatch> createState() => _AutoCheckedBatchState();
}

class _AutoCheckedBatchState extends ConsumerState<_AutoCheckedBatch> {
  bool _busy = false;
  String? _progress;

  Future<void> _approve() async {
    final n = widget.count;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Approve $n auto-checked questions?'),
        content: const Text(
          'They go live for learners once approved, in batches of 100. Each '
          'one is recorded under your name, and each batch can be undone from '
          'the Automation log. Spot-check a few with the "Auto-checked" filter '
          'first if you have not yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('pq-approve-auto-confirm'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text('Approve $n'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      var approved = 0;
      var failed = 0;
      // Chunk by chunk until nothing is left to try. A chunk that approved nothing, or only left drafts that failed, ends the run.
      for (var i = 0; i < 200 && mounted; i++) {
        final r = await ref
            .read(hmApiProvider)
            .approveAutoCheckedPaperQuestions(limit: autoApproveLimit);
        final done = (r['approved'] as num?)?.toInt() ?? 0;
        final bad = (r['failed'] as List?)?.length ?? 0;
        final left = (r['remaining'] as num?)?.toInt() ?? 0;
        approved += done;
        failed += bad;
        if (mounted) setState(() => _progress = '$approved of $n');
        if (done == 0 || left - bad <= 0) break;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            failed == 0
                ? 'Approved $approved questions.'
                : 'Approved $approved questions. $failed could not be '
                      'approved and stay in the list.',
          ),
        ),
      );
      ref.invalidate(deskPaperQuestionsProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DeskCard(
        title: '${widget.count} questions passed every automatic check',
        subtitle:
            'The answer matches the official key, four or five options were '
            'read cleanly, any figure the question mentions is attached, and '
            'it is not a duplicate. Nothing is live until you approve.',
        child: Align(
          alignment: Alignment.centerLeft,
          child: DeskButton(
            key: const Key('pq-approve-auto'),
            label: _busy && _progress != null
                ? 'Approving ($_progress)'
                : 'Approve all ${widget.count}',
            icon: Icons.done_all,
            busy: _busy,
            onPressed: _busy ? null : _approve,
          ),
        ),
      ),
    );
  }
}

/// One question for review. Public so tests can pump it.
class PaperQuestionCard extends ConsumerStatefulWidget {
  const PaperQuestionCard({super.key, required this.question});
  final Map<String, dynamic> question;

  @override
  ConsumerState<PaperQuestionCard> createState() => _PaperQuestionCardState();
}

class _PaperQuestionCardState extends ConsumerState<PaperQuestionCard> {
  late final _stem = TextEditingController(text: '${widget.question['stem']}');
  late final Map<String, TextEditingController> _opts = {
    for (final o in (widget.question['options'] as List? ?? const []))
      '${(o as Map)['id']}': TextEditingController(text: '${o['text']}'),
  };
  late String? _answer = widget.question['correctOptionId'] as String?;
  late List<String> _images = [
    for (final u in (widget.question['imageUrls'] as List? ?? const [])) '$u',
  ];
  final _note = TextEditingController();
  bool _busy = false;
  String? _error;

  bool get _pending => widget.question['status'] == 'pending';

  @override
  void dispose() {
    _stem.dispose();
    _note.dispose();
    for (final c in _opts.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
      ref.invalidate(deskPaperQuestionsProvider);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _err(e);
        });
      }
    }
  }

  bool get _descriptive => widget.question['kind'] == 'descriptive';

  /// Descriptive (CA, CS) questions have no options: only the text and pictures are edited.
  Map<String, Object?> _patchBody() => {
    'stem': _stem.text.trim(),
    if (!_descriptive) ...{
      'options': [
        for (final e in _opts.entries)
          {'id': e.key, 'text': e.value.text.trim()},
      ],
      'correctOptionId': _answer,
    },
    'imageUrls': _images,
  };

  Future<void> _save() => _run(
    () async => ref
        .read(hmApiProvider)
        .updateDeskPaperQuestion('${widget.question['id']}', _patchBody()),
  );

  Future<void> _decide(String decision) => _run(() async {
    if (decision == 'approve') await _saveQuiet();
    await ref
        .read(hmApiProvider)
        .decideDeskPaperQuestion('${widget.question['id']}', {
          'decision': decision,
          if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        });
  });

  Future<void> _saveQuiet() => ref
      .read(hmApiProvider)
      .updateDeskPaperQuestion('${widget.question['id']}', _patchBody());

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final text = Theme.of(context).textTheme;
    final fromKey = q['answerKeySource'] != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DeskCard(
        title:
            '${q['sourceTitle']}${q['year'] != null ? ' (${q['year']})' : ''}'
            ' · question ${q['questionNo']}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('pq-stem'),
              controller: _stem,
              enabled: _pending,
              minLines: 2,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'Question'),
            ),
            if (_images.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final u in _images)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(HmRadius.sm),
                          child: Image.network(
                            u,
                            key: Key('pq-image-$u'),
                            width: 320,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const SizedBox(
                              width: 320,
                              height: 80,
                              child: Center(child: Text('Picture not loading')),
                            ),
                          ),
                        ),
                        if (_pending)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              tooltip: 'Remove this picture',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(
                                () => _images = [..._images]..remove(u),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            if (_descriptive) ...[
              Text(
                q['marks'] == null
                    ? 'Descriptive question'
                    : 'Descriptive question · ${q['marks']} marks',
                style: text.titleSmall,
              ),
              const SizedBox(height: 6),
              Text('Official suggested answer', style: text.labelLarge),
              SelectableText(
                '${q['suggestedAnswer'] ?? 'Not matched yet. Approval needs the official suggested answer.'}',
                key: const Key('pq-suggested'),
              ),
              if (q['suggestedAnswerSource'] != null)
                Text(
                  'From ${q['suggestedAnswerSource']}',
                  style: text.bodySmall,
                ),
            ],
            for (final e in _opts.entries)
              Row(
                children: [
                  Radio<String>(
                    value: e.key,
                    // ignore: deprecated_member_use
                    groupValue: _answer,
                    // ignore: deprecated_member_use
                    onChanged: _pending
                        ? (v) => setState(() => _answer = v)
                        : null,
                  ),
                  Expanded(
                    child: TextField(
                      key: Key('pq-opt-${e.key}'),
                      controller: e.value,
                      enabled: _pending,
                      decoration: InputDecoration(labelText: 'Option ${e.key}'),
                    ),
                  ),
                ],
              ),
            if (q['review'] is Map) ...[
              const SizedBox(height: 8),
              PaperReviewPanel(
                review: Map<String, dynamic>.from(q['review'] as Map),
                pending: _pending,
                onAcceptTopic: (topicId) => _run(
                  () async => ref
                      .read(hmApiProvider)
                      .confirmDeskPaperTopic('${q['id']}', topicId),
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              _answer == null
                  ? 'No answer yet. Choose it from the official key before approving.'
                  : fromKey
                  ? 'Answer $_answer, from the official key.'
                  : 'Answer $_answer, set by a reviewer.',
              style: text.bodySmall,
            ),
            const SizedBox(height: 4),
            SelectableText('Source: ${q['sourceUrl']}', style: text.bodySmall),
            if (q['answerKeySource'] != null)
              SelectableText(
                'Key: ${q['answerKeySource']}',
                style: text.bodySmall,
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (_pending) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _note,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Note (optional, kept with the decision)',
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    key: const Key('pq-save'),
                    onPressed: _busy ? null : _save,
                    child: const Text('Save changes'),
                  ),
                  FilledButton(
                    key: const Key('pq-approve'),
                    onPressed: _busy ? null : () => _decide('approve'),
                    child: const Text('Approve'),
                  ),
                  TextButton(
                    key: const Key('pq-reject'),
                    onPressed: _busy ? null : () => _decide('reject'),
                    child: const Text('Reject'),
                  ),
                ],
              ),
            ] else if (q['reviewNote'] != null)
              Text('Note: ${q['reviewNote']}', style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
