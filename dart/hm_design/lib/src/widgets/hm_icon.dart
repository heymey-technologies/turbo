import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'motion.dart';

/// The named icons of the app (release 31). Every one has an inactive and an active look.
enum HmIconName {
  like('Like', Icons.thumb_up_alt_outlined, Icons.thumb_up_alt_rounded),
  comment('Comment', Icons.mode_comment_outlined, Icons.mode_comment_rounded),
  repost('Repost', Icons.repeat_rounded, Icons.repeat_on_rounded),
  save('Save', Icons.bookmark_border_rounded, Icons.bookmark_rounded),
  share('Share', Icons.ios_share_rounded, Icons.ios_share_rounded),
  message(
    'Messages',
    Icons.chat_bubble_outline_rounded,
    Icons.chat_bubble_rounded,
  ),
  support(
    'Support',
    Icons.volunteer_activism_outlined,
    Icons.volunteer_activism_rounded,
  ),
  love('Love', Icons.favorite_border_rounded, Icons.favorite_rounded),
  insightful(
    'Insightful',
    Icons.lightbulb_outline_rounded,
    Icons.lightbulb_rounded,
  ),
  funny(
    'Funny',
    Icons.sentiment_satisfied_alt_outlined,
    Icons.sentiment_very_satisfied_rounded,
  ),
  sad(
    'Sad',
    Icons.sentiment_dissatisfied_outlined,
    Icons.sentiment_dissatisfied_rounded,
  ),
  today('Today', Icons.wb_sunny_outlined, Icons.wb_sunny_rounded),
  map('Map', Icons.map_outlined, Icons.map_rounded),
  create('Create', Icons.add_circle_outline_rounded, Icons.add_circle_rounded),
  alerts(
    'Alerts',
    Icons.notifications_none_rounded,
    Icons.notifications_rounded,
  ),
  play('Play', Icons.sports_esports_outlined, Icons.sports_esports_rounded);

  const HmIconName(this.label, this.inactive, this.active);
  final String label;
  final IconData inactive, active;

  /// The main colour of the active look.
  Color tint(HmPalette p) => switch (this) {
    like => p.primary,
    comment => p.info,
    repost => p.success,
    save => p.gold,
    share => p.blue,
    message => p.primary,
    support => p.success,
    love => p.flame,
    insightful => p.gold,
    funny => p.primary,
    sad => p.info,
    today => p.gold,
    map => p.success,
    create => p.primary,
    alerts => p.flame,
    play => p.info,
  };
}

Color _shade(Color c, double lightness) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness + lightness).clamp(0.0, 1.0)).toColor();
}

/// A glyph drawn in layers: a soft drop shadow, a body with a light-to-deep gradient, and a glossy highlight on
/// the top half. This is the 3D look of the icon set. No image is loaded.
class HmGlyph3d extends StatelessWidget {
  const HmGlyph3d({
    super.key,
    required this.icon,
    required this.color,
    this.size = 24,
    this.shadow = true,
  });

  final IconData icon;
  final Color color;
  final double size;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final rect = Rect.fromLTWH(0, 0, size, size);
    final body = ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (_) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_shade(color, 0.14), color, _shade(color, -0.12)],
        stops: const [0, 0.5, 1],
      ).createShader(rect),
      child: Icon(icon, size: size, color: const Color(0xFFFFFFFF)),
    );
    final gloss = ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (_) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x73FFFFFF), Color(0x00FFFFFF)],
        stops: [0, 0.45],
      ).createShader(rect),
      child: Icon(icon, size: size, color: const Color(0xFFFFFFFF)),
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (shadow)
            Icon(
              icon,
              size: size,
              color: _shade(color, -0.2),
              shadows: [
                Shadow(
                  color: color.withValues(alpha: 0.45),
                  blurRadius: size * 0.18,
                  offset: Offset(0, size * 0.08),
                ),
              ],
            ),
          body,
          gloss,
        ],
      ),
    );
  }
}

/// A named icon, passive. Active icons get the full 3D look and a soft glow; inactive icons are flat and calm
/// so a row of them stays quiet. It is decorative: put the label on the control that holds it.
class HmIcon extends StatelessWidget {
  const HmIcon(this.name, {super.key, this.active = false, this.size = 24});

