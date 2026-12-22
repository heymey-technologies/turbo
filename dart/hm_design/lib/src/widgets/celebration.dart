import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'buttons.dart';
import 'mey.dart';
import 'screen.dart';

/// The decoration behind a celebration card: a confetti burst, shapes rising like lamp sparks, or soft rings.
enum HmCelebrationStyle { burst, rise, rings }

/// What is being celebrated (§5.1 lamps, §5.2 rank-ups).
enum HmCelebrationKind {
  lampLit(HmMood.cheer),
  lampGold(HmMood.fired),
  rankUp(HmMood.fired),
  mockFinished(HmMood.cheer),
  weeklyGoal(HmMood.cheer),
  referral(HmMood.wow),
  chest(HmMood.wow),
  trophy(HmMood.wink),

  /// Real learning milestones (release 2.3). Each has its own motion so wins do not all look alike.
  firstLesson(HmMood.cheer, HmCelebrationStyle.rise),
  activeDays(HmMood.wave, HmCelebrationStyle.rings),
  personalBest(HmMood.fired, HmCelebrationStyle.burst),
  hardQuestion(HmMood.wow, HmCelebrationStyle.rings),
  bonus(HmMood.wow, HmCelebrationStyle.rise);

  const HmCelebrationKind(this.mood, [this.style = HmCelebrationStyle.burst]);

  /// How the decoration moves behind the card.
  final HmCelebrationStyle style;

  /// Mey's mood for this win (plan v2 section 5 mascot table).
  final HmMood mood;
}

/// A short burst of confetti and a title card: at most 1.2 s ([HmMotion.celebration]), skippable
/// with one tap, then it closes by itself (§10.4).
///
/// Never shown in Calm Mode, Lite Mode, with the platform "reduce motion" setting, or inside
/// [HmPlain] (the Exam Hall, §10.6). Screens must still say the result in plain text.
abstract final class HmCelebration {
  /// Returns true if the overlay was shown.
  static Future<bool> show(
    BuildContext context, {
    required HmCelebrationKind kind,
    required String title,
    String? subtitle,
  }) async {
    if (!enabled(context)) return false;
    unawaited(HapticFeedback.mediumImpact());
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: const Color(0x99000000),
      transitionDuration: Duration.zero,
      pageBuilder: (context, _, _) => HmCelebrationView(
        kind: kind,
        title: title,
        subtitle: subtitle,
        onDone: () => Navigator.of(context).maybePop(),
      ),
    );
    return true;
  }

  static bool enabled(BuildContext context) =>
      !HmModes.reduceMotion(context) && !HmPlain.of(context);
}

/// The celebration content. [progress] pins the animation (for goldens); null runs it once.
class HmCelebrationView extends StatefulWidget {
  const HmCelebrationView({
    super.key,
    required this.kind,
    required this.title,
    this.subtitle,
    this.onDone,
    this.progress,
  });

  final HmCelebrationKind kind;
  final String title;
  final String? subtitle;
  final VoidCallback? onDone;
  final double? progress;

  @override
  State<HmCelebrationView> createState() => _HmCelebrationViewState();
}

