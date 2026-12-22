import 'dart:math' as math;

import 'package:flutter/services.dart';

import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../domain/study_map_view.dart';

/// The Study Map as a level road (design/ui/06, BOLT-0118). On arrival the road draws itself down the
/// screen, each lamp pops in as the road reaches it, an amber trail runs over the finished stretch, and Mey stands
/// on the next lamp to light, which then pulses. Each lamp carries its level number. Lamps are buttons named
/// after their topic, so the map reads as a list for screen readers; the road is decoration and hidden from them.
///
/// When a lamp has just been lit, Mey does not jump: the screen follows Mey as they walk the road from the lamp
/// they lit to the next one (the "journey"). [onJourney] tells the app to hide its bars for that moment.
/// Under reduce motion (OS, Calm or Lite) everything is shown at rest.
class LampPath extends StatefulWidget {
  const LampPath({
    super.key,
    required this.topics,
    this.onTap,
    this.restedAt,
    this.onRested,
    this.onJourney,
  });

  final List<TopicView> topics;
  final ValueChanged<TopicView>? onTap;

  /// The topic id Mey last stood on. When it is now lit and Mey belongs further down, Mey walks there.
  final String? restedAt;

  /// Mey stands still on this topic (after the intro or a journey).
  final ValueChanged<String>? onRested;

  /// True when a journey starts, false when it ends or the map leaves the screen.
  final ValueChanged<bool>? onJourney;

  static const rowHeight = 132.0;
  static const node = 84.0;

  /// The first topic with a lesson that is not lit yet: where Mey stands.
  static int nextIndex(List<TopicView> topics) =>
      topics.indexWhere((t) => t.hasLesson && !t.lamp.lit);

  @override
  State<LampPath> createState() => _LampPathState();
}

