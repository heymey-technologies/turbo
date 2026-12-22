// Previous year question papers (BOLT-0136): official papers and answer keys from each exam body's own site, opened as a PDF. Practice them question by question in the PYQ Vault, or as a timed mock in Exam Hall.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../study_map/application/study_providers.dart';
import '../../tracks/application/tracks_provider.dart';

import '../../common/ports.dart';
import '../../engage/presentation/next_step_panel.dart';
import '../domain/paper_taxonomy.dart';
import 'paper_library.dart';

const paperKinds = {
  'question_paper': 'Question paper',
  'answer_key': 'Answer key',
  'final_key': 'Final answer key',
};

final papersProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String?>(
      (ref, exam) => ref.watch(hmApiProvider).listPapers(examCode: exam),
    );

/// Questions read from the official papers of one exam that staff approved (honest empty list when none are).
final paperQuestionsProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>((ref, exam) async {
      final page = await ref
          .watch(hmApiProvider)
          .listPaperQuestions(exam, kind: 'single_choice');
      return [
        for (final q in (page['items'] as List? ?? const []))
          if (q is Map) q.cast<String, dynamic>(),
      ];
    });

class PapersScreen extends ConsumerStatefulWidget {
  const PapersScreen({
    super.key,
    this.initialExam,
    this.onOpenMocks,
    this.onOpenWritten,
  });
  final String? initialExam;

  /// Opens the written (descriptive) papers of the chosen exam: UPSC Mains, CA, CS. Hidden when null.
  final ValueChanged<String?>? onOpenWritten;

  /// Opens Exam Hall mocks. Hidden when null.
  final VoidCallback? onOpenMocks;

  @override
  ConsumerState<PapersScreen> createState() => _PapersScreenState();
}

class _PapersScreenState extends ConsumerState<PapersScreen> {
  late String? _exam = widget.initialExam;

  @override
  void initState() {
    super.initState();
    // Open on the learner's main exam, never on a fixed exam.
    if (_exam == null) {
      ref.read(mainExamCodeProvider.future).then((code) {
        if (mounted && code != null && _exam == null) {
          setState(() => _exam = code);
        }
      }, onError: (Object _) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final papers = ref.watch(papersProvider(_exam));
    return HmScreen(
      title: 'Question papers',
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(papersProvider(_exam)),
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            const HmMeySays(
              text:
                  'Pick a course, then a level, group, subject and session. Each paper opens as a PDF or downloads from the official site.',
              pose: HmPic.meyReading,
            ),
            if (widget.onOpenMocks != null) ...[
              const SizedBox(height: HmSpace.md),
              HmSecondaryButton(
                key: const Key('papers-open-mocks'),
                label: 'Take a timed mock in Exam Hall',
                icon: Icons.timer_outlined,
                onPressed: widget.onOpenMocks,
              ),
            ],
            if (widget.onOpenWritten != null) ...[
              const SizedBox(height: HmSpace.sm),
              HmSecondaryButton(
                key: const Key('papers-open-written'),
                label: 'Read written papers (Mains, CA, CS)',
                icon: Icons.article_outlined,
                onPressed: () => widget.onOpenWritten!(_exam),
              ),
            ],
            const SizedBox(height: HmSpace.md),
            Wrap(
              spacing: HmSpace.xs,
              runSpacing: HmSpace.xs,
              children: [
                ChoiceChip(
                  key: const Key('papers-exam-all'),
                  label: const Text('All exams'),
                  selected: _exam == null,
                  onSelected: (_) => setState(() => _exam = null),
                ),
                // Plan v2: one chip per exam that has papers (any exam body).
                for (final code in {
                  ...?ref
                      .watch(papersProvider(null))
                      .value
                      ?.map((x) => '${x['examCode']}'),
                })
                  ChoiceChip(
                    key: Key('papers-exam-$code'),
                    label: Text(examName(code)),
                    selected: _exam == code,
                    onSelected: (_) => setState(() => _exam = code),
                  ),
              ],
            ),
            const SizedBox(height: HmSpace.md),
            papers.when(
              loading: () => const HmSkeletonList(label: 'Loading papers'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(papersProvider(_exam)),
              ),
              data: (all) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PaperLibrary(
                    key: ValueKey('library-$_exam-${all.length}'),
                    papers: [for (final x in all) VaultPaper.fromJson(x)],
                  ),
                  if (all.isEmpty)
                    const EndOfListNext(
                      line: 'Meanwhile, here is your next study step.',
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: HmSpace.md),
                      child: Text(
                        'Papers come from the official exam website. Always confirm answers with the official final key.',
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ),
                ],
              ),
            ),
            if (_exam != null) PaperQuestionsSection(exam: _exam!),
          ],
        ),
      ),
    );
  }
}

/// "Questions from these papers": approved questions with their official key. Nothing shows as checked unless staff approved it.
class PaperQuestionsSection extends ConsumerWidget {
  const PaperQuestionsSection({super.key, required this.exam});

  final String exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final qs = ref.watch(paperQuestionsProvider(exam));
    return Padding(
      key: const Key('paper-questions'),
      padding: const EdgeInsets.only(top: HmSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HmSectionTitle('Questions from these papers'),
          qs.when(
            loading: () =>
                const HmSkeletonList(count: 2, label: 'Loading questions'),
            error: (e, _) => HmErrorView(
              message: messageOf(e),
              onRetry: () => ref.invalidate(paperQuestionsProvider(exam)),
            ),
            data: (items) {
              if (items.isEmpty) {
                return const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HmEmptyView(
                      title: 'No checked questions yet',
                      message:
                          'Questions from official papers show here only after our team has checked each one. Until then, open the paper itself above.',
                    ),
                    EndOfListNext(
                      line: 'Meanwhile, here is your next study step.',
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  for (final q in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: HmSpace.sm),
                      child: HmCard(
                        key: Key('paper-question-${q['id']}'),
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text(
                            '${q['year'] ?? ''} Q${q['questionNo']}: ${q['stem']}',
                            style: text.titleSmall,
                          ),
                          children: [
                            for (final o in (q['options'] as List? ?? const []))
                              if (o is Map)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text('${o['id']}. ${o['text']}'),
                                  ),
                                ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                q['correctOptionId'] == null
                                    ? 'No official answer key was found for this question.'
                                    : 'Answer: ${q['correctOptionId']} (from the official key)',
                                style: text.bodySmall?.copyWith(
                                  color: p.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
