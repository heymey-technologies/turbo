import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/store_models.dart';
import 'promo_price.dart';

/// What the Pro screen lists when the catalogue sends no `proFeatures` line. Desk edits the real list; this only keeps
/// the screen useful on a fresh database. Plain words, no numbers we cannot back up.
const defaultProFeatures = [
  'Unlimited daily practice',
  'Every full mock with a section report and percentile',
  'All previous-year papers with explanations',
  'Readiness trend and weak topics',
  'Up to 3 exam tracks',
  'Listen audio lessons',
  'A bigger AI doubt allowance',
  'Full study statistics',
  'Avatar backgrounds, premium frames and skins',
];

/// The plan that costs least per month, worked out from the stored prices, or null when no longer plan is cheaper than
/// paying month by month. This is the only place a "best value" mark can come from: it is computed, never claimed.
ProPlan? bestValuePlan(List<ProPlan> plans) {
  final length = [
    for (final p in plans)
      if (p.any.kind != 'exam_pass' && p.days != null) p,
  ];
  if (length.length < 2) return null;
  final monthly = length.where((p) => monthsIn(p.days!) == 1).firstOrNull;
  if (monthly == null) return null;
  double rate(ProPlan p) => p.any.chargePaise / monthsIn(p.days!);
  ProPlan? best;
  for (final p in length) {
    if (monthsIn(p.days!) <= 1 || rate(p) >= rate(monthly)) continue;
    if (best == null || rate(p) < rate(best)) best = p;
  }
  return best;
}

/// The Pro plans as a snapping swipe: one big card per plan with the neighbours peeking in. The plan on screen is the
/// selected plan, so the page and the pay bar can never disagree. [onBuy], when given, adds the dark pill inside the
/// card; leave it null when a pay bar sits below the carousel.
class ProPlanCarousel extends StatelessWidget {
  const ProPlanCarousel({
    super.key,
    required this.plans,
    required this.selectedKey,
    required this.autoRenew,
    required this.onPick,
    this.features = const [],
    this.excluded = const [],
    this.onBuy,
    this.isPro = false,
    this.onPromoEnded,
  });

  final List<ProPlan> plans;
  final String selectedKey;
  final bool autoRenew;
  final ValueChanged<String> onPick;

  /// Lines from the catalogue's `proFeatures`. Empty uses [defaultProFeatures].
  final List<String> features;

  /// Lines to show with a cross. Empty by default: nothing is listed as missing unless Desk says so.
  final List<String> excluded;
  final void Function(ProductView product)? onBuy;
  final bool isPro;

  /// Called once when a promo end time passes on screen, so the caller can reload the catalogue.
  final VoidCallback? onPromoEnded;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final screenH = MediaQuery.sizeOf(context).height;
    final height = (screenH * (scale > 1.3 ? 0.82 : 0.7)).clamp(440.0, 720.0);
    final best = bestValuePlan(plans);
    final monthly = plans
        .where((x) => x.days != null && monthsIn(x.days!) == 1)
        .firstOrNull;
    final index = plans.indexWhere((p) => p.key == selectedKey);
    return HmSnapCarousel(
      label: 'Plan',
      height: height,
      page: index < 0 ? 0 : index,
      itemCount: plans.length,
      onPageChanged: (i) => onPick(plans[i].key),
      itemBuilder: (context, i) {
        final plan = plans[i];
        return ProPlanTile(
          key: Key('plan-${plan.key}'),
          plan: plan,
          selected: plan.key == selectedKey,
          best: plan.key == best?.key,
          autoRenew: autoRenew && plan.canRenew,
          savingPaise: savingsPaise(plan, monthly),
          features: features.isEmpty ? defaultProFeatures : features,
          excluded: excluded,
          onTap: () => onPick(plan.key),
          onBuy: onBuy,
          isPro: isPro,
          onPromoEnded: onPromoEnded,
        );
      },
    );
  }
}

