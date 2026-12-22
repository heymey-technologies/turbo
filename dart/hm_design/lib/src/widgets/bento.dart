import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'art.dart';
import 'buttons.dart';
import 'mey.dart';
import 'motion.dart';
import 'views.dart';

/// Bento layout (BOLT-0110): one hero tile on top, then tiles in a two-column grid. Tiles with
/// `span: 2` take a full row. On narrow screens or large text (200%) the grid becomes one column,
/// so nothing is cut off.
class HmBentoGrid extends StatelessWidget {
  const HmBentoGrid({super.key, required this.children, this.gap = HmSpace.lg});

  final List<HmBentoTile> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, box) {
        final oneColumn = box.maxWidth < 340 || textScale > 1.4;
        final rows = <Widget>[];
        var i = 0;
        var n = 0;
        while (i < children.length) {
          final a = children[i];
          final canPair =
              !oneColumn &&
              a.span == 1 &&
              i + 1 < children.length &&
              children[i + 1].span == 1;
          if (canPair) {
            final b = children[i + 1];
            // No IntrinsicHeight: tiles may hold LayoutBuilders (progress bars).
            rows.add(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: HmEnter(index: n++, child: a),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    child: HmEnter(index: n++, child: b),
                  ),
                ],
              ),
            );
            i += 2;
          } else {
            rows.add(HmEnter(index: n++, child: a));
            i += 1;
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) SizedBox(height: gap),
              rows[r],
            ],
          ],
        );
      },
    );
  }
}

/// The Bauhaus corner mark on a tile: a circle, a square or a triangle.
enum HmShape { circle, square, triangle, none }

/// One bento tile: an outlined [HmCard] with an optional eyebrow, a corner shape and one child.
class HmBentoTile extends StatelessWidget {
  const HmBentoTile({
    super.key,
    required this.child,
    this.span = 1,
    this.eyebrow,
    this.color,
    this.shape = HmShape.none,
    this.shapeColor,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(HmSpace.lg),
  });

  final Widget child;

  /// 1 = half a row, 2 = a full row.
  final int span;

  /// A short label above the content, e.g. "Plan".
  final String? eyebrow;
  final Color? color;
  final HmShape shape;
  final Color? shapeColor;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final plain = HmPlain.of(context);
    final text = Theme.of(context).textTheme;
    final fill = color ?? p.surface;
    final onFill = _onColor(p, fill);
    return HmCard(
      color: fill,
      onTap: onTap,
      semanticLabel: semanticLabel,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          if (!plain &&
              shape != HmShape.none &&
              p.brightness == Brightness.dark)
            Positioned(
              right: -10,
              top: -10,
              child: ExcludeSemantics(
                child: HmShapeMark(
                  shape: shape,
                  color: shapeColor ?? p.gold,
                  size: 44,
                ),
              ),
            ),
          Padding(
            padding: padding,
            child: DefaultTextStyle.merge(
              style: TextStyle(color: onFill),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (eyebrow != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 36),
                      child: Text(
                        eyebrow!.toUpperCase(),
                        style: text.labelMedium?.copyWith(
                          color: onFill,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: HmSpace.sm),
                  ],
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Text colour for a tile fill: ink on light fills, light text on blue/red/dark fills.
Color _onColor(HmPalette p, Color fill) {
  if (fill == p.primary) return p.onPrimary;
  if (fill == p.blue) return p.onBlue;
  if (fill == p.gold) return p.onGold;
  return p.text;
}

/// The hero tile of a bento screen (warm light, BOLT-0117): an amber-tinted card with an eyebrow,
/// a big title, a line of text and one pill action on the left, and Mey (or other art) on the
/// right. At 200% text the picture moves under the text so nothing is squeezed.
class HmBentoHero extends StatelessWidget {
  const HmBentoHero({
    super.key,
    required this.title,
    this.eyebrow,
    this.message,
    this.art,
    this.pic,
    this.picSize = 132,
    this.footer,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.actionKey,
    this.color,
  });

  final String title;
  final String? eyebrow;
  final String? message;
  final HmArtName? art;

  /// A mascot pose or illustration; wins over [art].
  final HmPic? pic;
  final double picSize;
  final Widget? footer;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  /// Key for the action button, for tests.
  final Key? actionKey;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final plain = HmPlain.of(context);
    final text = Theme.of(context).textTheme;
    final fill = plain
        ? p.surface
        : (color ??
              (p.brightness == Brightness.light
                  ? context.tint(HmTint.amber)
                  : p.surface2));
    final on = _onColor(p, fill);
    final narrow = MediaQuery.textScalerOf(context).scale(16) / 16 > 1.4;
    final Widget? picture = plain
        ? null
        : pic != null
        ? HmMey(pic!, size: narrow ? picSize * 0.75 : picSize)
        : art != null
        ? HmArt(art!, size: narrow ? 72 : 96)
        : null;
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!.toUpperCase(),
            style: text.labelLarge?.copyWith(
              color: p.brightness == Brightness.light ? p.goldText : on,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: HmSpace.sm),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.headlineSmall?.copyWith(
              color: on,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: HmSpace.xs),
          Text(
            message!,
            style: text.bodyLarge?.copyWith(
              color: on.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (footer != null) ...[const SizedBox(height: HmSpace.md), footer!],
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: HmSpace.lg),
          HmPrimaryButton(
            key: actionKey,
            label: actionLabel!,
            onPressed: onAction,
            icon: actionIcon,
          ),
        ],
      ],
    );
    return HmCard(
      color: fill,
      padding: const EdgeInsets.all(HmSpace.xl),
      child: narrow || picture == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                left,
                if (picture != null) ...[
                  const SizedBox(height: HmSpace.md),
                  Center(child: picture),
                ],
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 3, child: left),
                const SizedBox(width: HmSpace.sm),
                Flexible(flex: 2, child: Center(child: picture)),
              ],
            ),
    );
  }
}

