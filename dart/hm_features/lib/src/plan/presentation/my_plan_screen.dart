import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../../study_map/application/study_providers.dart';
import '../../tracks/presentation/choose_exam_prompt.dart';
import '../application/plan_controller.dart';
import '../domain/plan_models.dart';

/// My Plan: the 14-day view with item status and rebalance (INT-002-S12, §19.2 Q18).
class MyPlanScreen extends ConsumerWidget {
  const MyPlanScreen({super.key, this.onSetUpPlan});

  /// Opens plan setup. Shown instead of an error when this user has no plan yet.
  final VoidCallback? onSetUpPlan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(planDaysViewProvider);
    final plan = ref.watch(planControllerProvider);
    final controller = ref.read(planControllerProvider.notifier);
    final exam = ref.watch(mainExamCodeProvider);
    final needsExam = exam.hasValue && exam.value == null;
    ref.listen(planControllerProvider.select((s) => s.message), (_, msg) {
      if (msg == null) return;
      HmToast.of(context).show(msg);
      controller.clearMessage();
    });
    return HmScreen(
      title: 'My Plan',
      body: needsExam
          ? const ChooseExamPrompt(
              message:
                  'Choose your main exam first. Your plan is built around it.',
            )
          : days.when(
              loading: () => const HmSkeletonList(label: 'Loading your plan'),
              error: (e, _) => e is HmApiException && e.code == 'PLAN_NOT_FOUND'
                  ? HmEmptyView(
                      title: 'You have no plan yet',
                      message:
                          'Tell us how much time you have each day and HeyMey '
                          'builds a 14-day plan around your exam date.',
                      actionLabel: 'Set up my plan',
                      onAction: onSetUpPlan,
                    )
                  : HmErrorView(
                      message: messageOf(e),
                      onRetry: () => ref.invalidate(todayProvider),
                    ),
              data: (list) => MyPlanBody(
                days: list,
                rebalancing: plan.rebalancing,
                onMark: (item, status) async {
                  final ok = await controller.mark(item, status);
                  if (ok && context.mounted) {
                    HmToast.of(context).show(PlanCopy.savedOffline);
                  }
                },
                onRebalance: controller.rebalance,
              ),
            ),
    );
  }
}

/// Layout only, for tests and goldens.
class MyPlanBody extends StatelessWidget {
  const MyPlanBody({
    super.key,
    required this.days,
    required this.onMark,
    required this.onRebalance,
    this.rebalancing = false,
  });

