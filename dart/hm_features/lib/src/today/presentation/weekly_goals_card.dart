import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../plan/application/plan_controller.dart';
import '../../plan/domain/weekly_goals.dart';

/// Today: this week's three goals, sized from the user's own plan (plan v2 section 5). Progress is
/// only what was marked done; nothing is estimated. Hidden when nothing is planned this week.
/// When the last goal is met, Mey cheers once (skipped in Calm Mode, Lite Mode and reduce motion).
class WeeklyGoalsCard extends ConsumerWidget {
  const WeeklyGoalsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(weekPlanProvider, (prev, next) {
      final before = prev?.value;
      final after = next.value;
      if (before == null || after == null) return;
      bool allMet(List<WeeklyGoal> g) => g.isNotEmpty && g.every((x) => x.met);
      if (!allMet(weeklyGoals(before)) && allMet(weeklyGoals(after))) {
        HmCelebration.show(
          context,
          kind: HmCelebrationKind.weeklyGoal,
          title: 'Week done!',
          subtitle: 'You met all three goals this week.',
        );
      }
    });
    final week = ref.watch(weekPlanProvider).value;
    if (week == null) return const SizedBox.shrink();
    return WeeklyGoalsView(goals: weeklyGoals(week));
  }
}

/// Layout only, for tests and goldens.
class WeeklyGoalsView extends StatelessWidget {
  const WeeklyGoalsView({super.key, required this.goals});

  final List<WeeklyGoal> goals;

  @override
  Widget build(BuildContext context) {
    if (goals.isEmpty) return const SizedBox.shrink();
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final metCount = goals.where((g) => g.met).length;
    final allMet = metCount == goals.length;
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.lg),
      child: HmCard(
        key: const Key('today-weekly-goals'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'This week',
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        allMet
                            ? 'All three goals met. Well done.'
                            : '$metCount of ${goals.length} goals met',
                        style: text.bodyMedium?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                HmMey(allMet ? HmPic.meyCheer : HmPic.meyCalendar, size: 56),
              ],
            ),
            for (final g in goals) ...[
              const SizedBox(height: HmSpace.md),
              Row(
                children: [
                  Icon(
                    g.met
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: g.met ? p.success : p.textMuted,
                  ),
                  const SizedBox(width: HmSpace.sm),
                  Expanded(
                    child: Text(
                      g.label,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${g.done} / ${g.target} ${g.unit}',
                    key: Key('weekly-goal-${g.id}'),
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: HmSpace.xs),
              HmProgressBar(
                value: g.fraction,
                height: 8,
                color: g.met ? p.success : null,
                semanticLabel: '${g.label}: ${g.done} of ${g.target} ${g.unit}',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
