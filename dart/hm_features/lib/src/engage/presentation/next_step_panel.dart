import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/analytics.dart';
import '../application/engage_providers.dart';
import '../domain/engage_rules.dart';
import '../domain/next_action.dart';

/// The end of every activity (engagement step 2, "paved path"): what you just did in real numbers, the
/// recommended next step with its reason, one or two other options and a clear way to stop for the day.
///
/// One layout everywhere: inline at the bottom of a result screen, or inside [CompletionSheet] when the
/// activity has no result screen of its own.
class NextStepPanel extends ConsumerWidget {
  const NextStepPanel({
    super.key,
    required this.done,
    this.onDoneForToday,
    this.onOpen,
  });

  final ActivityDone done;

  /// Overrides the "Done for today" action (tests, sheets that pop first).
  final VoidCallback? onDoneForToday;

  /// Overrides opening a suggestion (a sheet returns it to its caller instead).
  final ValueChanged<NextAction>? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(nextActionsProvider);
    void open(NextAction a) {
      unawaited(HapticFeedback.selectionClick());
      track(ref, Ev.nextChosen, {
        'kind': a.kind.name,
        'source': done.kind.name,
      });
      if (onOpen != null) {
        onOpen!(a);
      } else {
        ref.read(routeOpenerProvider)(context, a.route);
      }
    }

    void stop() {
      track(ref, Ev.doneForToday, {'source': done.kind.name});
      (onDoneForToday ?? () => ref.read(goTodayProvider)(context))();
    }

    return NextStepView(
      done: done,
      next: switch (next) {
        AsyncData(:final value) => afterActivity(value, done),
        _ => null,
      },
      loading: next.isLoading && !next.hasValue,
      onOpen: open,
      onDoneForToday: stop,
    );
  }
}

/// Layout only, for tests and goldens.
class NextStepView extends StatelessWidget {
  const NextStepView({
    super.key,
    required this.done,
    required this.next,
    required this.onOpen,
    required this.onDoneForToday,
    this.loading = false,
  });

  final ActivityDone done;
  final NextActions? next;
  final bool loading;
  final ValueChanged<NextAction> onOpen;
  final VoidCallback onDoneForToday;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final n = next;
    return Column(
      key: const Key('next-step-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (done.facts.isNotEmpty) ...[
          Semantics(
            header: true,
            child: Text('What you did', style: text.titleMedium),
          ),
          const SizedBox(height: HmSpace.sm),
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.sm,
            children: [for (final f in done.facts) _Fact(fact: f)],
          ),
          const SizedBox(height: HmSpace.xl),
        ],
        if (loading)
          Semantics(
            label: 'Finding your next step',
            liveRegion: true,
            child: ExcludeSemantics(child: HmSkeleton.card()),
          )
        else if (n != null) ...[
          HmCard(
            key: const Key('next-step-primary'),
            color: p.brightness == Brightness.light
                ? context.tint(HmTint.amber)
                : p.surface2,
            padding: const EdgeInsets.all(HmSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NEXT STEP',
                  style: text.labelLarge?.copyWith(
                    color: p.brightness == Brightness.light
                        ? p.goldText
                        : p.textMuted,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  n.primary.title,
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(n.primary.reason, style: text.bodyMedium),
                const SizedBox(height: HmSpace.md),
                HmPrimaryButton(
                  key: const Key('next-step-start'),
                  label: _buttonLabel(n.primary),
                  semanticLabel:
                      '${n.primary.verb} ${n.primary.title}${n.primary.minutesLabel == null ? '' : ', ${n.primary.minutesLabel}'}',
                  onPressed: () => onOpen(n.primary),
                ),
              ],
            ),
          ),
          if (n.alternatives.isNotEmpty || n.quick != null) ...[
            const SizedBox(height: HmSpace.lg),
            Text('Or', style: text.labelLarge?.copyWith(color: p.textMuted)),
            const SizedBox(height: HmSpace.xs),
            for (final a in [...n.alternatives, ?n.quick].take(2))
              _AltRow(action: a, onOpen: () => onOpen(a)),
          ],
        ],
        const SizedBox(height: HmSpace.md),
        Center(
          child: TextButton(
            key: const Key('next-step-stop'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: onDoneForToday,
            child: const Text('Done for today'),
          ),
        ),
      ],
    );
  }
}

String _buttonLabel(NextAction a) {
  final m = a.minutesLabel;
  return m == null ? a.verb : '${a.verb} · $m';
}

class _Fact extends StatelessWidget {
  const _Fact({required this.fact});