/// One plan as a tall rounded card: a soft gem, the plan name, one line, an ornament, the list, the price, and an
/// optional dark pill. Content scrolls inside the card at large text sizes rather than overflowing.
class ProPlanTile extends StatelessWidget {
  const ProPlanTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.best,
    required this.autoRenew,
    required this.features,
    required this.onTap,
    this.excluded = const [],
    this.savingPaise,
    this.onBuy,
    this.isPro = false,
    this.onPromoEnded,
  });

  final ProPlan plan;
  final bool selected;
  final bool best;
  final bool autoRenew;
  final int? savingPaise;
  final List<String> features;
  final List<String> excluded;
  final VoidCallback onTap;
  final void Function(ProductView product)? onBuy;
  final bool isPro;
  final VoidCallback? onPromoEnded;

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
    final hint = plan.perMonth ?? _monthlyHint(plan, product);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = Color.alphaBlend(
      p.primary.withValues(alpha: dark ? 0.16 : 0.10),
      p.surface,
    );
    final bottom = Color.alphaBlend(
      p.gold.withValues(alpha: dark ? 0.26 : 0.30),
      p.surface,
    );
    final label =
        '${plan.title}, ${product.price}, $cadence.'
        '${product.promoActive ? ' ${product.percentOff ?? 0} percent off, was ${product.listPrice}.' : ''}'
        '${best ? ' Best value.' : ''}${selected ? ' Selected.' : ''}';
    return Semantics(
      container: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: HmMotion.fast,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HmRadius.xl),
            border: Border.all(
              color: selected ? p.primary : p.outline,
              width: selected ? 2 : 1,
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [top, p.surface, bottom],
              stops: const [0, 0.55, 1],
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                top: -34,
                right: -30,
                child: ExcludeSemantics(child: _SoftGem(colour: p.primary)),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(HmSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: HmSpace.xs,
                      runSpacing: HmSpace.xs,
                      children: [
                        if (best) const HmTag(label: 'Best value', dense: true),
                        if (plan.badge != null && !best)
                          HmTag(label: plan.badge!, dense: true),
                      ],
                    ),
                    SizedBox(
                      height: best || plan.badge != null ? HmSpace.md : 32,
                    ),
                    Text(
                      plan.title,
                      style: text.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: HmSpace.xs),
                    Text(
                      product.description,
                      style: text.bodyMedium?.copyWith(color: p.textMuted),
                    ),
                    const SizedBox(height: HmSpace.md),
                    _Ornament(colour: p.outline, accent: p.gold),
                    const SizedBox(height: HmSpace.md),
                    for (final line in features)
                      _Line(text: line, included: true),
                    for (final line in excluded)
                      _Line(text: line, included: false),
                    const SizedBox(height: HmSpace.lg),
                    PromoPrice(
                      product: product,
                      onEnded: onPromoEnded,
                      price: Text(
                        product.price,
                        key: Key('price-${plan.key}'),
                        style: text.displaySmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      cadence,
                      style: text.bodyMedium?.copyWith(color: p.textMuted),
                    ),
                    if (hint != null)
                      Text(
                        hint,
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    Text(
                      priceTodayNote,
                      key: Key('price-note-${plan.key}'),
                      style: text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                    if (savingPaise != null)
                      Text(
                        'Saves ${rupees(savingPaise!)} against paying monthly',
                        key: Key('saving-${plan.key}'),
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    if (onBuy != null) ...[
                      const SizedBox(height: HmSpace.lg),
                      _Pill(
                        key: Key('plan-buy-${plan.key}'),
                        label:
                            '${isPro ? 'Extend Pro' : 'Get Pro'} · ${product.price}',
                        onTap: () => onBuy!(product),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One-month plans have no longer length to compare, so their per-month line is the price itself.
String? _monthlyHint(ProPlan plan, ProductView product) {
  final d = plan.days;
  if (d == null || product.kind == 'exam_pass' || monthsIn(d) != 1) return null;
  return '${product.price} a month';
}

class _Line extends StatelessWidget {
  const _Line({required this.text, required this.included});

  final String text;
  final bool included;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final style = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: Semantics(
        label: '${included ? 'Included' : 'Not included'}: $text',
        excludeSemantics: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              included ? Icons.check_circle_rounded : Icons.cancel_outlined,
              size: 20,
              color: included ? p.success : p.textMuted,
            ),
            const SizedBox(width: HmSpace.sm),
            Expanded(
              child: Text(
                text,
                style: style?.copyWith(
                  color: included ? null : p.textMuted,
                  decoration: included ? null : TextDecoration.lineThrough,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A hairline with a small diamond in the middle.
class _Ornament extends StatelessWidget {
  const _Ornament({required this.colour, required this.accent});

  final Color colour;
  final Color accent;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: [
        Expanded(child: Divider(color: colour, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HmSpace.sm),
          child: Transform.rotate(
            angle: 0.785398,
            child: Container(width: 8, height: 8, color: accent),
          ),
        ),
        Expanded(child: Divider(color: colour, height: 1)),
      ],
    ),
  );
}

/// A soft glow in place of a photo: three stacked radial gradients. No blur filter, so it costs almost nothing.
class _SoftGem extends StatelessWidget {
  const _SoftGem({required this.colour});

  final Color colour;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 150,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            colour.withValues(alpha: 0.28),
            colour.withValues(alpha: 0.10),
            colour.withValues(alpha: 0),
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: Center(
        child: Transform.rotate(
          angle: 0.785398,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [
                  colour.withValues(alpha: 0.55),
                  colour.withValues(alpha: 0.18),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? const Color(0xFFF4EEE4) : const Color(0xFF1B1A24);
    final fg = dark ? const Color(0xFF1B1A24) : const Color(0xFFFFFFFF);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(HmRadius.pill),
        child: InkWell(
          borderRadius: BorderRadius.circular(HmRadius.pill),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
