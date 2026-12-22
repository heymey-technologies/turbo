// Descriptive question papers (r24): UPSC Mains (Essay, General Studies 1 to 4, optionals, the qualifying language
// papers), CA and CS. These are written on paper, so the app only shows the paper to read: no timer, no answers,
// no grading. Data comes through the adapter in data/descriptive_papers_adapter.dart.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../../reader/reader.dart';
import '../../study_map/application/study_providers.dart';
import '../../tracks/application/tracks_provider.dart';
import '../data/descriptive_papers_adapter.dart';

final descriptivePapersRepositoryProvider =
    Provider<DescriptivePapersRepository>(
      (ref) => ApiDescriptivePapersRepository(ref.watch(hmApiProvider)),
    );

/// Every checked descriptive paper of one exam, newest year first.
final descriptivePapersProvider = FutureProvider.autoDispose
    .family<List<DescriptivePaper>, String>(
      (ref, exam) =>
          ref.watch(descriptivePapersRepositoryProvider).papers(exam),
    );

String _marks(num m) => m == m.roundToDouble() ? '${m.toInt()}' : '$m';

/// Paper list: years as chips, then one card per sub-paper.
class DescriptivePapersScreen extends ConsumerStatefulWidget {
  const DescriptivePapersScreen({super.key, this.examCode});

  /// The exam to show. Null opens on the learner's main exam.
  final String? examCode;

  @override
  ConsumerState<DescriptivePapersScreen> createState() =>
      _DescriptivePapersScreenState();
}

