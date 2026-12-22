import 'dart:async';

import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/store_models.dart';

/// "5 Dec, 6:30 pm" in the learner's local time.
String formatPromoEnd(DateTime d) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = d.toLocal();
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final mm = l.minute.toString().padLeft(2, '0');
  return '${l.day} ${m[l.month - 1]}, $h:$mm ${l.hour < 12 ? 'am' : 'pm'}';
}

/// "5 h 12 min", "12 min" or "under a minute". Only called inside the last 24 hours of a real promo.
String formatPromoRemaining(Duration d) {
  if (d.inMinutes < 1) return 'under a minute';
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '$m min';
  return '$h h ${m.toString().padLeft(2, '0')} min';
}

/// The price block for one product: the price you pay, and only while the server has a real promo running, the struck
/// original price, a small "N% off" chip, the promo label and the real "Ends ..." line (with a plain countdown in the
/// last 24 hours). With no promo it shows [price] alone. Nothing here invents a number: the list price, the percentage
/// and the end time all come from the server, and the end time is checked against server-corrected time. The countdown
/// is text that updates every 30 seconds; it does not flash, pulse or animate.
class PromoPrice extends StatefulWidget {
  const PromoPrice({
    super.key,
    required this.product,
    required this.price,
    this.onEnded,
    this.alignEnd = false,
  });

  final ProductView product;

  /// The current-price widget, laid out by the caller so every card keeps its own type scale.
  final Widget price;

  /// Called once when the promo end time passes while this is on screen, so the screen can reload the price.
  final VoidCallback? onEnded;
  final bool alignEnd;

  @override
  State<PromoPrice> createState() => _PromoPriceState();
}

class _PromoPriceState extends State<PromoPrice> {
  Timer? _timer;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(PromoPrice old) {
    super.didUpdateWidget(old);
    if (old.product.promoEndsAt != widget.product.promoEndsAt) {
      _ended = false;
      _arm();
    }
  }

  void _arm() {
    _timer?.cancel();
    _timer = null;
    if (widget.product.promoEndsAt == null || !widget.product.promoActive) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final live = widget.product.promoActive;
    if (!live && !_ended) {
      _ended = true;
      _timer?.cancel();
      widget.onEnded?.call();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pr = widget.product;
    if (!pr.promoActive) return widget.price;
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final ends = pr.promoEndsAt;
    final left = pr.promoRemaining;
    final within24h = left != null && left < const Duration(hours: 24);
    final endsLine = ends == null
        ? null
        : within24h
        ? 'Ends in ${formatPromoRemaining(left)} (${formatPromoEnd(ends)})'
        : 'Ends ${formatPromoEnd(ends)}';
    final off = pr.percentOff;
    final label = pr.promoLabel;
    final semantic = StringBuffer('${pr.price}, was ${pr.listPrice}');
    if (off != null && off > 0) semantic.write(', $off percent off');
    if (endsLine != null) semantic.write('. $endsLine');
    return Semantics(
      container: true,
      label: semantic.toString(),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: widget.alignEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              widget.price,
              Text(
                pr.listPrice!,
                key: Key('list-price-${pr.id}'),
                style: text.titleMedium?.copyWith(
                  color: p.textMuted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              if (off != null && off > 0)
                HmTag(
                  key: Key('percent-off-${pr.id}'),
                  label: '$off% off',
                  dense: true,
                ),
            ],
          ),
          if (label != null && label.isNotEmpty)
            Text(
              label,
              key: Key('promo-label-${pr.id}'),
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
          if (endsLine != null)
            Text(
              endsLine,
              key: Key('promo-ends-${pr.id}'),
              style: text.bodySmall?.copyWith(fontWeight: FontWeight.w800),
            ),
        ],
      ),
    );
  }
}

/// The one line under every price, on every plan.
const priceTodayNote = 'Price you pay today. Cancel any time.';
