import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// How rare a cosmetic is. The tier sets how rich the frame looks: common is a plain ring, rare a colour sweep, epic adds
/// a glow and a slow shimmer, legendary adds a few twinkling sparks. Looks only; a tier never changes what a learner
/// can study or win.
enum HmRarity {
  common,
  rare,
  epic,
  legendary;

  static HmRarity parse(String? name) => HmRarity.values.firstWhere(
    (r) => r.name == name,
    orElse: () => HmRarity.common,
  );

  /// Epic and legendary frames move. Every other tier is still.
  bool get animated => index >= HmRarity.epic.index;
}

/// The look of an avatar background (a Pro cosmetic): a pattern name from the catalogue plus two to four colours.
/// Patterns: gradient, dots, waves, aurora, rays, grid. An unknown name draws a gradient, so a pattern that Desk adds
/// before an app update still looks fine.
@immutable
class HmAvatarBackground {
  const HmAvatarBackground({
    required this.pattern,
    required this.colors,
    this.rarity = HmRarity.common,
  });

  final String pattern;
  final List<Color> colors;
  final HmRarity rarity;

  /// Aurora and rays drift slowly for a few seconds. The rest stay still.
  bool get animated => pattern == 'aurora' || pattern == 'rays';

  /// A quiet full-width wash of the same colours, for a header banner behind the avatar. The avatar itself keeps
  /// its own round background; the banner is never a tile of it.
  LinearGradient softGradient({double alpha = 0.22}) => LinearGradient(
    colors: [
      for (final c
          in (colors.length >= 2
              ? colors
              : const [Color(0xFFFFE2B0), Color(0xFFF59E0B)]))
        c.withValues(alpha: alpha),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// A frame (colours and tier) and an optional background, as the learner has equipped them.
@immutable
class HmAvatarDecor {
  const HmAvatarDecor({
    this.frame,
    this.rarity = HmRarity.common,
    this.background,
  });

  final List<Color>? frame;
  final HmRarity rarity;
  final HmAvatarBackground? background;

  /// True when nothing beyond the plain ring is needed.
  bool get isPlain => rarity == HmRarity.common && background == null;
}

/// The ring and the background disc behind one avatar. [child] is the avatar picture, drawn smaller in the middle so
/// the background shows as a halo around it and works with any picture. One light animation runs for epic and
/// legendary frames or a drifting background, and only when motion is allowed. Everything repaints from a single
/// ticker inside a [RepaintBoundary], so a list of avatars stays smooth.
class HmAvatarStage extends StatefulWidget {
  const HmAvatarStage({
    super.key,
    required this.size,
    required this.decor,
    required this.ringBase,
    required this.inner,
    required this.child,
  });

  final double size;
  final HmAvatarDecor decor;

  /// Colours for the ring when the frame has none (the theme's primary and gold).
  final List<Color> ringBase;

  /// The colour between the ring and the picture (the page surface).
  final Color inner;
  final Widget child;

  @override
  State<HmAvatarStage> createState() => _HmAvatarStageState();
}

class _HmAvatarStageState extends State<HmAvatarStage>
    with TickerProviderStateMixin {
  AnimationController? _c;

  /// The shimmer plays two slow loops, then rests on the same picture it started from. It never ticks forever, which
  /// saves battery on a long-open screen and lets tests settle.
  static const _playTime = Duration(seconds: 12);

  bool get _wantsMotion =>
      widget.decor.rarity.animated ||
      (widget.decor.background?.animated ?? false);

  void _sync(bool off) {
    final run = _wantsMotion && !off;
    if (run && _c == null) {
      _c = AnimationController(vsync: this, duration: _playTime)..forward();
    } else if (!run && _c != null) {
      _c!.dispose();
      _c = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(hmMotionOff(context));
  }

  @override
  void didUpdateWidget(HmAvatarStage old) {
    super.didUpdateWidget(old);
    _sync(hmMotionOff(context));
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final d = widget.decor;
    final ring = size * 0.05;
    final gap = size * 0.03;
    final colours = (d.frame != null && d.frame!.length >= 2)
        ? d.frame!
        : widget.ringBase;
    final t = _c ?? const AlwaysStoppedAnimation<double>(0);
    final bg = d.background;
    final inner = size - 2 * (ring + gap);
    final glow = d.rarity.index >= HmRarity.epic.index
        ? [
            BoxShadow(
              color: colours.first.withValues(
                alpha: d.rarity == HmRarity.legendary ? 0.55 : 0.4,
              ),
              blurRadius: size * (d.rarity == HmRarity.legendary ? 0.3 : 0.2),
            ),
          ]
        : const <BoxShadow>[];
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: glow,
              ),
              child: SizedBox.square(dimension: size),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _RingPainter(
                  colours: colours,
                  rarity: d.rarity,
                  ring: ring,
                  t: t,
                ),
              ),
            ),
            // The one disc inside the ring. Everything (surface colour, background pattern, picture) is clipped to
            // this circle, so a background can never show a square corner.
            SizedBox.square(
              dimension: inner,
              child: ClipOval(
                key: const Key('hm-avatar-disc'),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: widget.inner),
                    if (bg != null)
                      CustomPaint(
                        key: const Key('hm-avatar-background'),
                        painter: HmBackgroundPainter(bg, t),
                      ),
                    Center(
                      child: SizedBox.square(
                        dimension: bg == null ? inner : inner * 0.82,
                        child: ClipOval(child: widget.child),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (d.rarity == HmRarity.legendary)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _SparklePainter(colours.last, t)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.colours,
    required this.rarity,
    required this.ring,
    required this.t,
  }) : super(repaint: t);

  final List<Color> colours;
  final HmRarity rarity;
  final double ring;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = ring + size.width * 0.03;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final spin = rarity.animated ? t.value * 4 * math.pi : 0.0;
    if (rarity == HmRarity.common) {
      paint.color = colours.first;
    } else {
      paint.shader = SweepGradient(
        colors: [...colours, colours.first],
        transform: GradientRotation(spin),
      ).createShader(rect);
    }
    final radius = size.width / 2 - stroke / 2;
    canvas.drawCircle(rect.center, radius, paint);
    if (rarity.animated) {
      // A thin bright highlight that travels round the ring.
      final hi = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 0.45
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.7);
      canvas.drawArc(
        Rect.fromCircle(center: rect.center, radius: radius),
        spin - 0.5,
        0.7,
        false,
        hi,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.colours != colours || old.rarity != rarity || old.ring != ring;
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.colour, this.t) : super(repaint: t);

  final Color colour;
  final Animation<double> t;

  static const _spots = [
    (0.14, 0.2, 0.0),
    (0.9, 0.3, 0.33),
    (0.8, 0.88, 0.66),
    (0.1, 0.78, 0.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, phase) in _spots) {
      final w = (math.sin((t.value * 2 + phase) * 2 * math.pi) + 1) / 2;
      final r = size.width * (0.025 + 0.05 * w);
      final c = Offset(size.width * x, size.height * y);
      final path = Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r);
      canvas.drawPath(
        path,
        Paint()..color = colour.withValues(alpha: 0.35 + 0.65 * w),
      );
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.colour != colour;
}

/// Draws one background pattern into whatever box it is given. Public so the store can show the same thing as a swatch.
class HmBackgroundPainter extends CustomPainter {
  HmBackgroundPainter(this.bg, Animation<double> t) : _t = t, super(repaint: t);

  final HmAvatarBackground bg;
  final Animation<double> _t;

  List<Color> get _c => bg.colors.length >= 2
      ? bg.colors
      : const [Color(0xFFFFE2B0), Color(0xFFF59E0B)];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final c = _c;
    final t = _t.value;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [c.first, c.length > 2 ? c[1] : c.last],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );
    final ink = Paint()..color = c.last.withValues(alpha: 0.35);
    switch (bg.pattern) {
      case 'dots':
        final step = size.width / 6;
        for (var y = step / 2; y < size.height; y += step) {
          for (var x = step / 2; x < size.width; x += step) {
            canvas.drawCircle(Offset(x, y), step * 0.13, ink);
          }
        }
      case 'grid':
        final step = size.width / 5;
        final line = Paint()
          ..color = c.last.withValues(alpha: 0.3)
          ..strokeWidth = 1;
        for (var i = 1; i < 5; i++) {
          canvas.drawLine(
            Offset(i * step, 0),
            Offset(i * step, size.height),
            line,
          );
          canvas.drawLine(
            Offset(0, i * step),
            Offset(size.width, i * step),
            line,
          );
        }
      case 'waves':
        final wave = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.04
          ..color = c.last.withValues(alpha: 0.4);
        for (var k = 0; k < 4; k++) {
          final y0 = size.height * (0.22 + 0.2 * k);
          final path = Path()..moveTo(0, y0);
          for (var x = 0.0; x <= size.width; x += 4) {
            path.lineTo(
              x,
              y0 +
                  math.sin(x / size.width * 2 * math.pi + k) *
                      size.height *
                      0.05,
            );
          }
          canvas.drawPath(path, wave);
        }
      case 'rays':
        canvas
          ..save()
          ..translate(size.width / 2, size.height / 2)
          ..rotate(t * 2 * math.pi * 0.5);
        final ray = Paint()..color = c.last.withValues(alpha: 0.28);
        for (var i = 0; i < 8; i++) {
          canvas.rotate(math.pi / 4);
          final p = Path()
            ..moveTo(0, 0)
            ..lineTo(size.width, -size.width * 0.09)
            ..lineTo(size.width, size.width * 0.09)
            ..close();
          canvas.drawPath(p, ray);
        }
        canvas.restore();
      case 'aurora':
        for (var i = 0; i < c.length; i++) {
          final phase = t * 4 * math.pi + i * 2.1;
          final centre = Offset(
            size.width * (0.5 + 0.28 * math.cos(phase)),
            size.height * (0.5 + 0.28 * math.sin(phase + 1)),
          );
          final r = size.width * 0.42;
          canvas.drawCircle(
            centre,
            r,
            Paint()
              ..shader = RadialGradient(
                colors: [
                  c[i].withValues(alpha: 0.7),
                  c[i].withValues(alpha: 0),
                ],
              ).createShader(Rect.fromCircle(center: centre, radius: r)),
          );
        }
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(HmBackgroundPainter old) =>
      old.bg.pattern != bg.pattern || old.bg.colors != bg.colors;
}