class _LampPathState extends State<LampPath> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: (500 + widget.topics.length * 90).clamp(700, 2200),
    ),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  late final AnimationController _walk = AnimationController(vsync: this)
    ..addListener(_followMey)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _arrive();
    });
  bool _still = false;

  /// Index Mey walks from and to; null when not travelling.
  int? _from;
  int? _to;
  double _startPixels = 0;

  // The road is measured once per layout, not on every frame.
  List<Offset>? _roadPoints;
  PathMetric? _metric;
  List<double> _dist = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = HmModes.reduceMotion(context);
    if (_still) {
      _intro.value = 1;
      _pulse.value = 0;
      if (_walk.isAnimating) _endJourney();
    } else if (_intro.value == 0 && !_intro.isAnimating) {
      _intro.forward().whenComplete(() {
        // A few gentle pulses on the next lamp, then rest (saves battery, lets tests settle).
        if (mounted) _pulse.repeat(count: 8);
        _settle();
      });
    }
    // The map may only now be on screen (the check screen above it closed, or the tab was shown again).
    _settle();
  }

  @override
  void didUpdateWidget(covariant LampPath old) {
    super.didUpdateWidget(old);
    if (LampPath.nextIndex(old.topics) != LampPath.nextIndex(widget.topics)) {
      _settle();
    }
  }

  /// Either start Mey's walk (a lamp was lit since Mey last stood still) or just remember where Mey stands.
  void _settle() {
    if (!mounted || _walk.isAnimating || _intro.isAnimating) return;
    // Covered by another screen or tab: tickers are off, so wait and try again when shown.
    if (!TickerMode.valuesOf(context).enabled) return;
    final topics = widget.topics;
    final now = LampPath.nextIndex(topics);
    if (now < 0) return;
    final restId = widget.restedAt;
    final from = restId == null ? -1 : topics.indexWhere((t) => t.id == restId);
    if (!_still && from >= 0 && from < now && topics[from].lamp.lit) {
      _startJourney(from, now);
      return;
    }
    final id = topics[now].id;
    _later(() => widget.onRested?.call(id));
  }

  void _startJourney(int from, int to) {
    final scroll = Scrollable.maybeOf(context)?.position;
    _startPixels = scroll?.pixels ?? 0;
    setState(() {
      _from = from;
      _to = to;
    });
    _later(() => widget.onJourney?.call(true));
    final steps = to - from;
    _walk.duration = Duration(
      milliseconds: (2000 + 450 * steps).clamp(2400, 4600),
    );
    _pulse.stop();
    _walk.forward(from: 0);
  }

  void _arrive() {
    final to = _to;
    HapticFeedback.mediumImpact();
    _endJourney();
    if (to != null && to < widget.topics.length) {
      final id = widget.topics[to].id;
      _later(() => widget.onRested?.call(id));
    }
    if (mounted) _pulse.repeat(count: 8);
  }

  void _endJourney() {
    _walk.stop();
    _from = null;
    _to = null;
    _later(() => widget.onJourney?.call(false));
    if (mounted) setState(() {});
  }

  /// 0..1 progress of Mey along the road between the two lamps: a pause, the walk, a pause.
  double get _meyT => Curves.easeInOutCubic.transform(
    ((_walk.value - 0.22) / 0.58).clamp(0.0, 1.0),
  );

  /// Keeps Mey near the middle of the screen while they walk. First eases the screen over to where Mey starts.
  void _followMey() {
    final from = _from, to = _to, metric = _metric;
    if (from == null || to == null || metric == null || !mounted) return;
    final scroll = Scrollable.maybeOf(context)?.position;
    final box = context.findRenderObject();
    final scrollBox = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (scroll == null || box is! RenderBox || scrollBox is! RenderBox) return;
    final d = _dist[from] + (_dist[to] - _dist[from]) * _meyT;
    final y = metric.getTangentForOffset(d)!.position.dy;
    // Where the top of the road sits in the scrolled content right now.
    final roadTop =
        scroll.pixels + box.localToGlobal(Offset.zero, ancestor: scrollBox).dy;
    final target = roadTop + y - scroll.viewportDimension * 0.5;
    final ease = Curves.easeOutCubic.transform(
      (_walk.value / 0.22).clamp(0.0, 1.0),
    );
    final pix = _startPixels + (target - _startPixels) * ease;
    scroll.jumpTo(pix.clamp(scroll.minScrollExtent, scroll.maxScrollExtent));
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    _walk.dispose();
    super.dispose();
  }

  /// Tell the app after this frame: providers must not change while the tree is building.
  void _later(VoidCallback fn) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => fn());

  void _measure(List<Offset> points) {
    if (points.isEmpty) return;
    if (identical(_roadPoints, points) || _sameAs(_roadPoints, points)) return;
    _roadPoints = points;
    _metric = roadPath(points).computeMetrics().first;
    // Distance along the road of each lamp: one pass, since the lamps come in road order.
    final m = _metric!;
    final out = <double>[];
    var i = 0;
    for (var d = 0.0; d < m.length && i < points.length; d += 4) {
      if ((m.getTangentForOffset(d)!.position - points[i]).distance < 6) {
        out.add(d);
        i++;
      }
    }
    while (out.length < points.length) {
      out.add(m.length);
    }
    _dist = out;
  }

  static bool _sameAs(List<Offset>? a, List<Offset> b) {
    if (a == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final topics = widget.topics;
    final next = LampPath.nextIndex(topics);
    final done = next < 0 ? topics.length : next;
    const rowH = LampPath.rowHeight;
    const nodeS = LampPath.node;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        Offset centre(int i) => Offset(
          // An even zig-zag: centre, right, centre, left, ... joined by one smooth curve.
          w / 2 +
              math.sin(i * math.pi / 2) * math.min(w / 2 - nodeS * 0.75, 150),
          rowH * i + rowH / 2,
        );
        final points = [for (var i = 0; i < topics.length; i++) centre(i)];
        _measure(points);
        final height = rowH * topics.length + HmSpace.lg;
        return AnimatedBuilder(
          animation: Listenable.merge([_intro, _pulse, _walk]),
          builder: (context, _) {
            final t = Curves.easeOutCubic.transform(_intro.value);
            // Mey hops in during the last 30% of the intro.
            final hop = ((_intro.value - 0.7) / 0.3).clamp(0.0, 1.0);
            final travelling = _from != null && _to != null;
            // Mey's place on the road while walking, and how far the amber trail has reached.
            Offset? mey;
            double? trailEnd;
            if (travelling &&
                _metric != null &&
                _dist.length == points.length) {
              final d = _dist[_from!] + (_dist[_to!] - _dist[_from!]) * _meyT;
              mey = _metric!.getTangentForOffset(d)!.position;
              trailEnd = d;
            }
            return SizedBox(
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: _RoadPainter(
                          dark: Theme.of(context).brightness == Brightness.dark,
                          points,
                          metric: _metric,
                          progress: t,
                          trailDistance:
                              trailEnd ??
                              (done > 0
                                  ? _dist[math.min(done, points.length) - 1]
                                  : 0),
                          pulse: next < 0 || travelling
                              ? null
                              : (centre(next), _pulse.value),
                        ),
                      ),
                    ),
                  ),
                  for (final (i, topic) in topics.indexed)
                    () {
                      // A lamp appears when the road reaches it.
                      final reach = topics.length <= 1
                          ? 0.0
                          : i / topics.length;
                      final s = ((t - reach) / 0.18).clamp(0.0, 1.0);
                      // Fade and lift in, no bounce.
                      final e = Curves.easeOutCubic.transform(s);
                      // While Mey walks, the lamp they walk to stays dim until they arrive.
                      final isNext = i == next && !travelling;
                      return Positioned(
                        left: (centre(i).dx - 60).clamp(0, w - 120),
                        top: centre(i).dy - nodeS / 2 - 8,
                        width: 120,
                        child: Opacity(
                          opacity: e,
                          child: Transform.translate(
                            offset: Offset(0, (1 - e) * 18),
                            child: _Node(
                              topic: topic,
                              level: i + 1,
                              isNext: isNext,
                              meyIn: isNext ? hop : 1,
                              onTap: widget.onTap == null
                                  ? null
                                  : () => widget.onTap!(topic),
                            ),
                          ),
                        ),
                      );
                    }(),
                  if (mey != null)
                    Positioned(
                      left: (mey.dx - 60).clamp(0, w - 120),
                      // A small hop with every stride.
                      top:
                          mey.dy -
                          nodeS / 2 -
                          8 -
                          math
                                  .sin(_meyT * math.pi * (2 + (_to! - _from!)))
                                  .abs() *
                              14,
                      width: 120,
                      child: const IgnorePointer(
                        child: ExcludeSemantics(
                          child: Center(
                            child: HmPicture(HmPic.meyWink, height: 98),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// A Catmull-Rom spline through every lamp, so the road bends smoothly with no kinks between lamps.
Path roadPath(List<Offset> points) {
  final pts = [
    Offset(points.first.dx, points.first.dy - 60),
    ...points,
    Offset(points.last.dx, points.last.dy + 70),
  ];
  final path = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (var i = 0; i < pts.length - 1; i++) {
    final p0 = pts[i == 0 ? 0 : i - 1];
    final p1 = pts[i];
    final p2 = pts[i + 1];
    final p3 = pts[i + 2 < pts.length ? i + 2 : i + 1];
    final c1 = p1 + (p2 - p0) / 6;
    final c2 = p2 - (p3 - p1) / 6;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  return path;
}

class _Node extends StatelessWidget {
  const _Node({
    required this.topic,
    required this.level,
    required this.isNext,
    required this.meyIn,
    this.onTap,
  });

  final TopicView topic;
  final int level;
  final bool isNext;

  /// 0..1: Mey's hop onto the next lamp (arc up, land with a squash).
  final double meyIn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final l = topic.lamp;
    final (pic, words) = !topic.hasLesson
        ? (HmPic.lampLocked, 'lesson coming soon')
        : isNext
        ? (HmPic.meyWink, 'next to light')
        : l.gold
        ? (HmPic.lampGold, 'gold')
        : l.lit && l.dim != HmLampDim.bright
        ? (HmPic.lampFading, 'dimming')
        : l.lit
        ? (HmPic.lampLit, 'lit')
        : (HmPic.lampDim, 'not lit yet');
    final glow = l.lit && !l.gold && l.dim == HmLampDim.bright && !isNext;
    Widget lamp = isNext
        ? Transform.translate(
            offset: Offset(
              0,
              -math.sin(meyIn * math.pi) * 46 - (1 - meyIn) * 30,
            ),
            child: Opacity(
              opacity: meyIn == 0 ? 0 : 1,
              child: Transform.scale(
                scaleY: 1,
                alignment: Alignment.bottomCenter,
                child: HmPicture(pic, height: LampPath.node + 14),
              ),
            ),
          )
        : HmPicture(pic, height: LampPath.node);
    // When a lesson or check changes this lamp (not lit -> lit -> Gold), the new picture grows in over the old
    // one with a short spring. At rest under Calm Mode, Lite Mode and reduce motion.
    if (!hmMotionOff(context)) {
      lamp = AnimatedSwitcher(
        key: Key('lamp-switch-${topic.id}'),
        duration: HmMotion.pop,
        switchInCurve: HmMotion.spring,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.8, end: 1).animate(anim),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(pic), child: lamp),
      );
    }
    if (glow) {
      lamp = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: p.primary.withValues(alpha: 0.35),
              blurRadius: 28,
              spreadRadius: 2,
            ),
          ],
        ),
        child: lamp,
      );
    }
    if (!topic.hasLesson) lamp = Opacity(opacity: 0.75, child: lamp);
    final badgeColor = !topic.hasLesson
        ? const Color(0xFFCFC6B8)
        : l.gold
        ? const Color(0xFFE0A400)
        : l.lit
        ? p.primary
        : isNext
        ? p.primaryShade
        : const Color(0xFFB9AE9C);
    return Semantics(
      button: onTap != null,
      label: lampSemanticsLabel(topic.name, l),
      hint: words,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('lamp-${topic.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Shared element with the topic's lesson (Study Map -> topic).
                Hero(tag: 'lamp-${topic.id}', child: lamp),
                Positioned(
                  right: 6,
                  bottom: 2,
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                    ),
                    child: Text(
                      '$level',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              topic.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: text.labelMedium?.copyWith(
                color: topic.hasLesson ? p.text : p.textMuted,
                fontWeight: isNext ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The road: a soft beige band drawn down to [progress], an amber dotted trail over the finished stretch (up to
/// [trailDistance] along the road), and pulsing rings under the next lamp.
class _RoadPainter extends CustomPainter {
  _RoadPainter(
    this.points, {
    required this.metric,
    required this.progress,
    required this.trailDistance,
    this.pulse,
    this.dark = false,
  });

  final bool dark;
  final List<Offset> points;
  final PathMetric? metric;
  final double progress;
  final double trailDistance;
  final (Offset, double)? pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final dots = Paint()
      ..color = dark ? const Color(0xFF2A261F) : const Color(0xFFEDE5D6);
    for (var y = 24.0; y < size.height; y += 36) {
      for (var x = 18.0; x < size.width; x += 36) {
        canvas.drawCircle(Offset(x, y), 2, dots);
      }
    }
    final metric = this.metric;
    if (points.isEmpty || metric == null || progress <= 0) return;
    final shown = metric.extractPath(0, metric.length * progress);
    canvas
      ..drawPath(
        shown,
        Paint()
          ..color = dark ? const Color(0xFF2A261F) : const Color(0xFFE9E2D5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 64
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        shown,
        Paint()
          ..color = Colors.white.withValues(alpha: dark ? 0.08 : 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    // Amber dots along the road from the start to the last finished lamp (or to Mey while they walk).
    final stop = math.min(trailDistance, metric.length * progress);
    final trail = Paint()..color = const Color(0xFFF5A524);
    for (var d = 0.0; d <= stop; d += 18) {
      canvas.drawCircle(metric.getTangentForOffset(d)!.position, 4.5, trail);
    }
    final pulse = this.pulse;
    if (pulse != null && progress >= 1) {
      final (c, v) = pulse;
      for (final phase in [0.0, 0.5]) {
        final k = (v + phase) % 1;
        canvas.drawCircle(
          c + const Offset(0, 4),
          46 + k * 26,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = const Color(0xFFF5A524).withValues(alpha: (1 - k) * 0.5),
        );
      }
      canvas.drawCircle(
        c + const Offset(0, 4),
        44,
        Paint()
          ..color = (dark ? const Color(0xFF3A3021) : HmTint.amber).withValues(
            alpha: 0.9,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) =>
      old.progress != progress ||
      old.trailDistance != trailDistance ||
      old.pulse != pulse ||
      old.metric != metric ||
      old.points.length != points.length;
}

/// "● 12 lit · ○ 3 dimming · ★ 2 gold": the floating summary under the map.
class LampSummary extends StatelessWidget {
  const LampSummary({super.key, required this.topics});

  final List<TopicView> topics;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme.titleMedium;
    final lit = topics.where((t) => t.lamp.lit).length;
    final dimming = topics
        .where((t) => t.lamp.lit && t.lamp.dim != HmLampDim.bright)
        .length;
    final gold = topics.where((t) => t.lamp.gold).length;
    Widget dot(Color c) => Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    return Semantics(
      label: '$lit lit, $dimming dimming, $gold gold',
      excludeSemantics: true,
      child: HmCard(
        key: const Key('lamp-summary'),
        padding: const EdgeInsets.symmetric(
          horizontal: HmSpace.lg,
          vertical: HmSpace.md,
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HmSpace.sm,
          runSpacing: HmSpace.xs,
          children: [
            dot(p.primary),
            Text('$lit lit', style: text),
            Text('·', style: text?.copyWith(color: p.textMuted)),
            dot(const Color(0xFFE2DBCF)),
            Text('$dimming dimming', style: text),
            Text('·', style: text?.copyWith(color: p.textMuted)),
            Icon(Icons.star_rounded, color: p.primary, size: 20),
            Text('$gold gold', style: text),
          ],
        ),
      ),
    );
  }
}