class _DescriptivePapersScreenState
    extends ConsumerState<DescriptivePapersScreen> {
  int? _year;

  @override
  Widget build(BuildContext context) {
    final exam = widget.examCode ?? ref.watch(mainExamCodeProvider).value;
    final mainLoading =
        widget.examCode == null && ref.watch(mainExamCodeProvider).isLoading;
    return HmScreen(
      title: 'Written papers',
      body: switch ((exam, mainLoading)) {
        (_, true) => const HmSkeletonList(label: 'Loading papers'),
        (null, _) => const HmEmptyView(
          title: 'Pick your exam first',
          message:
              'Choose your main exam in Settings to see its written papers here.',
        ),
        (final String code, _) => _list(context, code),
      },
    );
  }

  Widget _list(BuildContext context, String exam) {
    final papers = ref.watch(descriptivePapersProvider(exam));
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return papers.when(
      loading: () => const HmSkeletonList(label: 'Loading papers'),
      error: (e, _) => HmFailureView(
        error: e,
        onRetry: () => ref.invalidate(descriptivePapersProvider(exam)),
      ),
      data: (all) {
        if (all.isEmpty) {
          return HmEmptyView(
            kind: HmIllustrationKind.book,
            title: 'No written papers for ${examName(exam)} yet',
            message:
                'Papers appear here after our team checks every question against the official paper.',
          );
        }
        final years = {for (final x in all) x.year}.toList();
        final shown = [
          for (final x in all)
            if (_year == null || x.year == _year) x,
        ];
        return RefreshIndicator(
          onRefresh: () async =>
              ref.invalidate(descriptivePapersProvider(exam)),
          child: ListView(
            key: const Key('descriptive-papers'),
            padding: const EdgeInsets.all(HmSpace.lg),
            children: [
              Text(
                'Read the real paper, then write your answers on paper with a clock beside you. '
                'The app does not time or mark written answers.',
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
              const SizedBox(height: HmSpace.md),
              if (years.length > 1)
                Wrap(
                  spacing: HmSpace.xs,
                  runSpacing: HmSpace.xs,
                  children: [
                    ChoiceChip(
                      key: const Key('descriptive-year-all'),
                      label: const Text('All years'),
                      selected: _year == null,
                      onSelected: (_) => setState(() => _year = null),
                    ),
                    for (final y in years)
                      ChoiceChip(
                        key: Key('descriptive-year-${y ?? 'na'}'),
                        label: Text(y == null ? 'Year not printed' : '$y'),
                        selected: _year == y,
                        onSelected: (_) => setState(() => _year = y),
                      ),
                  ],
                ),
              const SizedBox(height: HmSpace.md),
              for (final y in {for (final x in shown) x.year}) ...[
                HmSectionTitle(y == null ? 'Year not printed' : '$y'),
                for (final x in shown.where((s) => s.year == y))
                  Padding(
                    padding: const EdgeInsets.only(bottom: HmSpace.sm),
                    child: _PaperCard(paper: x),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PaperCard extends StatelessWidget {
  const _PaperCard({required this.paper});

  final DescriptivePaper paper;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final total = paper.totalMarks;
    final n = paper.questions.length;
    final facts = [
      n == 1 ? '1 question' : '$n questions',
      if (total != null) '${_marks(total)} marks',
    ].join(' · ');
    return HmCard(
      key: Key('descriptive-paper-${paper.key}'),
      semanticLabel: '${paper.title}, $facts. Opens the paper.',
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DescriptivePaperScreen(paper: paper),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.article_outlined, color: p.primaryText, size: 28),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paper.title,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  facts,
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

/// One paper, read only: every question with its marks, word limit, parts and pictures.
class DescriptivePaperScreen extends ConsumerWidget {
  const DescriptivePaperScreen({super.key, required this.paper});

  final DescriptivePaper paper;

  Future<void> _openLink(
    BuildContext context,
    WidgetRef ref,
    String url,
  ) async {
    final toast = HmToast.of(context);
    final ok = await ref.read(linkOpenerProvider).open(url);
    if (!ok) {
      toast.show(
        'Could not open the link. Check your connection and try again.',
        kind: HmToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final total = paper.totalMarks;
    return HmScreen(
      title: paper.year == null ? paper.title : '${paper.title}, ${paper.year}',
      body: ListView(
        key: const Key('descriptive-paper-view'),
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          Wrap(
            spacing: HmSpace.xs,
            runSpacing: HmSpace.xs,
            children: [
              HmTag(label: examName(paper.examCode), dense: true),
              if (paper.year != null)
                HmTag(label: '${paper.year}', dense: true),
              if (total != null)
                HmTag(label: '${_marks(total)} marks in all', dense: true),
              HmTag(
                label: paper.questions.length == 1
                    ? '1 question'
                    : '${paper.questions.length} questions',
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: HmSpace.md),
          Text(
            'Questions as printed in the official paper. Answers are not shown here.',
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: HmSpace.lg),
          for (final q in paper.questions) ...[
            _QuestionBlock(question: q),
            const SizedBox(height: HmSpace.md),
          ],
          if (paper.pdfUrl != null)
            HmSecondaryButton(
              key: const Key('descriptive-open-pdf'),
              label: 'Open the official PDF',
              icon: Icons.picture_as_pdf_outlined,
              onPressed: () => openPdfReader(
                context,
                ReaderDoc(
                  id: paper.pdfUrl!,
                  title: paper.title,
                  url: paper.pdfUrl!,
                ),
              ),
            ),
          if (paper.sourceUrl.startsWith('http')) ...[
            const SizedBox(height: HmSpace.sm),
            TextButton(
              key: const Key('descriptive-open-source'),
              onPressed: () => _openLink(context, ref, paper.sourceUrl),
              child: const Text('See where this paper came from'),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  const _QuestionBlock({required this.question});

  final DescriptiveQuestion question;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final q = question;
    final total = q.totalMarks;
    return HmCard(
      key: Key('descriptive-q-${q.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: HmSpace.xs,
            runSpacing: HmSpace.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Question ${q.number}',
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (total != null)
                HmTag(label: '${_marks(total)} marks', dense: true),
              if (q.wordLimit != null)
                HmTag(label: '${q.wordLimit} words', dense: true),
            ],
          ),
          const SizedBox(height: HmSpace.sm),
          SelectableText(q.text, style: text.bodyLarge),
          for (final u in q.imageUrls) ...[
            const SizedBox(height: HmSpace.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(HmRadius.sm),
              child: Image.network(
                u,
                semanticLabel: 'Picture printed with question ${q.number}',
                fit: BoxFit.contain,
                loadingBuilder: (c, child, progress) => progress == null
                    ? child
                    : const SizedBox(
                        height: 160,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                errorBuilder: (c, e, s) => Container(
                  padding: const EdgeInsets.all(HmSpace.md),
                  color: p.surface2,
                  child: Text(
                    'The picture for this question did not load. Check your connection, or open the official PDF.',
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ),
              ),
            ),
          ],
          for (final part in q.parts) ...[
            const SizedBox(height: HmSpace.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 44,
                  child: Text(
                    part.label,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: SelectableText(part.text, style: text.bodyMedium),
                ),
                if (part.marks != null) ...[
                  const SizedBox(width: HmSpace.sm),
                  Text(
                    '${_marks(part.marks!)} marks',
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