  final HmIconName name;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    if (!active) {
      return ExcludeSemantics(
        child: Icon(name.inactive, size: size, color: p.textMuted),
      );
    }
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: name.tint(p).withValues(alpha: 0.22),
                blurRadius: size * 0.5,
              ),
            ],
          ),
          child: HmGlyph3d(icon: name.active, color: name.tint(p), size: size),
        ),
      ),
    );
  }
}

/// A short ring of sparks, drawn as t goes 0 to 1.
class _Sparks extends CustomPainter {
  _Sparks(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final c = size.center(Offset.zero);
    final paint = Paint()..color = color.withValues(alpha: 1 - t);
    final reach = size.width * (0.28 + 0.3 * Curves.easeOut.transform(t));
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + 0.3;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * reach,
        (i.isEven ? 2.6 : 1.8) * (1 - t),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Sparks old) => old.t != t || old.color != color;
}

/// A tappable named icon with an optional count: 48 dp target, spoken label, a quick pop and spark burst when it
/// turns active (150-300 ms, spring), a haptic on that win. With Calm Mode, Lite Mode, OS reduce-motion or the
/// Exam Hall it swaps state with no animation.
class HmIconButton extends StatefulWidget {
  const HmIconButton({
    super.key,
    required this.name,
    required this.onTap,
    this.active = false,
    this.count,
    this.label,
    this.burst = true,
    this.size = 22,
  });

  final HmIconName name;
  final VoidCallback? onTap;
  final bool active;

  /// Shown beside the icon when above zero.
  final int? count;

  /// Spoken label. Defaults to the icon name; the count is added.
  final String? label;

  /// Sparks on activation. Off for icons that are not a win (share, comment).
  final bool burst;
  final double size;

  static const popDuration = Duration(milliseconds: 280);

  @override
  State<HmIconButton> createState() => _HmIconButtonState();
}

class _HmIconButtonState extends State<HmIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: HmIconButton.popDuration,
  );

  @override
  void didUpdateWidget(HmIconButton old) {
    super.didUpdateWidget(old);
    if (!old.active && widget.active && !hmMotionOff(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap() {
    if (!widget.active) HapticFeedback.selectionClick();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final count = widget.count ?? 0;
    final base = widget.label ?? widget.name.label;
    final spoken = count > 0 ? '$base, $count' : base;
    final still = hmMotionOff(context);
    Widget icon = HmIcon(widget.name, active: widget.active, size: widget.size);
    if (!still) {
      icon = AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final t = _c.value;
          final scale =
              1 + 0.32 * math.sin(math.pi * Curves.easeOutBack.transform(t));
          return CustomPaint(
            foregroundPainter: widget.burst
                ? _Sparks(t, widget.name.tint(p))
                : null,
            child: Transform.scale(scale: t == 0 ? 1 : scale, child: child),
          );
        },
        child: icon,
      );
    }
    return Semantics(
      button: true,
      selected: widget.active,
      label: spoken,
      excludeSemantics: true,
      child: InkResponse(
        onTap: widget.onTap == null ? null : _tap,
        radius: 28,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: HmSpace.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                if (count > 0) ...[
                  const SizedBox(width: HmSpace.xs),
                  Text(
                    '$count',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: widget.active ? widget.name.tint(p) : p.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The group (squad) icon tile: a soft gradient rounded square with a 3D glyph. The same widget is used in the
/// picker, the list, the chat header and the squad profile, so the crop never differs.
class HmGroupTile extends StatelessWidget {
  const HmGroupTile({
    super.key,
    required this.icon,
    required this.tint,
    this.size = 44,
    this.label,
  });

  final IconData icon;
  final Color tint;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _shade(tint, 0.3).withValues(alpha: 0.45),
            tint.withValues(alpha: 0.22),
          ],
        ),
        border: Border.all(color: tint.withValues(alpha: 0.28)),
      ),
      alignment: Alignment.center,
      child: HmGlyph3d(icon: icon, color: tint, size: size * 0.56),
    );
    if (label == null) return ExcludeSemantics(child: tile);
    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: tile,
    );
  }
}
