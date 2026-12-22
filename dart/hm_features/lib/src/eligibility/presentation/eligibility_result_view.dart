import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../domain/eligibility_view.dart';

/// The eligibility result for the learner's own exams (§17.1 step 3, §10.6): one card per picked exam that
/// says plainly whether these answers fit its official rules, why not, or that its official rules are not in
/// HeyMey yet. Every card links the official notification, and the line "Always confirm with the official
/// notification." is shown once. Continue is always there: the result informs, it never blocks studying.
class EligibilityResultView extends StatelessWidget {
  const EligibilityResultView({
    super.key,
    required this.result,
    required this.onOpenLink,
    this.onShare,
    this.onContinue,
    this.onChangeAnswers,
  });

  final EligibilityView result;
  final ValueChanged<ExamFit> onOpenLink;
  final VoidCallback? onShare;
  final VoidCallback? onContinue;
  final VoidCallback? onChangeAnswers;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final anyEligible = result.eligible.isNotEmpty;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        HmSpace.xl,
        HmSpace.sm,
        HmSpace.xl,
        HmSpace.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: anyEligible
                ? const HmIllustration(
                    kind: HmIllustrationKind.trophy,
                    size: 104,
                  )
                : const HmMey(HmPic.meyThink, size: 104),
          ),
          const SizedBox(height: HmSpace.lg),
          Semantics(
            header: true,
            child: Text(
              result.headline,
              key: const Key('eligibility-headline'),
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 8),
          // "Always confirm with the official notification." appears exactly once: the server's
          // disclaimer already carries it; otherwise the line is shown above the disclaimer.
          if (result.disclaimer.contains(officialConfirmLine))
            Text(
              result.disclaimer,
              key: const Key('eligibility-confirm-line'),
              style: text.bodyMedium?.copyWith(color: scheme.secondary),
            )
          else ...[
            Text(
              officialConfirmLine,
              key: const Key('eligibility-confirm-line'),
              style: text.bodyMedium?.copyWith(color: scheme.secondary),
            ),
            if (result.disclaimer.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(result.disclaimer, style: text.bodySmall),
            ],
          ],
          const SizedBox(height: HmSpace.lg),
          if (result.total == 0)
            Text(
              'We could not check your exams right now. You can still go on and study. '
              'If an answer is wrong, tap Change answers.',
              key: const Key('eligibility-empty'),
              style: text.bodyLarge,
            ),
          for (final exam in result.top) ...[
            _ExamCard(exam: exam, onOpenLink: onOpenLink),
            const SizedBox(height: HmSpace.sm),
          ],
          if (result.more.isNotEmpty) ...[
            const SizedBox(height: HmSpace.sm),
            Text('More exams you can write', style: text.titleMedium),
            const SizedBox(height: HmSpace.sm),
            for (final exam in result.more) ...[
              _ExamCard(exam: exam, onOpenLink: onOpenLink),
              const SizedBox(height: HmSpace.sm),
            ],
          ],
          for (final exam in result.notEligible) ...[
            _ExamCard(exam: exam, onOpenLink: onOpenLink),
            const SizedBox(height: HmSpace.sm),
          ],
          for (final exam in result.unchecked) ...[
            _UncheckedCard(exam: exam, onOpenLink: onOpenLink),
            const SizedBox(height: HmSpace.sm),
          ],
          if (result.notEligible.isNotEmpty) ...[
            const SizedBox(height: HmSpace.xs),
            Text(
              'You can still study for it. Age limits and rules can change with each new notification.',
              key: const Key('eligibility-still-study'),
              style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
            ),
          ],
          const SizedBox(height: HmSpace.lg),
          if (onContinue != null)
            HmPrimaryButton(
              key: const Key('eligibility-continue'),
              label: 'Continue',
              onPressed: onContinue,
            ),
          if (onShare != null && anyEligible) ...[
            const SizedBox(height: 8),
            HmSecondaryButton(
              label: 'Share',
              icon: Icons.share_outlined,
              semanticLabel: 'Share my result',
              onPressed: onShare,
            ),
          ],
          if (onChangeAnswers != null) ...[
            const SizedBox(height: 8),
            HmSecondaryButton(
              key: const Key('eligibility-change'),
              label: 'Change answers',
              onPressed: onChangeAnswers,
            ),
          ],
        ],
      ),
    );
  }
}

/// The tag, the exam, and a link to its notification.
class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.linkKey,
    required this.name,
    required this.body,
    required this.tag,
    required this.tagColor,
    required this.tagIcon,
    required this.lines,
    required this.linkLabel,
    required this.onLink,
    this.highlighted = false,
  });

  final Key linkKey;
  final String name;
  final String body;
  final String tag;
  final Color tagColor;
  final IconData tagIcon;
  final List<String> lines;
  final String linkLabel;
  final VoidCallback onLink;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return HmCard(
      highlighted: highlighted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The tints are light in both themes, so the tag keeps dark ink for contrast in dark mode too.
          HmTag(
            label: tag,
            icon: tagIcon,
            color: tagColor,
            textColor: HmPalette.light.text,
            dense: true,
          ),
          const SizedBox(height: HmSpace.sm),
          Text(
            name,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (body.isNotEmpty)
            Text(body, style: text.bodySmall?.copyWith(color: p.textMuted)),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(line, style: text.bodyMedium),
            ),
          const SizedBox(height: 4),
          Semantics(
            link: true,
            label: '$linkLabel for $name',
            excludeSemantics: true,
            onTap: onLink,
            child: TextButton.icon(
              key: linkKey,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 48),
              ),
              onPressed: onLink,
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(linkLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam, required this.onOpenLink});

  final ExamFit exam;
  final ValueChanged<ExamFit> onOpenLink;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: Key('exam-${exam.code}'),
    child: _ResultCard(
      linkKey: Key('official-${exam.code}'),
      name: exam.name,
      body: exam.conductingBody,
      tag: exam.eligible ? 'You can write it' : 'Not on these answers',
      tagColor: exam.eligible
          ? context.tint(HmTint.mint)
          : context.tint(HmTint.coral),
      tagIcon: exam.eligible
          ? Icons.check_circle_rounded
          : Icons.info_outline_rounded,
      lines: exam.reasons.take(2).toList(),
      linkLabel: 'Official notification',
      highlighted: exam.eligible,
      onLink: () => onOpenLink(exam),
    ),
  );
}

class _UncheckedCard extends StatelessWidget {
  const _UncheckedCard({required this.exam, required this.onOpenLink});

  final UncheckedExam exam;
  final ValueChanged<ExamFit> onOpenLink;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: Key('unchecked-${exam.code}'),
    child: _ResultCard(
      linkKey: Key('official-${exam.code}'),
      name: exam.name,
      body: exam.conductingBody,
      tag: 'Rules not added yet',
      tagColor: context.tint(HmTint.sky),
      tagIcon: Icons.hourglass_empty_rounded,
      lines: const [
        'We have not added the official age and qualification rules for this exam yet. '
            'Check them in the official notification before you apply.',
      ],
      linkLabel: 'Official website',
      onLink: () => onOpenLink(
        ExamFit(
          code: exam.code,
          name: exam.name,
          conductingBody: exam.conductingBody,
          fitRank: 0,
          officialUrl: exam.officialUrl,
          eligible: false,
        ),
      ),
    ),
  );
}
