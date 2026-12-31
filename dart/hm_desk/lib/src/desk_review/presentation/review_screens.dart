// Review Desk (BOLT-0126, designs 17–20): queue, question and lesson review, correction log.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

String shortId(String kind, String id) {
  final hex = id.replaceAll('-', '');
  final tail = hex.length > 6 ? hex.substring(hex.length - 6) : hex;
  return '${kind == 'lesson' ? 'L' : 'Q'}-${tail.toUpperCase()}';
}

const _statusLabel = {
  'draft': 'Needs changes',
  'in_review': 'In review',
  'published': 'Verified',
  'retired': 'Rejected',
  'superseded': 'Rejected',
};

Color _statusColor(String s) => switch (s) {
  'draft' => DeskColors.danger,
  'published' => DeskColors.success,
  'retired' || 'superseded' => DeskColors.muted,
  _ => DeskColors.amber,
};

/// Queue filters.
class ReviewFilter {
  const ReviewFilter({this.kind, this.status, this.q = '', this.offset = 0});
  final String? kind;
  final String? status;
  final String q;
  final int offset;
  ReviewFilter copy({
    String? Function()? kind,
    String? Function()? status,
    String? q,
    int? offset,
  }) => ReviewFilter(
    kind: kind == null ? this.kind : kind(),
    status: status == null ? this.status : status(),
    q: q ?? this.q,
    offset: offset ?? this.offset,
  );
}

class ReviewFilterNotifier extends Notifier<ReviewFilter> {
  @override
  ReviewFilter build() => const ReviewFilter();
  void set(ReviewFilter f) => state = f;
}

final reviewFilterProvider =
    NotifierProvider<ReviewFilterNotifier, ReviewFilter>(
      ReviewFilterNotifier.new,
    );

const reviewPageSize = 20;

final reviewSummaryProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).reviewSummary(),
);

final reviewQueueProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final f = ref.watch(reviewFilterProvider);
  return ref
      .watch(hmApiProvider)
      .reviewQueue(
        kind: f.kind,
        status: f.status,
        q: f.q,
        offset: f.offset,
        limit: reviewPageSize,
      );
});

List<Map<String, dynamic>> _items(Map<String, dynamic>? page) => [
  for (final i in (page?['items'] as List? ?? const []))
    if (i is Map) i.cast<String, dynamic>(),
];

int _n(Map<String, dynamic>? m, String k) => m?[k] is int ? m![k] as int : 0;

