// Ops: Automation log (D-2026-12-02-02). Everything the automation did on its own: questions published from official
// papers, questions taken down after learner reports, Exam Alerts published from official pages, topic tags. Staff
// undo any of them in bulk, and verify or unpublish auto-published questions by exam and year. Every action is audited.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) => e is HmApiException
    ? e.message
    : 'The request did not go through. Check your connection and try again.';

class AutomationKindFilter extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? k) => state = k;
}

final automationKindProvider = NotifierProvider<AutomationKindFilter, String?>(
  AutomationKindFilter.new,
);

final automationLogProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref
      .watch(hmApiProvider)
      .automationLog(kind: ref.watch(automationKindProvider), limit: 100),
);

const _kinds = {
  'question_published': 'Question published',
  'question_taken_down': 'Taken down by reports',
  'alert_published': 'Exam Alert published',
  'topic_tagged': 'Topic tagged',
  'paper_published': 'Official paper published',
  'bulk_topics_published': 'Syllabus topics published in bulk',
  'bulk_lessons_published': 'Lessons published in bulk',
  'bulk_questions_published': 'Questions published in bulk',
  'bulk_papers_approved': 'Paper questions approved in bulk',
};

String _when(Object? iso) {
  final t = DateTime.tryParse('$iso')?.toLocal();
  if (t == null) return '';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  required Key key,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: key,
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ==
    true;

class AutomationLogScreen extends ConsumerStatefulWidget {
  const AutomationLogScreen({super.key});

  @override
  ConsumerState<AutomationLogScreen> createState() =>
      _AutomationLogScreenState();
}

class _AutomationLogScreenState extends ConsumerState<AutomationLogScreen> {
  final _picked = <int>{};
  final _exam = TextEditingController();
  final _year = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _exam.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String> Function() f) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final msg = await f();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
      ref.invalidate(automationLogProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? get _examCode => _exam.text.trim().isEmpty ? null : _exam.text.trim();
  int? get _yearValue => int.tryParse(_year.text.trim());

  Future<void> _undo() async {
    final ids = _picked.toList();
    if (!await _confirm(
      context,
      title: 'Undo ${ids.length} actions?',
      body:
          'Published questions go back to the review queue, alerts are '
          'withdrawn and topic tags are cleared. This is recorded under your name.',
      action: 'Undo ${ids.length}',
      key: const Key('auto-undo-confirm'),
    )) {
      return;
    }
    await _run(() async {
      final r = await ref.read(hmApiProvider).undoAutomation(ids);
      _picked.clear();
      return 'Undid ${(r['undone'] as num?)?.toInt() ?? 0} actions.';
    });
  }

  Future<void> _verify() => _run(() async {
    final r = await ref
        .read(hmApiProvider)
        .bulkVerifyPaperQuestions(examCode: _examCode, year: _yearValue);
    return 'Marked ${(r['count'] as num?)?.toInt() ?? 0} questions as checked.';
  });

  Future<void> _unpublish() async {
    if (!await _confirm(
      context,
      title: 'Take these questions off learners?',
      body:
          'Every auto-published question that matches the exam and year goes '
          'back to the review queue.',
      action: 'Unpublish',
      key: const Key('auto-unpublish-confirm'),
    )) {
      return;
    }
    await _run(() async {
      final r = await ref
          .read(hmApiProvider)
          .bulkUnpublishPaperQuestions(examCode: _examCode, year: _yearValue);
      return 'Took ${(r['count'] as num?)?.toInt() ?? 0} questions off learners.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(automationLogProvider);
    final kind = ref.watch(automationKindProvider);
    return DeskPage(
      title: 'Automation log',
      subtitle:
          'What the automation published or changed on its own. Undo any '
          'action, and check auto-published questions in bulk.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(automationLogProvider),
      children: [
        DeskCard(
          title: 'Auto-published questions',
          subtitle:
              'Learners see them labelled "Auto-checked from the official '
              'paper" until you mark them checked. Leave exam or year empty '
              'to include all.',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: TextField(
                  key: const Key('auto-exam'),
                  controller: _exam,
                  decoration: const InputDecoration(
                    labelText: 'Exam code (e.g. tnpsc-group-4)',
                  ),
                ),
              ),
              SizedBox(
                width: 120,
                child: TextField(
                  key: const Key('auto-year'),
                  controller: _year,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Year'),
                ),
              ),
              DeskButton(
                key: const Key('auto-verify'),
                label: 'Mark checked',
                icon: Icons.verified_outlined,
                busy: _busy,
                onPressed: _busy ? null : _verify,
              ),
              DeskButton(
                key: const Key('auto-unpublish'),
                label: 'Unpublish',
                icon: Icons.unpublished_outlined,
                primary: false,
                onPressed: _busy ? null : _unpublish,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: const Text('Everything'),
              selected: kind == null,
              onSelected: (_) =>
                  ref.read(automationKindProvider.notifier).set(null),
            ),
            for (final e in _kinds.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: kind == e.key,
                onSelected: (_) =>
                    ref.read(automationKindProvider.notifier).set(e.key),
              ),
          ],
        ),
        const SizedBox(height: 12),
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(automationLogProvider),
          ),
          data: (d) {
            final items = [
              for (final i in (d['items'] as List? ?? const []))
                Map<String, dynamic>.from(i as Map),
            ];
            if (items.isEmpty) {
              return const DeskState(
                message: 'Nothing has been done automatically yet.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: DeskButton(
                    key: const Key('auto-undo'),
                    label: _picked.isEmpty
                        ? 'Undo selected'
                        : 'Undo ${_picked.length} selected',
                    icon: Icons.undo,
                    onPressed: _picked.isEmpty || _busy ? null : _undo,
                  ),
                ),
                const SizedBox(height: 8),
                for (final r in items) _entry(r),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _entry(Map<String, dynamic> r) {
    final id = (r['id'] as num).toInt();
    final undone = r['undoneAt'] != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DeskCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!undone)
              Checkbox(
                key: Key('auto-pick-$id'),
                value: _picked.contains(id),
                onChanged: (v) => setState(
                  () => v == true ? _picked.add(id) : _picked.remove(id),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.undo, size: 20),
              ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _kinds[r['kind']] ?? '${r['kind']}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text('${r['summary']}'),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (r['examCode'] != null) '${r['examCode']}',
                      _when(r['createdAt']),
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (undone) const DeskChip('Undone'),
          ],
        ),
      ),
    );
  }
}
