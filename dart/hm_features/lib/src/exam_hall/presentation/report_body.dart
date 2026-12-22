import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../../feed/presentation/share_with_mates.dart';
import '../../growth/domain/earned_moment.dart' show EarnedTrigger;
import '../../growth/presentation/pro_inline_row.dart';
import '../domain/exam_hall_models.dart';

/// Mock report (INT-002-S10, release 2.1). Free: the short report (score and counts) and a blurred preview of
/// the Pro analysis with "Not now" and no price line (§13 "Proof before payment"). Pro: section-wise marks,
/// time per question, accuracy across mocks and every mistake explained.
class ReportBody extends StatelessWidget {
  const ReportBody({
    super.key,
    required this.report,
    required this.onDone,
    this.message,
    this.examLabel = '',
    this.nextStep,
  });

  /// What to study next after the mock (release 2.3). Plain, no animation (Exam Hall rule).
  final Widget? nextStep;

  final ReportView report;
  final VoidCallback onDone;
  final String? message;

  /// The exam name, for "Share with mates" (empty when unknown).
  final String examLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        Semantics(
          header: true,
          child: Text('Your report', style: text.headlineSmall),
        ),
        if (message != null) ...[
          const SizedBox(height: 4),
          Text(message!, style: text.bodyMedium),
        ],
        const SizedBox(height: 16),
        HmCard(
          highlighted: true,
          semanticLabel:
              'Score ${report.scoreDisplay} out of ${report.maxScoreDisplay}. '
              'Correct ${report.correct}, wrong ${report.wrong}, not answered ${report.unanswered}.',
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Score', style: text.titleSmall),
                Text(
                  '${report.scoreDisplay} / ${report.maxScoreDisplay}',
                  key: const Key('report-score'),
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Correct ${report.correct} · Wrong ${report.wrong} · Not answered ${report.unanswered}',
                  style: text.bodyMedium,
                ),
                if (!report.ranked)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'This attempt does not count for a rank.',
                      style: text.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ShareWithMatesButton(
          kind: 'mock_score',
          body: examLabel.isEmpty
              ? 'Mock score: ${report.scoreDisplay}/${report.maxScoreDisplay}'
              : 'Mock score: ${report.scoreDisplay}/${report.maxScoreDisplay} '
                    'in $examLabel',
        ),
        if (report.sections.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Sections', style: text.titleMedium),
          const SizedBox(height: 8),
          for (final s in report.sections) ...[
            HmCard(
              semanticLabel:
                  '${s.name}: ${s.score} out of ${s.maxScore}. '
                  'Correct ${s.correct}, wrong ${s.wrong}, not answered ${s.unanswered}.',
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    Expanded(child: Text(s.name, style: text.bodyLarge)),
                    Text('${s.score} / ${s.maxScore}', style: text.titleSmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
        if (report.analysis case final a?) ...[
          const SizedBox(height: 8),
          _AnalysisCard(analysis: a),
        ],
        const SizedBox(height: 8),
        if (report.fullReportLocked)
          _LockedPreview(onNotNow: onDone)
        else ...[
          Text('Mistakes', style: text.titleMedium),
          const SizedBox(height: 8),
          if (report.mistakes.isEmpty)
            Text('No mistakes in this mock.', style: text.bodyLarge),
          for (var i = 0; i < report.mistakes.length; i++) ...[
            HmCard(
              key: Key('mistake-${report.mistakes[i].questionId}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mistake ${i + 1}', style: text.titleSmall),
                  const SizedBox(height: 4),
                  Text(report.mistakes[i].explanation, style: text.bodyMedium),
                  if (report.mistakes[i].whyChosenIsWrong != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Why your answer is wrong: ${report.mistakes[i].whyChosenIsWrong}',
                      style: text.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          HmPrimaryButton(
            key: const Key('report-done'),
            label: 'Back to Exam Hall',
            onPressed: onDone,
          ),
        ],
        if (nextStep != null) ...[
          const SizedBox(height: HmSpace.xl),
          nextStep!,
        ],
      ],
    );
  }
}

/// Blurred preview of the full report. Only "Not now": Pro cannot be bought yet (D-2026-10-22-19).
class _LockedPreview extends StatelessWidget {
  const _LockedPreview({required this.onNotNow});

  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Full report', style: text.titleMedium),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: ClipRect(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: HmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in const [
                      'Marks in each section.',
                      'Time spent on each question.',
                      'Your accuracy across recent mocks.',
                      'Every mistake explained, with the source.',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(line, style: text.bodyMedium),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ExamHallCopy.lockedReport,
          key: const Key('report-locked'),
          style: text.bodyLarge,
        ),
        const ProInlineRow(
          trigger: EarnedTrigger.mockAnalysis,
          label:
              'Pro adds the section-wise report and the time you spent on each question.',
        ),
        const SizedBox(height: 12),
        HmSecondaryButton(
          key: const Key('report-not-now'),
          label: ExamHallCopy.notNow,
          semanticLabel: 'Not now. Back to Exam Hall',
          onPressed: onNotNow,
        ),
      ],
    );
  }
}

/// Pro analysis: average time per answered question, the slowest questions and accuracy across recent mocks.
class _AnalysisCard extends StatelessWidget {
  const _AnalysisCard({required this.analysis});

  final ReportAnalysisView analysis;

  static String _secs(int s) => s < 60 ? '${s}s' : '${s ~/ 60}m ${s % 60}s';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final avg = analysis.averageAnsweredSeconds;
    final slow = analysis.slowest();
    final trend = analysis.accuracyTrend;
    return HmCard(
      key: const Key('report-analysis'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Time and accuracy', style: text.titleMedium),
          const SizedBox(height: 8),
          Text(
            avg == null
                ? 'No answered questions to time.'
                : 'Average time on an answered question: ${_secs(avg)}',
            style: text.bodyLarge,
          ),
          if (slow.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Slowest: ${[for (final t in slow) 'Q${t.number} (${_secs(t.seconds)})'].join(', ')}',
              style: text.bodyMedium,
            ),
          ],
          if (trend.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              trend.length == 1
                  ? 'Accuracy in this mock: ${trend.last.percent}%'
                  : 'Accuracy in your last ${trend.length} mocks, oldest first',
              style: text.titleSmall,
            ),
            const SizedBox(height: 8),
            Semantics(
              label:
                  'Accuracy, oldest first: ${trend.map((p) => '${p.percent} percent').join(', ')}',
              child: ExcludeSemantics(
                child: SizedBox(
                  height: 64,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final p in trend)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: FractionallySizedBox(
                              heightFactor: (p.percent / 100).clamp(0.04, 1),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
