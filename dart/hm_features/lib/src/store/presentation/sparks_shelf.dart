import 'dart:math' as math;

import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/store_models.dart';
import 'pricing/promo_price.dart';

/// Sparks packs as polished cards. Sparks are cosmetic only: they buy avatar frames, themes and Map skins, and no
/// game ever pays them out. Packs and prices come from the server.
class SparksShelf extends StatelessWidget {
  const SparksShelf({
    super.key,
    required this.packs,
    required this.balance,
    required this.buyingId,
    required this.onBuy,
  });

  final List<ProductView> packs;

  /// The learner's balance, or null while unknown.
  final int? balance;

  /// The product being bought right now, or null.
  final String? buyingId;
  final void Function(ProductView pack) onBuy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Sparks',
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ),
            if (balance != null)
              HmTag(
                key: const Key('sparks-balance'),
                label: '$balance Sparks',
                icon: Icons.auto_awesome_rounded,
              ),
          ],
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          'Cosmetic only. Sparks buy avatar frames, themes and Map skins. '
          'They never win prizes and cannot be cashed out.',
          key: const Key('sparks-copy'),
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.md),
        HmSnapCarousel(
          label: 'Sparks pack',
          keyPrefix: 'sparks-carousel',
          height:
              (300 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.2))
                  .clamp(300.0, 620.0),
          itemCount: packs.length,
          itemBuilder: (context, i) => SparksCard(
            key: Key('sparks-${packs[i].id}'),
            pack: packs[i],
            index: i,
            tall: true,
            busy: buyingId == packs[i].id,
            enabled: buyingId == null,
            onTap: () => onBuy(packs[i]),
          ),
        ),
        const SizedBox(height: HmSpace.xs),
        Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 18, color: p.textMuted),
            const SizedBox(width: HmSpace.xs),
            Expanded(
              child: Text(
                'Sparks are only bought, never won.',
                key: const Key('sparks-never-won'),
                style: text.bodySmall?.copyWith(color: p.textMuted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SparksCard extends StatelessWidget {
  const SparksCard({
    super.key,
    required this.pack,
    required this.index,
    required this.tall,
    required this.busy,
    required this.enabled,
    required this.onTap,
  });

  final ProductView pack;
  final int index;

  /// Stacked layout for a row of cards; false is a full-width row for phones.
  final bool tall;
  final bool busy;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final coin = SparksCoin(index: index, size: tall ? 56 : 44);
    final amount = Text(
      '${pack.sparks}',
      style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
    );
    final badge = pack.badge;
    final price = busy
        ? const SizedBox.square(dimension: 22, child: HmSpinner())
        : pack.promoActive
        ? PromoPrice(
            product: pack,
            alignEnd: !tall,
            price: _PricePill(label: pack.price),
          )
        : _PricePill(label: pack.price);
    return HmCard(
      onTap: enabled ? onTap : null,
      semanticLabel:
          '${pack.sparks} Sparks, ${pack.price}'
          '${pack.promoActive ? ', was ${pack.listPrice}' : ''}',
      color: Color.alphaBlend(p.gold.withValues(alpha: 0.12), p.surface),
      child: tall
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                coin,
                const SizedBox(height: HmSpace.sm),
                amount,
                Text(
                  'Sparks',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
                if (badge != null) ...[
                  const SizedBox(height: HmSpace.xs),
                  HmTag(label: badge, dense: true),
                ],
                const SizedBox(height: HmSpace.md),
                price,
              ],
            )
          : Row(
              children: [
                coin,
                const SizedBox(width: HmSpace.md),
                Expanded(
                  child: Wrap(
                    spacing: HmSpace.sm,
                    runSpacing: HmSpace.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      amount,
                      Text(
                        'Sparks',
                        style: text.bodyMedium?.copyWith(color: p.textMuted),
                      ),
                      if (badge != null) HmTag(label: badge, dense: true),
                    ],
                  ),
                ),
                const SizedBox(width: HmSpace.md),
                price,
              ],
            ),
    );
  }
}

class _PricePill extends StatelessWidget {
  const _PricePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HmSpace.lg,
        vertical: HmSpace.sm,
      ),
      decoration: BoxDecoration(
        color: p.primary,
        borderRadius: BorderRadius.circular(HmRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: p.onPrimary,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

/// The coin turns once as the card appears (a short spring, staggered by [index]). Still under the OS reduce-motion
/// setting, Calm Mode, Lite Mode and the Exam Hall. It runs once and stops, so nothing keeps ticking behind the screen.
class SparksCoin extends StatelessWidget {
  const SparksCoin({super.key, required this.index, this.size = 44});

  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final coin = HmPicture(HmPic.coin, width: size, height: size);
    if (hmMotionOff(context)) {
      return KeyedSubtree(key: const Key('coin-still'), child: coin);
    }
    final lead = 70 * index.clamp(0, 5);
    final total = 380 + lead;
    return TweenAnimationBuilder<double>(
      key: const Key('coin-spin'),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(lead / total, 1, curve: Curves.easeOutBack),
      child: coin,
      builder: (context, t, child) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0012)
          ..rotateY((1 - t) * 2 * math.pi)
          ..scaleByDouble(0.7 + 0.3 * t, 0.7 + 0.3 * t, 1, 1),
        child: child,
      ),
    );
  }
}