/// Design 17 (queue) with 18/19 (review one item) opened in place.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, this.onOpenCorrections});
  final VoidCallback? onOpenCorrections;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  int? _open;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(reviewQueueProvider);
    ref.invalidate(reviewSummaryProvider);
  }

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(reviewQueueProvider);
    final items = _items(queue.value);
    final total = _n(queue.value, 'total');
    final f = ref.watch(reviewFilterProvider);
    final open = _open;
    if (open != null && open < items.length) {
      return ReviewItemView(
        key: ValueKey(items[open]['id']),
        item: items[open],
        position: f.offset + open + 1,
        total: total,
        onBack: () {
          setState(() => _open = null);
          _refresh();
        },
        onPrevious: open > 0 ? () => setState(() => _open = open - 1) : null,
        onNext: open + 1 < items.length
            ? () => setState(() => _open = open + 1)
            : null,
        onDecided: () {
          // The decided item leaves the queue; the same index now shows the next one.
          ref.invalidate(reviewSummaryProvider);
          ref.invalidate(reviewQueueProvider);
          setState(() {});
        },
      );
    }
    final summary = ref.watch(reviewSummaryProvider);
    String s(String k) => summary.whenOrNull(data: (m) => '${_n(m, k)}') ?? '–';
    void setFilter(ReviewFilter n) =>
        ref.read(reviewFilterProvider.notifier).set(n);
    return DeskPage(
      title: 'Review queue',
      subtitle:
          'Items the automatic checks held back or a person sent back. Everything else is already live; check it any time under Questions.',
      pic: HmPic.meyThink,
      onRefresh: () async => _refresh(),
      actions: [
        DeskButton(
          key: const Key('review-start'),
          label: 'Start reviewing',
          onPressed: items.isEmpty ? null : () => setState(() => _open = 0),
        ),
        if (widget.onOpenCorrections != null)
          DeskButton(
            label: 'Correction log',
            primary: false,
            onPressed: widget.onOpenCorrections,
          ),
      ],
      stats: [
        DeskStat(
          label: 'Questions waiting',
          value: s('questionsWaiting'),
          icon: Icons.description_outlined,
        ),
        DeskStat(
          label: 'Lessons waiting',
          value: s('lessonsWaiting'),
          icon: Icons.menu_book_outlined,
        ),
        DeskStat(
          label: 'Verified this week',
          value: s('verifiedThisWeek'),
          icon: Icons.check_circle_outline_rounded,
          valueColor: DeskColors.success,
        ),
        DeskStat(
          label: 'Rejected',
          value: s('rejectedTotal'),
          icon: Icons.cancel_outlined,
          sub: 'All time',
        ),
        DeskStat(
          label: 'Reports of mistakes',
          value: s('reportsOpen'),
          icon: Icons.warning_amber_rounded,
          sub: 'From aspirants, open',
          onTap: widget.onOpenCorrections,
        ),
      ],
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Drop(
              label: 'Type',
              value: f.kind,
              options: const {
                null: 'All types',
                'question': 'Questions',
                'lesson': 'Lessons',
              },
              onChanged: (v) => setFilter(f.copy(kind: () => v, offset: 0)),
            ),
            _Drop(
              label: 'Status',
              value: f.status,
              options: const {
                null: 'All waiting',
                'in_review': 'In review',
                'draft': 'Needs changes',
              },
              onChanged: (v) => setFilter(f.copy(status: () => v, offset: 0)),
            ),
            SizedBox(
              width: 320,
              child: TextField(
                key: const Key('review-search'),
                controller: _search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search preview text…',
                  isDense: true,
                ),
                onSubmitted: (v) => setFilter(f.copy(q: v.trim(), offset: 0)),
              ),
            ),
          ],
        ),
        DeskCard(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: queue.when(
            loading: () => const DeskLoading(),
            error: (e, _) =>
                DeskState.error(message: _err(e), onAction: _refresh),
            data: (_) => items.isEmpty
                ? const DeskState(
                    message: 'All clear. Nothing waiting for review.',
                  )
                : Column(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        _QueueRow(
                          item: items[i],
                          onTap: () => setState(() => _open = i),
                        ),
                      _Pager(
                        offset: f.offset,
                        shown: items.length,
                        total: total,
                        onPage: (o) => setFilter(f.copy(offset: o)),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.item, required this.onTap});
  final Map<String, dynamic> item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kind = '${item['kind']}';
    final status = '${item['status']}';
    final source = item['sourceKind'] as String?;
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return InkWell(
      key: Key('review-row-${item['id']}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(HmRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: DeskColors.border)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              child: Text(
                shortId(kind, '${item['id']}'),
                style: const TextStyle(
                  color: DeskColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item['preview']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DeskColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!wide)
                    Text(
                      '${item['topicLabel'] ?? ''} · ${deskAgo('${item['createdAt']}')}',
                      style: const TextStyle(
                        color: DeskColors.muted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            if (wide) ...[
              SizedBox(
                width: 180,
                child: Text(
                  '${item['topicLabel'] ?? '–'}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: DeskColors.text),
                ),
              ),
              SizedBox(
                width: 130,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DeskChip(
                    source == 'pyq'
                        ? 'Official paper'
                        : source == null
                        ? 'No source'
                        : source == 'original'
                        ? 'Original'
                        : 'Textbook',
                    color: source == null
                        ? DeskColors.danger
                        : DeskColors.muted,
                  ),
                ),
              ),
              SizedBox(
                width: 80,
                child: Text(
                  deskAgo('${item['createdAt']}'),
                  style: const TextStyle(color: DeskColors.muted),
                ),
              ),
            ],
            DeskChip(
              _statusLabel[status] ?? status,
              color: _statusColor(status),
              solid: status == 'in_review',
            ),
          ],
        ),
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({
    required this.offset,
    required this.shown,
    required this.total,
    required this.onPage,
  });
  final int offset;
  final int shown;
  final int total;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Showing ${offset + 1}–${offset + shown} of $total items',
            style: const TextStyle(color: DeskColors.muted),
          ),
        ),
        IconButton(
          tooltip: 'Previous page',
          onPressed: offset > 0
              ? () => onPage((offset - reviewPageSize).clamp(0, offset))
              : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        IconButton(
          tooltip: 'Next page',
          onPressed: offset + shown < total
              ? () => onPage(offset + reviewPageSize)
              : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
  );
}

class _Drop extends StatelessWidget {
  const _Drop({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String label;
  final String? value;
  final Map<String?, String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: DeskColors.surface,
      borderRadius: BorderRadius.circular(HmRadius.md),
      border: Border.all(color: DeskColors.border),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String?>(
        value: value,
        dropdownColor: DeskColors.raised,
        hint: Text(label),
        items: [
          for (final e in options.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: onChanged,
      ),
    ),
  );
}

/// Designs 18 and 19: one item, its source, a checklist, and the decision bar. Keys V, N, J and K work.
class ReviewItemView extends ConsumerStatefulWidget {
  const ReviewItemView({
    super.key,
    required this.item,
    required this.position,
    required this.total,
    required this.onBack,
    required this.onDecided,
    this.onNext,
    this.onPrevious,
  });

  final Map<String, dynamic> item;
  final int position;
  final int total;
  final VoidCallback onBack;
  final VoidCallback onDecided;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  @override
  ConsumerState<ReviewItemView> createState() => _ReviewItemViewState();
}

const questionChecklist = [
  'Answer matches the official key or source',
  'Options are distinct',
  'Explanation is correct and original',
  'No copied coaching text',
  'Syllabus unit is correct',
];

const lessonChecklist = [
  'Facts traceable to the source',
  'Written originally, not copied',
  'Reads well at 200% text',
  'Tamil content correct (if any)',
];

class _ReviewItemViewState extends ConsumerState<ReviewItemView> {
  late Future<Map<String, dynamic>> _detail;
  final _note = TextEditingController();
  final _focus = FocusNode();
  late List<bool> _checks;
  bool _busy = false;

  String get _kind => '${widget.item['kind']}';
  String get _id => '${widget.item['id']}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final api = ref.read(hmApiProvider);
    _detail = _kind == 'lesson'
        ? api.lessonForReview(_id)
        : api.questionForReview(_id);
    _checks = List.filled(
      (_kind == 'lesson' ? lessonChecklist : questionChecklist).length,
      false,
    );
  }

  @override
  void dispose() {
    _note.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _allChecked => _checks.every((c) => c);

  Future<void> _decide(String decision) async {
    if (_busy) return;
    final messenger = HmToast.of(context);
    if (decision == 'verify' && !_allChecked) {
      messenger.success('Tick every checklist item to verify.');
      return;
    }
    if (decision != 'verify' && _note.text.trim().length < 3) {
      messenger.show(
        'Add a short note so the creator knows what to change.',
        kind: HmToastKind.warning,
      );
      return;
    }
    if (decision == 'reject') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => HmDialog(
          title: const Text('Reject this item?'),
          content: const Text(
            'It will never be shown to aspirants. The creator sees your note.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('review-reject-confirm'),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Reject'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(hmApiProvider)
          .reviewDecide(
            kind: _kind,
            id: _id,
            decision: decision,
            note: _note.text,
          );
      messenger.success(switch (decision) {
        'verify' => 'Verified. It is now live for aspirants.',
        'needs_changes' => 'Sent back to the creator.',
        _ => 'Rejected.',
      });
      if (mounted) setState(() => _busy = false);
      widget.onDecided();
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyV): () => _decide('verify'),
        const SingleActivator(LogicalKeyboardKey.keyN): () =>
            _decide('needs_changes'),
        const SingleActivator(LogicalKeyboardKey.keyK): () =>
            widget.onNext?.call(),
        const SingleActivator(LogicalKeyboardKey.keyJ): () =>
            widget.onPrevious?.call(),
      },
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _detail,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return DeskState.error(
                      message: _err(snap.error!),
                      onAction: () => setState(_load),
                    );
                  }
                  if (!snap.hasData) return const DeskLoading();
                  final d = snap.data!;
                  final preview = _kind == 'lesson'
                      ? _LessonPreview(d)
                      : _QuestionPreview(d);
                  final side = _SourcePanel(
                    detail: d,
                    kind: _kind,
                    checks: _checks,
                    onCheck: (i, v) => setState(() => _checks[i] = v),
                  );
                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 28 : 14,
                      16,
                      wide ? 28 : 14,
                      24,
                    ),
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: 8,
                        children: [
                          TextButton.icon(
                            key: const Key('review-back'),
                            onPressed: widget.onBack,
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Back to queue'),
                          ),
                          Text(
                            '${widget.position} of ${widget.total}   ·   Shortcuts: V verify · N needs changes · J/K previous/next',
                            style: const TextStyle(color: DeskColors.muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (wide)
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 3, child: preview),
                              const SizedBox(width: 20),
                              Expanded(flex: 2, child: side),
                            ],
                          ),
                        )
                      else ...[
                        preview,
                        const SizedBox(height: 16),
                        side,
                      ],
                    ],
                  );
                },
              ),
            ),
            _DecisionBar(
              note: _note,
              busy: _busy,
              canVerify: _allChecked,
              onNeedsChanges: () => _decide('needs_changes'),
              onReject: () => _decide('reject'),
              onVerify: () => _decide('verify'),
              onNext: widget.onNext,
            ),
          ],
        ),
      ),
    );
  }
}