/// A big number with a small label under it, for stat tiles ("12 lamps lit").
class HmStat extends StatelessWidget {
  const HmStat({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = DefaultTextStyle.of(context).style.color;
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: text.displaySmall?.copyWith(
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(label, style: text.labelLarge?.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// A Bauhaus shape: a circle, a square or a triangle with an ink outline. Decorative.
class HmShapeMark extends StatelessWidget {
  const HmShapeMark({
    super.key,
    required this.shape,
    required this.color,
    this.size = 32,
  });

  final HmShape shape;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _ShapePainter(shape, color, context.hm.outline),
  );
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.shape, this.color, this.ink);

  final HmShape shape;
  final Color color;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    const w = HmBauhaus.strokeSmall;
    final path = switch (shape) {
      HmShape.circle =>
        Path()..addOval(Rect.fromLTWH(w, w, s - 2 * w, s - 2 * w)),
      HmShape.square =>
        Path()..addRect(Rect.fromLTWH(w, w, s - 2 * w, s - 2 * w)),
      HmShape.triangle =>
        Path()
          ..moveTo(s / 2, w)
          ..lineTo(s - w, s - w)
          ..lineTo(w, s - w)
          ..close(),
      HmShape.none => Path(),
    };
    canvas
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeJoin = StrokeJoin.round
          ..color = ink,
      );
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.shape != shape || old.color != color || old.ink != ink;
}

/// A small persistent "Beta" chip. Screen readers and long-press hear the full line, and a tap
/// shows it: "HeyMey is in beta and still being built."
class HmBetaChip extends StatelessWidget {
  const HmBetaChip({super.key});

  static const message = 'HeyMey is in beta and still being built.';

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Tooltip(
      message: message,
      child: Semantics(
        button: true,
        label: 'Beta. $message',
        excludeSemantics: true,
        child: InkWell(
          onTap: () => ScaffoldMessenger.maybeOf(
            context,
          )?.showSnackBar(const SnackBar(content: Text(message))),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: HmSizes.minTapTarget,
              minWidth: HmSizes.minTapTarget,
            ),
            child: Center(
              widthFactor: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: HmSpace.md,
                  vertical: HmSpace.xs,
                ),
                decoration: BoxDecoration(
                  color: context.tint(HmTint.amber),
                  borderRadius: BorderRadius.circular(HmRadius.pill),
                ),
                child: Text(
                  'Beta',
                  style: text.labelLarge?.copyWith(
                    color: p.primaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A compact hero for lists that already carry many tiles (Today): an eyebrow, a title of at most two
/// lines, one short line, a small mascot at the side, one primary button and a row of small actions.
/// About 40% shorter than [HmBentoHero]. At 200% text the mascot is dropped so nothing is squeezed.
class HmCompactHero extends StatelessWidget {
  const HmCompactHero({
    super.key,
    required this.title,
    this.eyebrow,
    this.message,
    this.pic,
    this.primaryLabel,
    this.primarySemanticLabel,
    this.primaryKey,
    this.primaryIcon,
    this.onPrimary,
    this.actions = const [],
    this.banner,
  });

  final String title;
  final String? eyebrow;
  final String? message;
  final HmPic? pic;
  final String? primaryLabel;
  final String? primarySemanticLabel;
  final Key? primaryKey;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;

  /// Small actions under the primary button (use [HmGhostButton]).
  final List<Widget> actions;

  /// An optional status row above the button, such as "Done. Well done."
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final plain = HmPlain.of(context);
    final text = Theme.of(context).textTheme;
    final fill = plain
        ? p.surface
        : (p.brightness == Brightness.light
              ? context.tint(HmTint.amber)
              : p.surface2);
    final on = _onColor(p, fill);
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final showPic = pic != null && !plain && scale <= 1.4;
    return HmCard(
      color: fill,
      padding: const EdgeInsets.all(HmSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null) ...[
                      Text(
                        eyebrow!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge?.copyWith(
                          color: p.brightness == Brightness.light
                              ? p.goldText
                              : on,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: HmSpace.xxs),
                    ],
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge?.copyWith(
                          color: on,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: HmSpace.xxs),
                      Text(
                        message!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(
                          color: on.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showPic) ...[
                const SizedBox(width: HmSpace.md),
                ExcludeSemantics(child: HmPicture(pic!, height: 64)),
              ],
            ],
          ),
          if (banner != null) ...[const SizedBox(height: HmSpace.sm), banner!],
          if (primaryLabel != null && onPrimary != null) ...[
            const SizedBox(height: HmSpace.md),
            HmPrimaryButton(
              key: primaryKey,
              label: primaryLabel!,
              semanticLabel: primarySemanticLabel,
              icon: primaryIcon,
              onPressed: onPrimary,
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: HmSpace.xs),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: HmSpace.sm,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}
