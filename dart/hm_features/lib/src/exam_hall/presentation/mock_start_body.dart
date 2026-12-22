import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../domain/exam_hall_models.dart';

/// Before a mock: what it is, the rules, and one action, "Start mock" (§10.1, §10.6 Exam Hall).
/// Starting needs a connection (D-2026-10-22-24).
class MockStartBody extends StatelessWidget {
  const MockStartBody({
    super.key,
    required this.mock,
    required this.onStart,
    required this.onNotNow,
    this.busy = false,
    this.message,
    this.messageIsLimit = false,
    this.brief,
  });

  final MockItem mock;

  /// Sections and their time limits. Null while loading or when the brief could not be read.
  final MockBriefView? brief;
  final VoidCallback onStart;
  final VoidCallback onNotNow;
  final bool busy;
  final String? message;

  /// The message is a limit: the only actions are "Not now" (D-2026-10-22-19, no price line).
  final bool messageIsLimit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final blocked = mock.locked || messageIsLimit;
    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        Semantics(
          header: true,
          child: Text(mock.title, style: text.headlineMedium),
        ),
        const SizedBox(height: 4),
        Text(
          '${mock.kindLabel} · ${mock.accessLabel}',
          key: const Key('mock-kind'),
          style: text.titleSmall,
        ),
        Text(mock.facts, key: const Key('mock-facts'), style: text.bodyMedium),
        const SizedBox(height: 16),
        _Pattern(mock: mock, brief: brief),
        HmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Before you start', style: text.titleMedium),
              const SizedBox(height: 8),
              for (final (i, line) in [
                'The clock is set by the server and keeps running if you leave the app.',
                ExamHallCopy.noPause,
                'Your answers are saved on this phone and sent as you go.',
                'You need an internet connection to start.',
                if (mock.negativeMarking)
                  'Wrong answers lose marks. Leave a question blank if you are not sure.'
                else
                  'There is no negative marking. A wrong answer loses nothing.',
                if (brief?.hasSectionTimes ?? false)
                  ExamHallCopy.sectionTimesNote,
                if (mock.kind == MockKindView.stateMockSunday)
                  'Only attempts started on time and sent before the end time count for the rank.',
              ].indexed)
                // Exam Hall stays plain (§9.10): numbered rules in ink squares, no colour, no motion.
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          margin: const EdgeInsets.only(right: HmSpace.md),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: context.hm.outline,
                              width: HmBauhaus.strokeSmall,
                            ),
                          ),
                          child: Text('${i + 1}', style: text.labelMedium),
                        ),
                      ),
                      Expanded(child: Text(line, style: text.bodyMedium)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              message!,
              key: const Key('mock-start-message'),
              style: text.bodyLarge?.copyWith(
                color: messageIsLimit ? scheme.onSurface : scheme.error,
              ),
            ),
          ),
        ],
        if (mock.locked && message == null) ...[
          const SizedBox(height: 16),
          Text(
            // Locked = this month's free full mocks are used (release 2.1).
            ExamHallCopy.freeLimit,
            key: const Key('mock-locked-note'),
            style: text.bodyLarge,
          ),
        ],
        const SizedBox(height: 24),
        if (!blocked)
          HmPrimaryButton(
            key: const Key('mock-start'),
            label: 'Start mock',
            semanticLabel: 'Start mock. Needs an internet connection',
            busy: busy,
            onPressed: onStart,
          ),
        const SizedBox(height: 8),
        HmSecondaryButton(
          key: const Key('mock-not-now'),
          label: ExamHallCopy.notNow,
          onPressed: onNotNow,
        ),
      ],
    );
  }
}

/// The test's shape before it starts: how many questions, how long, and each section with its own numbers.
class _Pattern extends StatelessWidget {
  const _Pattern({required this.mock, required this.brief});

  final MockItem mock;
  final MockBriefView? brief;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sections = brief?.sections ?? const <BriefSection>[];
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.lg),
      child: HmCard(
        key: const Key('mock-pattern'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What is in this test', style: text.titleMedium),
            const SizedBox(height: 8),
            _Row('Questions', '${mock.questionCount}'),
            _Row('Time', '${mock.durationMinutes} minutes, one clock'),
            _Row('Negative marking', mock.negativeMarking ? 'Yes' : 'No'),
            if (sections.length > 1 ||
                (sections.isNotEmpty &&
                    mock.kind != MockKindView.sectional)) ...[
              const SizedBox(height: 8),
              Text('Sections', style: text.titleSmall),
              for (final s in sections)
                _Row(
                  s.name,
                  [
                    '${s.questionCount} questions',
                    if (s.minutes != null) '${s.minutes} minutes',
                    if (s.attemptLimit != null) 'attempt ${s.attemptLimit}',
                  ].join(' · '),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        label: '$label: $value',
        excludeSemantics: true,
        child: Wrap(
          spacing: 8,
          children: [
            Text(label, style: text.bodyMedium),
            Text(
              value,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