const _cream = Color(0xFFF8F1E4);
const _ink = Color(0xFF2B2418);

class _QuestionPreview extends StatelessWidget {
  const _QuestionPreview(this.d);
  final Map<String, dynamic> d;

  @override
  Widget build(BuildContext context) {
    final correct = {
      for (final c in (d['correctOptionIds'] as List? ?? const [])) '$c',
    };
    final options = [
      for (final o in (d['options'] as List? ?? const []))
        if (o is Map) o,
    ];
    const letters = 'ABCDEFGH';
    return Container(
      padding: const EdgeInsets.all(HmSpace.xxl),
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(HmRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ID: ${shortId('question', '${d['id']}')} · Question preview',
            style: const TextStyle(
              color: _ink,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${d['topicLabel'] ?? ''}  ·  Difficulty ${d['difficulty']}/5  ·  ${d['language'] == 'ta' ? 'Tamil' : 'English'}',
            style: const TextStyle(color: Color(0xFF7A6E5C)),
          ),
          const SizedBox(height: 18),
          Text(
            '${d['stem']}',
            style: const TextStyle(
              color: _ink,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth >= 520 ? (c.maxWidth - 14) / 2 : c.maxWidth;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (var i = 0; i < options.length; i++)
                    SizedBox(
                      width: w,
                      child: _OptionTile(
                        letter: i < letters.length ? letters[i] : '?',
                        text: '${options[i]['text']}',
                        correct: correct.contains('${options[i]['id']}'),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(HmSpace.lg),
            decoration: BoxDecoration(
              color: const Color(0xFFE9E1D3),
              borderRadius: BorderRadius.circular(HmRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Explanation',
                  style: TextStyle(color: Color(0xFF7A6E5C)),
                ),
                const SizedBox(height: 6),
                Text(
                  '${d['explanationMarkdown']}'.trim().isEmpty
                      ? 'No explanation yet.'
                      : '${d['explanationMarkdown']}',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.text,
    required this.correct,
  });
  final String letter;
  final String text;
  final bool correct;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    decoration: BoxDecoration(
      color: correct ? const Color(0xFFD9F5E6) : Colors.transparent,
      borderRadius: BorderRadius.circular(HmRadius.md),
      border: Border.all(
        color: correct ? DeskColors.success : const Color(0xFF3A3226),
        width: correct ? 2.5 : 1.2,
      ),
    ),
    child: Row(
      children: [
        Text(
          '$letter)  ',
          style: const TextStyle(
            color: _ink,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        Expanded(
          child: Text(text, style: const TextStyle(color: _ink, fontSize: 17)),
        ),
        if (correct)
          const Padding(
            padding: EdgeInsets.only(left: 8),
            child: Chip(
              avatar: Icon(Icons.check_rounded, size: 16),
              label: Text('Marked correct'),
              visualDensity: VisualDensity.compact,
            ),
          ),
      ],
    ),
  );
}

class _LessonPreview extends StatelessWidget {
  const _LessonPreview(this.d);
  final Map<String, dynamic> d;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(HmSpace.xxl),
    decoration: BoxDecoration(
      color: _cream,
      borderRadius: BorderRadius.circular(HmRadius.lg),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ID: ${shortId('lesson', '${d['id']}')} · Lesson preview',
          style: const TextStyle(
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          '${d['topicLabel'] ?? ''}  ·  ${d['readingMinutes']} min read  ·  version ${d['version']}',
          style: const TextStyle(color: Color(0xFF7A6E5C)),
        ),
        const SizedBox(height: 16),
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(HmSpace.xl),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(HmRadius.xl),
              border: Border.all(color: const Color(0xFF2B2418), width: 6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${d['title']}',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                // The same parser and renderer as the app's lesson reader, in its warm light theme.
                Theme(
                  data: HmTheme.light(),
                  child: HmMarkdown(
                    blocks: parseMarkdown('${d['bodyMarkdown'] ?? ''}'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _SourcePanel extends StatelessWidget {
  const _SourcePanel({
    required this.detail,
    required this.kind,
    required this.checks,
    required this.onCheck,
  });
  final Map<String, dynamic> detail;
  final String kind;
  final List<bool> checks;
  final void Function(int, bool) onCheck;

  @override
  Widget build(BuildContext context) {
    final src = detail['source'] is Map ? detail['source'] as Map : null;
    final citation = kind == 'lesson'
        ? '${detail['sourceCitation'] ?? ''}'
        : '${src?['citation'] ?? ''}';
    final url = kind == 'lesson' ? detail['sourceUrl'] : src?['url'];
    final pyq = detail['pyq'] is Map
        ? detail['pyq'] as Map
        : const <String, Object?>{};
    final list = kind == 'lesson' ? lessonChecklist : questionChecklist;
    return DeskCard(
      title: 'Source & verification check',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(HmSpace.lg),
            decoration: BoxDecoration(
              color: DeskColors.raised,
              borderRadius: BorderRadius.circular(HmRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Source check',
                  style: TextStyle(
                    color: DeskColors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  citation.trim().isEmpty
                      ? 'No source. This item cannot be verified.'
                      : citation,
                  style: TextStyle(
                    color: citation.trim().isEmpty
                        ? DeskColors.danger
                        : DeskColors.text,
                  ),
                ),
                if (url is String && url.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  SelectableText(
                    url,
                    style: const TextStyle(color: DeskColors.amber),
                  ),
                ],
                if (pyq['examCode'] != null) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      DeskChip('${pyq['examCode']}', color: DeskColors.muted),
                      if (pyq['year'] != null)
                        DeskChip('${pyq['year']}', color: DeskColors.muted),
                      if (pyq['number'] != null)
                        DeskChip(
                          'Q. ${pyq['number']}',
                          color: DeskColors.muted,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Verification checklist (tick all to verify)',
            style: TextStyle(
              color: DeskColors.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          for (var i = 0; i < list.length; i++)
            CheckboxListTile(
              key: Key('review-check-$i'),
              value: checks[i],
              onChanged: (v) => onCheck(i, v ?? false),
              title: Text(list[i]),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: DeskColors.success,
            ),
        ],
      ),
    );
  }
}

class _DecisionBar extends StatelessWidget {
  const _DecisionBar({
    required this.note,
    required this.busy,
    required this.canVerify,
    required this.onNeedsChanges,
    required this.onReject,
    required this.onVerify,
    this.onNext,
  });
  final TextEditingController note;
  final bool busy;
  final bool canVerify;
  final VoidCallback onNeedsChanges;
  final VoidCallback onReject;
  final VoidCallback onVerify;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final field = TextField(
      key: const Key('review-note'),
      controller: note,
      decoration: const InputDecoration(
        hintText: 'Add a review comment for the creator…',
        isDense: true,
      ),
    );
    final buttons = [
      DeskButton(
        key: const Key('review-needs-changes'),
        label: 'Needs changes',
        primary: false,
        onPressed: busy ? null : onNeedsChanges,
      ),
      TextButton(
        key: const Key('review-reject'),
        onPressed: busy ? null : onReject,
        child: const Text(
          'Reject',
          style: TextStyle(
            color: DeskColors.danger,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      FilledButton.icon(
        key: const Key('review-verify'),
        style: FilledButton.styleFrom(
          backgroundColor: DeskColors.success,
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
        ),
        onPressed: busy || !canVerify ? null : onVerify,
        icon: const Icon(Icons.verified_outlined),
        label: const Text(
          'Verify (V)',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      if (onNext != null)
        TextButton(onPressed: onNext, child: const Text('Next (K) →')),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: DeskColors.bg,
        border: Border(top: BorderSide(color: DeskColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: wide
            ? Row(
                children: [
                  buttons[0],
                  const SizedBox(width: 12),
                  Expanded(child: field),
                  const SizedBox(width: 12),
                  ...buttons.skip(1),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  field,
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: buttons,
                  ),
                ],
              ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Correction log (design 20)

class ReportStatusFilter extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? s) => state = s;
}

final reportStatusFilterProvider =
    NotifierProvider<ReportStatusFilter, String?>(ReportStatusFilter.new);

final reviewReportsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final s = ref.watch(reportStatusFilterProvider);
  return ref.watch(hmApiProvider).reviewReports(status: s, limit: 50);
});

const reportStatusLabels = {
  'received': 'New',
  'triaged': 'Confirmed',
  'fixed': 'Fixed',
  'rejected': 'Not a mistake',
};

Color _reportColor(String s) => switch (s) {
  'fixed' => DeskColors.success,
  'rejected' => DeskColors.muted,
  _ => DeskColors.amber,
};

const reasonLabels = {
  'wrong_answer': 'Wrong answer',
  'unclear': 'Unclear',
  'outdated': 'Outdated',
  'typo': 'Typo',
  'other': 'Other',
};

class CorrectionLogScreen extends ConsumerStatefulWidget {
  const CorrectionLogScreen({super.key});

  @override
  ConsumerState<CorrectionLogScreen> createState() =>
      _CorrectionLogScreenState();
}

class _CorrectionLogScreenState extends ConsumerState<CorrectionLogScreen> {
  String? _selected;

  Future<void> _set(String id, String status) async {
    final messenger = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).setReportStatus(id, status);
      messenger.success('Marked ${reportStatusLabels[status]}.');
      ref.invalidate(reviewReportsProvider);
      ref.invalidate(reviewSummaryProvider);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(reviewReportsProvider);
    final status = ref.watch(reportStatusFilterProvider);
    final items = _items(reports.value);
    final selected = items.where((r) => r['id'] == _selected).firstOrNull;
    final wide = MediaQuery.sizeOf(context).width >= 1100;
    final list = DeskCard(
      title: 'Correction log',
      subtitle:
          'Reports from aspirants through "Report a mistake". Fix the item in Studio, then mark it fixed.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Drop(
            label: 'Status',
            value: status,
            options: const {
              null: 'All statuses',
              'received': 'New',
              'triaged': 'Confirmed',
              'fixed': 'Fixed',
              'rejected': 'Not a mistake',
            },
            onChanged: (v) =>
                ref.read(reportStatusFilterProvider.notifier).set(v),
          ),
          const SizedBox(height: 12),
          reports.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: _err(e),
              onAction: () => ref.invalidate(reviewReportsProvider),
            ),
            data: (_) => items.isEmpty
                ? const DeskState(message: 'No reports here.')
                : Column(
                    children: [
                      for (final r in items)
                        DeskRow(
                          key: Key('report-${r['id']}'),
                          title:
                              '${shortId('question', '${r['questionId']}')} · ${reasonLabels[r['reason']] ?? r['reason']}',
                          subtitle: '${r['note'] ?? r['stem'] ?? ''}',
                          chip: DeskChip(
                            reportStatusLabels['${r['status']}'] ??
                                '${r['status']}',
                            color: _reportColor('${r['status']}'),
                          ),
                          trailing: deskAgo('${r['createdAt']}'),
                          onTap: () => setState(() => _selected = '${r['id']}'),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
    final detail = selected == null
        ? null
        : _ReportDetail(
            report: selected,
            onClose: () => setState(() => _selected = null),
            onSet: (s) => _set('${selected['id']}', s),
          );
    return DeskPage(
      title: 'Correction log',
      subtitle:
          'Every reported mistake is checked, and fixes are recorded in the item history.',
      pic: HmPic.meyPuzzled,
      onRefresh: () async => ref.invalidate(reviewReportsProvider),
      children: [
        if (wide && detail != null)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: list),
                const SizedBox(width: 20),
                Expanded(flex: 2, child: detail),
              ],
            ),
          )
        else ...[
          ?detail,
          list,
        ],
      ],
    );
  }
}

class _ReportDetail extends StatelessWidget {
  const _ReportDetail({
    required this.report,
    required this.onClose,
    required this.onSet,
  });
  final Map<String, dynamic> report;
  final VoidCallback onClose;
  final ValueChanged<String> onSet;

  @override
  Widget build(BuildContext context) {
    final status = '${report['status']}';
    return DeskCard(
      key: const Key('report-detail'),
      title: 'Report details',
      trailing: IconButton(
        tooltip: 'Close',
        onPressed: onClose,
        icon: const Icon(Icons.close_rounded),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Item: ${shortId('question', '${report['questionId']}')} (question, version ${report['questionVersion']})',
            style: const TextStyle(
              color: DeskColors.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Status: ${reportStatusLabels[status] ?? status}',
            style: const TextStyle(color: DeskColors.muted),
          ),
          if (report['stem'] != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(HmSpace.lg),
              decoration: BoxDecoration(
                color: DeskColors.raised,
                borderRadius: BorderRadius.circular(HmRadius.md),
              ),
              child: Text(
                '${report['stem']}',
                style: const TextStyle(color: DeskColors.text),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Reason: ${reasonLabels[report['reason']] ?? report['reason']}',
            style: const TextStyle(color: DeskColors.text),
          ),
          if ((report['note'] as String?)?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '"${report['note']}"',
                style: const TextStyle(color: DeskColors.text),
              ),
            ),
          Text(
            'Reported ${deskAgo('${report['createdAt']}')}',
            style: const TextStyle(color: DeskColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (status != 'triaged')
                DeskButton(
                  key: const Key('report-confirm'),
                  label: 'Confirm mistake',
                  primary: false,
                  onPressed: () => onSet('triaged'),
                ),
              if (status != 'fixed')
                DeskButton(
                  key: const Key('report-fixed'),
                  label: 'Mark fixed',
                  onPressed: () => onSet('fixed'),
                ),
              if (status != 'rejected')
                TextButton(
                  key: const Key('report-reject'),
                  onPressed: () => onSet('rejected'),
                  child: const Text('Not a mistake'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
