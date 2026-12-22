import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/store_controller.dart';
import '../domain/store_models.dart';
import 'pricing/pro_plan_carousel.dart';
import 'pricing/promo_price.dart';

/// The learner's current pick: which plan, and whether it renews by UPI Autopay.
class ProSelection {
  const ProSelection({
    required this.plans,
    required this.plan,
    required this.autoRenew,
  });

  final List<ProPlan> plans;
  final ProPlan plan;

  /// Already reconciled with what the plan offers: false when it cannot renew, true when it can only renew.
  final bool autoRenew;

  ProductView get product => plan.productFor(autoRenew: autoRenew);
}

/// The plan the screen starts on: the shortest length (1 month), so a first-time learner never starts on the
/// biggest payment. The server's badge stays a quiet label only. Exam Pass is never the default.
ProSelection? resolveSelection(List<ProPlan> plans, PlanChoice choice) {
  if (plans.isEmpty) return null;
  final lengths = plans.where((p) => p.any.kind != 'exam_pass').toList();
  final fallback = lengths.isEmpty
      ? plans.first
      : lengths.reduce(
          (a, b) => (b.days ?? 1 << 30) < (a.days ?? 1 << 30) ? b : a,
        );
  final plan = plans.firstWhere(
    (p) => p.key == choice.planKey,
    orElse: () => fallback,
  );
  final auto = plan.canRenew && (choice.autoRenew || !plan.canPrepay);
  return ProSelection(plans: plans, plan: plan, autoRenew: auto);
}

String formatDate(DateTime d) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = d.toLocal();
  return '${l.day} ${m[l.month - 1]} ${l.year}';
}

/// When the paid time ends (or the first renewal falls): from today, or from the end of Pro the learner already has.
DateTime planEnd(DateTime now, DateTime? proUntil, int days) {
  final from = proUntil != null && proUntil.isAfter(now) ? proUntil : now;
  return from.add(Duration(days: days));
}

/// Three plan cards, then the auto-renew switch. One screen, one flow: the switch decides prepaid or UPI Autopay.
class ProPlansSection extends ConsumerWidget {
  const ProPlansSection({
    super.key,
    required this.catalogue,
    required this.subscription,
  });

  final StoreCatalogue catalogue;
  final SubscriptionView? subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = proPlans(catalogue.products);
    final sel = resolveSelection(plans, ref.watch(planChoiceProvider));
    if (sel == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final controller = ref.read(planChoiceProvider.notifier);
    final monthly = plans
        .where((x) => x.days != null && monthsIn(x.days!) == 1)
        .firstOrNull;
    final length = plans.where((x) => x.any.kind != 'exam_pass').toList();
    final exam = plans.where((x) => x.any.kind == 'exam_pass').toList();
    Widget card(ProPlan plan) => ProPlanCard(
      key: Key('plan-${plan.key}'),
      plan: plan,
      selected: plan.key == sel.plan.key,
      recommended:
          plan.key == length.where((x) => x.badge != null).firstOrNull?.key,
      vertical: false,
      autoRenew: sel.autoRenew && plan.canRenew,
      savingPaise: savingsPaise(plan, monthly),
      onTap: () => controller.pick(plan.key),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Choose your plan',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          'The price you see is what you pay. Swipe to compare lengths, then '
          'decide below whether it renews.',
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.md),
        ProPlanCarousel(
          plans: length,
          selectedKey: sel.plan.key,
          autoRenew: sel.autoRenew,
          features: catalogue.proFeatures,
          isPro: subscription?.isPro == true,
          onPick: controller.pick,
          onPromoEnded: () => ref.invalidate(catalogueProvider),
        ),
        const SizedBox(height: HmSpace.md),
        for (final plan in exam) ...[
          card(plan),
          const SizedBox(height: HmSpace.md),
        ],
        _AutoRenewCard(
          selection: sel,
          proUntil: subscription?.proUntil,
          onChanged: controller.setAutoRenew,
        ),
      ],
    );
  }
}

/// One plan. Selected cards get an amber edge; the server's recommended plan carries a tint and its badge.
class ProPlanCard extends StatelessWidget {
  const ProPlanCard({
    super.key,
    required this.plan,
    required this.selected,
    required this.recommended,
    required this.vertical,
    required this.autoRenew,
    required this.onTap,
    this.savingPaise,
  });