class _HmCelebrationViewState extends State<HmCelebrationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: HmMotion.celebration,
  );
  bool _done = false;

  @override
  void initState() {
    super.initState();
    if (widget.progress == null) {
      unawaited(_c.forward().whenComplete(_finish));
    } else {
      _c.value = widget.progress!;
    }
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone?.call();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final accent = switch (widget.kind) {
      HmCelebrationKind.lampLit => p.flame,
      HmCelebrationKind.mockFinished ||
      HmCelebrationKind.weeklyGoal => p.success,
      HmCelebrationKind.referral => p.blue,
      HmCelebrationKind.firstLesson => p.flame,
      HmCelebrationKind.activeDays => p.success,
      HmCelebrationKind.hardQuestion => p.blue,
      _ => p.gold,
    };
    return Semantics(
      liveRegion: true,
      label: [widget.title, ?widget.subtitle].join('. '),
      button: true,
      onTap: _finish,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: Material(
          type: MaterialType.transparency,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final pop = Curves.elasticOut.transform(
                (t / 0.5).clamp(0.0, 1.0),
              );
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ConfettiPainter(
                        t,
                        [p.gold, p.primary, p.blue],
                        p.outline,
                        widget.kind.style,
                        accent,
                      ),
                    ),
                  ),
                  Center(
                    child: SingleChildScrollView(
                      child: Transform.scale(
                        scale: 0.6 + 0.4 * pop,
                        child: Container(
                          margin: const EdgeInsets.all(HmSpace.xl),
                          padding: const EdgeInsets.all(HmSpace.xl),
                          constraints: const BoxConstraints(maxWidth: 360),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(HmRadius.lg),
                            border: Border.all(
                              color: p.outline,
                              width: HmBauhaus.stroke,
                            ),
                            boxShadow: HmBauhaus.hardShadow(
                              p,
                              offset: const Offset(6, 6),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 112,
                                height: 112,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color.alphaBlend(
                                    accent.withValues(alpha: 0.22),
                                    p.surface,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: HmMey(widget.kind.mood.pic, size: 96),
                              ),
                              const SizedBox(height: HmSpace.lg),
                              Text(
                                widget.title,
                                textAlign: TextAlign.center,
                                style: text.headlineSmall,
                              ),
                              if (widget.subtitle != null) ...[
                                const SizedBox(height: HmSpace.sm),
                                Text(
                                  widget.subtitle!,
                                  textAlign: TextAlign.center,
                                  style: text.bodyLarge?.copyWith(
                                    color: p.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(
    this.t,
    this.colors,
    this.ink, [
    this.style = HmCelebrationStyle.burst,
    this.accent,
  ]);

  final double t;
  final HmCelebrationStyle style;
  final Color? accent;
  final List<Color> colors;

  /// Bauhaus confetti (BOLT-0110): circles, squares and triangles with an ink outline.
  final Color ink;

  // Fixed seed: confetti is decoration, not game randomness.
  static final _pieces = List.generate(48, (i) {
    final r = math.Random(i * 7919 + 13);
    return (
      angle: r.nextDouble() * math.pi * 2,
      speed: 0.35 + r.nextDouble() * 0.65,
      spin: r.nextDouble() * 6,
      size: 8 + r.nextDouble() * 7,
      shape: r.nextInt(3),
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    if (style == HmCelebrationStyle.rings) {
      _rings(canvas, size);
      return;
    }
    final rise = style == HmCelebrationStyle.rise;
    final c = Offset(size.width / 2, size.height * 0.42);
    final reach = size.shortestSide * 0.62;
    final fade = t < 0.75 ? 1.0 : (1 - (t - 0.75) / 0.25);
    for (var i = 0; i < _pieces.length; i++) {
      final pc = _pieces[i];
      final d = reach * pc.speed * Curves.easeOutCubic.transform(t);
      final pos = rise
          // Sparks drift up from the bottom edge, spread across the width.
          ? Offset(
              size.width * (pc.angle / (math.pi * 2)),
              size.height *
                  (1.05 - pc.speed * Curves.easeOutCubic.transform(t)),
            )
          : c +
                Offset(math.cos(pc.angle), math.sin(pc.angle)) * d +
                Offset(0, 120 * t * t);
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(
          alpha: fade.clamp(0.0, 1.0),
        );
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(pc.spin * t * math.pi);
      final h = pc.size / 2;
      final path = switch (pc.shape) {
        0 => Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: h)),
        1 =>
          Path()..addRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: pc.size,
              height: pc.size,
            ),
          ),
        _ =>
          Path()
            ..moveTo(0, -h)
            ..lineTo(h, h)
            ..lineTo(-h, h)
            ..close(),
      };
      canvas
        ..drawPath(path, paint)
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = ink.withValues(alpha: fade.clamp(0.0, 1.0)),
        );
      canvas.restore();
    }
  }

  /// Three soft rings that grow from the card and fade: calmer than confetti.
  void _rings(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.42);
    final reach = size.shortestSide * 0.7;
    for (var i = 0; i < 3; i++) {
      final local = ((t - i * 0.18) / 0.7).clamp(0.0, 1.0);
      if (local <= 0) continue;
      canvas.drawCircle(
        c,
        reach * Curves.easeOutCubic.transform(local),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - local) + 1
          ..color = (accent ?? colors.first).withValues(alpha: 1 - local),
      );
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.t != t || old.ink != ink || old.style != style;
}