  final List<PlanDayView> days;
  final void Function(PlanItemView item, PlanItemStatusView status) onMark;
  final VoidCallback onRebalance;
  final bool rebalancing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final items = [for (final d in days) ...d.items];
    final done = items.where((i) => i.status == PlanItemStatusView.done).length;
    final minutes = days.fold<int>(0, (sum, d) => sum + d.minutes);
    final next = items.where((i) => i.canMark).firstOrNull;
    final nextId = next?.id;
    // Bento hero (BOLT-0110): the plan at a glance, with Rebalance as its one action.
    return HmContentColumn(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          HmSpace.lg,
          HmSpace.lg,
          HmSpace.lg,
          HmSpace.xxl,
        ),
        children: [
          HmBentoHero(
            eyebrow: 'My Plan',
            title: items.isEmpty
                ? 'Your next days'
                : '$done of ${items.length} steps done',
            message: items.isEmpty
                ? null
                : next == null
                ? '$minutes min planned. Every step is marked.'
                : 'Next: ${next.title}, ${next.minutes} min. Do it, then tap Done.',
            art: HmArtName.scenePlanBoard,
          ),
          if (items.isEmpty) ...[
            const SizedBox(height: HmSpace.md),
            Text(
              'Missed a day? Rebalance spreads the work over the next days.',
              style: text.bodyLarge?.copyWith(color: p.textMuted),
            ),
          ],
          const SizedBox(height: HmSpace.lg),
          HmSecondaryButton(
            key: const Key('plan-rebalance'),
            label: rebalancing ? 'Rebalancing…' : 'Rebalance my plan',
            semanticLabel: 'Rebalance my plan. Needs a connection.',
            icon: Icons.sync,
            onPressed: rebalancing ? null : onRebalance,
          ),
          const SizedBox(height: 16),
          if (days.isEmpty)
            const HmEmptyView(
              kind: HmIllustrationKind.soon,
              title: 'Nothing planned yet',
              message: 'No study is planned for these days.',
            ),
          if (days.isNotEmpty) ...[
            // Linear flow: today first, then the next two days, the rest behind See all.
            _DaySection(
              index: 0,
              day: days.first,
              onMark: onMark,
              nextId: nextId,
            ),
            if (days.length > 1) ...[
              const SizedBox(height: HmSpace.lg),
              Semantics(
                header: true,
                child: Text('Coming up', style: text.titleLarge),
              ),
              HmShowMore(
                key: const Key('plan-later-days'),
                visible: 2,
                moreLabel: 'See all ${days.length - 1} days',
                children: [
                  for (final (i, d) in days.indexed.skip(1))
                    _DaySection(
                      index: i,
                      day: d,
                      onMark: onMark,
                      nextId: nextId,
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// One day: a marker and total, then its steps. The first pending step of the plan carries a "Next" label.
class _DaySection extends StatelessWidget {
  const _DaySection({
    required this.index,
    required this.day,
    required this.onMark,
    required this.nextId,
  });

  final int index;
  final PlanDayView day;
  final void Function(PlanItemView item, PlanItemStatusView status) onMark;
  final String? nextId;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final d = day;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsets.only(top: HmSpace.lg, bottom: HmSpace.sm),
            child: Row(
              children: [
                // A Bauhaus day marker: a red square for today, yellow for later days.
                ExcludeSemantics(
                  child: Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.only(right: HmSpace.sm),
                    decoration: BoxDecoration(
                      color: index == 0 ? p.primary : p.gold,
                      border: Border.all(
                        color: p.outline,
                        width: HmBauhaus.strokeSmall,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${index == 0 ? 'Today, ' : ''}${formatDay(d.day)} · ${d.minutes} min',
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (d.items.isEmpty)
          Row(
            children: [
              Icon(
                Icons.self_improvement_rounded,
                size: 20,
                color: context.hm.textMuted,
              ),
              const SizedBox(width: HmSpace.sm),
              Text(
                'Rest day',
                style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
              ),
            ],
          ),
        for (final item in d.items)
          _ItemTile(item: item, onMark: onMark, isNext: item.id == nextId),
      ],
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.onMark,
    this.isNext = false,
  });

  /// The first pending step of the plan. It gets a "Next" label so the order is clear.
  final bool isNext;

  final PlanItemView item;
  final void Function(PlanItemView item, PlanItemStatusView status) onMark;

  /// Status differs by icon shape, not only colour (§10.9).
  IconData get _icon => switch (item.status) {
    PlanItemStatusView.pending => Icons.radio_button_unchecked,
    PlanItemStatusView.done => Icons.check_circle,
    PlanItemStatusView.skipped => Icons.remove_circle_outline,
    PlanItemStatusView.moved => Icons.arrow_circle_right_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final status = PlanCopy.status(item.status);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: HmCard(
        key: Key('plan-item-${item.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MergeSemantics(
              child: Row(
                children: [
                  Icon(
                    _icon,
                    semanticLabel: status,
                    color: item.status == PlanItemStatusView.done
                        ? context.hm.success
                        : context.hm.primaryText,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isNext)
                          Text(
                            'Next',
                            key: const Key('plan-next-label'),
                            style: text.labelLarge?.copyWith(
                              color: context.hm.primaryText,
                            ),
                          ),
                        Text(item.title, style: text.titleSmall),
                        Text(
                          '${PlanCopy.kind(item.kind)} · ${item.minutes} min · $status',
                          style: text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (item.canMark) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  HmSecondaryButton(
                    key: Key('plan-done-${item.id}'),
                    label: 'Done',
                    semanticLabel: 'Mark ${item.title} as done',
                    expand: false,
                    onPressed: () => onMark(item, PlanItemStatusView.done),
                  ),
                  HmSecondaryButton(
                    key: Key('plan-skip-${item.id}'),
                    label: 'Skip',
                    semanticLabel: 'Skip ${item.title}',
                    expand: false,
                    onPressed: () => onMark(item, PlanItemStatusView.skipped),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