  final ProPlan plan;
  final bool selected;
  final bool recommended;
  final bool vertical;
  final bool autoRenew;
  final int? savingPaise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final product = plan.productFor(autoRenew: autoRenew);
    final cadence = product.kind == 'exam_pass'
        ? 'pay once'
        : product.recurring
        ? 'renews every ${plan.every}'
        : 'one time';
    final badge = plan.badge;
    final hint = plan.perMonth;
    final tint = recommended && !selected
        ? Color.alphaBlend(p.primary.withValues(alpha: 0.10), p.surface)
        : null;
    // Large text or a narrow card: price goes under the title instead of beside it.
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) > 1.3 ||
        MediaQuery.sizeOf(context).width < 340;
    final align = vertical
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;

    final title = Text(
      plan.title,
      textAlign: vertical ? TextAlign.center : TextAlign.start,
      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
    );
    final price = PromoPrice(
      product: product,
      price: Text(
        product.price,
        key: Key('price-${plan.key}'),
        style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
      ),
    );
    final details = <Widget>[
      if (hint != null)
        Text(
          hint,
          textAlign: vertical ? TextAlign.center : TextAlign.start,
          style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      if (savingPaise != null)
        Text(
          'Saves ${rupees(savingPaise!)} against paying monthly',
          key: Key('saving-${plan.key}'),
          textAlign: vertical ? TextAlign.center : TextAlign.start,
          style: text.bodySmall?.copyWith(color: p.textMuted),
        ),
    ];

    final Widget content = vertical
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (badge != null)
                HmTag(label: badge, dense: true)
              else
                const SizedBox(height: HmSpace.xs),
              const SizedBox(height: HmSpace.sm),
              title,
              const SizedBox(height: HmSpace.xs),
              price,
              Text(
                cadence,
                style: text.bodySmall?.copyWith(color: p.textMuted),
              ),
              const SizedBox(height: HmSpace.sm),
              ...details,
              const SizedBox(height: HmSpace.sm),
              _Dot(selected: selected),
            ],
          )
        : stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Dot(selected: selected),
                  const SizedBox(width: HmSpace.md),
                  Expanded(
                    child: Wrap(
                      spacing: HmSpace.sm,
                      runSpacing: HmSpace.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        title,
                        if (badge != null) HmTag(label: badge, dense: true),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HmSpace.sm),
              price,
              Text(
                cadence,
                style: text.bodySmall?.copyWith(color: p.textMuted),
              ),
              ...details,
            ],
          )
        : Row(
            children: [
              _Dot(selected: selected),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: align,
                  children: [
                    Wrap(
                      spacing: HmSpace.sm,
                      runSpacing: HmSpace.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        title,
                        if (badge != null) HmTag(label: badge, dense: true),
                      ],
                    ),
                    ...details,
                  ],
                ),
              ),
              const SizedBox(width: HmSpace.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  price,
                  Text(
                    cadence,
                    textAlign: TextAlign.end,
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ],
          );

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: HmCard(
        highlighted: selected,
        color: tint,
        padding: const EdgeInsets.all(HmSpace.lg),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return ExcludeSemantics(
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? p.primary : Colors.transparent,
          border: Border.all(color: selected ? p.primary : p.outline, width: 2),
        ),
        child: selected
            ? Icon(Icons.check_rounded, size: 16, color: p.onPrimary)
            : null,
      ),
    );
  }
}

/// The one switch that replaces the old pay-once and auto-pay flows.
class _AutoRenewCard extends StatelessWidget {
  const _AutoRenewCard({
    required this.selection,
    required this.proUntil,
    required this.onChanged,
  });

  final ProSelection selection;
  final DateTime? proUntil;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final text = Theme.of(context).textTheme;
        final p = context.hm;
        final now = ref.watch(clockProvider)();
        final plan = selection.plan;
        final product = selection.product;
        final days = product.days ?? 0;
        final end = formatDate(planEnd(now, proUntil, days));
        final String subtitle;
        final String explain;
        if (!plan.canRenew) {
          subtitle = 'Not offered for this plan';
          explain =
              'You pay ${product.price} once. The time you paid for ends on '
              '$end. Nothing renews, so there is nothing to cancel.';
        } else if (!plan.canPrepay) {
          subtitle = 'This plan always renews';
          explain =
              'You pay ${product.price} today. It renews on $end until you '
              'stop it, always at ${product.price}, the price you subscribe at. Stop in one tap under Plan and receipts; the time you '
              'paid for stays.';
        } else if (selection.autoRenew) {
          subtitle = 'On, renews until you stop it';
          explain =
              'You pay ${product.price} today. It renews on $end for '
              '${product.price}, then every ${plan.every}, '
              'through UPI Autopay or your card. That price stays the same '
              'for as long as you keep it on, even if our prices change. '
              'Your bank sends a notice before each charge. Stop in one tap under Plan and receipts, '
              'and the time you paid for stays.';
        } else {
          subtitle = 'Off, you pay once';
          explain =
              'You pay ${product.price} once for $days days. Pro ends on '
              '$end and nothing renews, so there is nothing to cancel.';
        }
        final adjustable = plan.canRenew && plan.canPrepay;
        return Padding(
          padding: const EdgeInsets.only(top: HmSpace.xs),
          child: HmCard(
            key: const Key('autorenew-card'),
            padding: const EdgeInsets.fromLTRB(
              HmSpace.lg,
              HmSpace.sm,
              HmSpace.lg,
              HmSpace.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  key: const Key('autorenew-switch'),
                  contentPadding: EdgeInsets.zero,
                  value: selection.autoRenew,
                  onChanged: adjustable
                      ? (v) {
                          HapticFeedback.selectionClick();
                          onChanged(v);
                        }
                      : null,
                  title: Text(
                    'Auto-renew with UPI Autopay',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  subtitle: Text(subtitle),
                ),
                Text(
                  explain,
                  key: const Key('autorenew-explain'),
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A pill button pinned under the plans, with "Not now" beneath it. Closing the screen costs nothing.
class ProPayBar extends ConsumerWidget {
  const ProPayBar({
    super.key,
    required this.catalogue,
    required this.subscription,
    required this.onBuy,
  });

  final StoreCatalogue catalogue;
  final SubscriptionView? subscription;
  final void Function(ProductView product) onBuy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sel = resolveSelection(
      proPlans(catalogue.products),
      ref.watch(planChoiceProvider),
    );
    if (sel == null) return const SizedBox.shrink();
    final busy = ref.watch(buyControllerProvider) != null;
    final product = sel.product;
    final label = 'Get Pro · ${product.price}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HmChunkyButton(
          key: const Key('pro-continue'),
          label: label,
          semanticLabel: '$label for ${sel.plan.title}',
          busy: busy,
          onPressed: busy ? null : () => onBuy(product),
        ),
        TextButton(
          key: const Key('pro-not-now'),
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Not now'),
        ),
      ],
    );
  }
}