  final ActivityFact fact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Semantics(
      label: '${fact.value} ${fact.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: HmSpace.md,
          vertical: HmSpace.sm,
        ),
        decoration: BoxDecoration(
          color: p.surface2,
          borderRadius: BorderRadius.circular(HmRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              fact.value,
              style: text.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              fact.label,
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _AltRow extends StatelessWidget {
  const _AltRow({required this.action, required this.onOpen});

  final NextAction action;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final m = action.minutesLabel;
    return Semantics(
      button: true,
      label:
          '${action.verb} ${action.title}${m == null ? '' : ', $m'}. ${action.reason}',
      excludeSemantics: true,
      child: InkWell(
        key: Key('next-step-alt-${action.kind.name}'),
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
            child: Row(
              children: [
                Icon(_iconOf(action.kind), color: p.primary),
                const SizedBox(width: HmSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m == null ? action.title : '${action.title} · $m',
                        style: text.titleSmall,
                      ),
                      Text(
                        action.reason,
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: p.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _iconOf(NextActionKind k) => switch (k) {
  NextActionKind.relight => Icons.wb_incandescent_outlined,
  NextActionKind.quickRecall => Icons.bolt_rounded,
  NextActionKind.practice || NextActionKind.pyq => Icons.quiz_outlined,
  NextActionKind.mock => Icons.timer_outlined,
  NextActionKind.mistakes => Icons.refresh_rounded,
  NextActionKind.setUpPlan => Icons.event_note_outlined,
  NextActionKind.map => Icons.map_outlined,
  _ => Icons.menu_book_outlined,
};

/// The panel in a bottom sheet, for activities with no result screen (focus session, mock submit, daily goal).
/// Returns the suggestion the learner picked, or null for "Done for today" or a dismiss, so the caller can
/// close its own screen first and then open it.
abstract final class CompletionSheet {
  static Future<NextAction?> show(
    BuildContext context, {
    required ActivityDone done,
    Widget? extra,
  }) => showHmSheet<NextAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheet) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          HmSpace.xl,
          0,
          HmSpace.xl,
          HmSpace.xl,
        ),
        child: Column(
          key: const Key('completion-sheet'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                done.headline,
                style: Theme.of(sheet).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: HmSpace.lg),
            NextStepPanel(
              done: done,
              onDoneForToday: () => Navigator.of(sheet).pop(),
              onOpen: (a) => Navigator.of(sheet).pop(a),
            ),
            if (extra != null) ...[
              const SizedBox(height: HmSpace.sm),
              Center(child: extra),
            ],
          ],
        ),
      ),
    ),
  );
}

// --------------------------------------------------------------------------- milestones

/// The words for each milestone. Plain, true and short; no streak language.
({String title, String subtitle, HmCelebrationKind kind}) milestoneCopy(
  Milestone m,
) => switch (m) {
  Milestone.firstLamp => (
    title: 'Your first lamp is lit',
    subtitle: 'One topic learned and checked. The map grows from here.',
    kind: HmCelebrationKind.firstLesson,
  ),
  Milestone.activeDays3 => (
    title: '3 days of study',
    subtitle:
        'You have studied on 3 different days. Missed days never reset this.',
    kind: HmCelebrationKind.activeDays,
  ),
  Milestone.activeDays7 => (
    title: '7 days of study',
    subtitle:
        'Seven different days of real practice. That is how lamps stay bright.',
    kind: HmCelebrationKind.activeDays,
  ),
  Milestone.personalBest => (
    title: 'New personal best',
    subtitle: 'Your highest score on a practice set so far.',
    kind: HmCelebrationKind.personalBest,
  ),
  Milestone.hardQuestion => (
    title: 'You cracked a hard one',
    subtitle: 'A level 4 or 5 question, answered right.',
    kind: HmCelebrationKind.hardQuestion,
  ),
};

/// Shows each reached milestone, one after another. Silent in Calm Mode, Lite Mode, with reduce motion and in
/// the Exam Hall (HmCelebration decides); the result text on screen still says what happened.
Future<void> celebrateMilestones(
  BuildContext context,
  List<Milestone> reached,
) async {
  for (final m in reached) {
    if (!context.mounted) return;
    final c = milestoneCopy(m);
    await HmCelebration.show(
      context,
      kind: c.kind,
      title: c.title,
      subtitle: c.subtitle,
    );
  }
}

/// The end of a list is a doorway, not a wall (release 2.3, "bottomless pit"): a short line, then the learner's
/// real next study step. Shows only the line while the step loads or when it cannot be worked out.
class EndOfListNext extends ConsumerWidget {
  const EndOfListNext({super.key, required this.line});

  final String line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(nextActionsProvider).value?.primary;
    final text = Theme.of(context).textTheme;
    return Padding(
      key: const Key('end-of-list'),
      padding: const EdgeInsets.all(HmSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            line,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
          ),
          if (next != null) ...[
            const SizedBox(height: HmSpace.md),
            HmCard(
              padding: const EdgeInsets.symmetric(horizontal: HmSpace.md),
              child: _AltRow(
                action: next,
                onOpen: () {
                  track(ref, Ev.nextChosen, {
                    'kind': next.kind.name,
                    'source': 'end_of_list',
                  });
                  ref.read(routeOpenerProvider)(context, next.route);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
