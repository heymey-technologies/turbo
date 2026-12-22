import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Raster art cut from the approved mock-ups in design/ui/ by tools/design/crop-ui.mjs (BOLT-0117).
/// Rerun that script to regenerate; never edit the PNGs by hand.
enum HmPic {
  meySplash('mey_splash'),
  meyHoldLamp('mey_hold_lamp'),
  meyPeek('mey9_wave'),
  meyThink('mey9_think'),
  meyReading('mey_reading'),
  meyThumbs('mey9_wink'),
  meySleepy('mey9_sleep'),
  meyPencil('mey_pencil'),
  meyPuzzled('mey9_worried'),
  meySmall('mey9_wave'),
  meyCheer('mey9_cheer'),
  meyCalendar('mey_calendar'),
  meyProud('mey9_fired'),
  meyCelebrate('mey9_wow'),
  meyWink('mey9_wink'),
  chest('chest'),
  envelope('envelope'),
  lampLit('lamp_lit'),
  lampGold('lamp_gold'),
  lampDim('lamp_dim'),
  lampLocked('lamp_locked'),
  lampFading('lamp_fading'),
  story1('story_1'),
  icGroup4('ic_group4'),
  icGroup2('ic_group2'),
  icGroup1('ic_group1'),
  icPolity('ic_polity'),
  icHistory('ic_history'),
  icGeography('ic_geography'),
  icEconomy('ic_economy'),
  icAptitude('ic_aptitude'),
  icTamil('ic_tamil'),
  icGavel('ic_gavel'),
  icPencilMath('ic_pencil_math'),
  icDuel('ic_duel'),
  icShield('ic_shield'),
  coin('coin'),
  meyDuel('mey9_fired'),
  expoStall('expo_stall'),
  meyHandsUp('mey9_cheer'),
  meySticker('mey_sticker'),
  meyBell('mey_bell'),
  meySleep('mey9_sleep'),
  icDiya('ic_diya'),
  icTrophy('ic_trophy'),
  icShieldCheck('ic_shield_check'),
  icTrophyGold('ic_trophy_gold'),
  meySquad('mey_squad'),
  deskHero('desk_hero'),
  logo('logo'),
  meyWave('mey9_wave'),
  meyOops('mey9_oops'),
  meyWorried('mey9_worried'),
  meyWow('mey9_wow'),
  meyFired('mey9_fired');

  const HmPic(this.file);
  final String file;

  String get asset => 'packages/hm_design/assets/img/$file.png';
}

/// A decorative picture from [HmPic]. Hidden from screen readers unless [semanticLabel] is given.
class HmPicture extends StatelessWidget {
  const HmPicture(
    this.pic, {
    super.key,
    this.width,
    this.height,
    this.semanticLabel,
    this.fit = BoxFit.contain,
  });

  final HmPic pic;
  final double? width;
  final double? height;
  final String? semanticLabel;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      pic.asset,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => SizedBox(width: width, height: height),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: img)
        : Semantics(image: true, label: semanticLabel, child: img);
  }
}

/// Mey, the lamp mascot, in one of its poses. It hovers gently (a 6 px bob every 2.4 s, four times) unless
/// motion is reduced (platform setting, Calm Mode or Lite Mode), and pops in on first build.
/// Mey, the HeyMey mascot, standing still. Mey never moves on its own: motion is kept for the Study Map
/// and Play, where it means something. On wide screens Mey grows a little so it does not look shrunk.
class HmMey extends StatelessWidget {
  const HmMey(this.pose, {super.key, this.size = 120, this.float = false});

  final HmPic pose;

  /// The picture's height in logical pixels on a phone.
  final double size;

  /// Kept for older callers; ignored.
  final bool float;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final scale = (w / 420).clamp(1.0, 1.35);
    return HmPicture(pose, height: size * scale);
  }
}

/// The soft tints used for bento tiles in the mock-ups.
extension HmTintContext on BuildContext {
  /// A pale [HmTint] as it should be painted in this theme: itself in light, a deep shade of the same hue in
  /// dark, so the theme's light text stays readable on it. Any other colour is returned unchanged.
  Color tint(Color c) {
    final p = hm;
    if (p.brightness == Brightness.light || !HmTint.all.contains(c)) return c;
    return Color.alphaBlend(c.withValues(alpha: 0.14), p.surface2);
  }
}

abstract final class HmTint {
  static final all = {amber, mint, coral, sky, cream};

  static const amber = Color(0xFFFFEFD5);
  static const mint = Color(0xFFE3F6EC);
  static const coral = Color(0xFFFCD9D2);
  static const sky = Color(0xFFE1EDFB);
  static const cream = Color(0xFFF3EEE5);
}

/// Mey speaking (BOLT-0121): Mey beside a speech bubble whose words type in, like a companion talking you
/// through a step. Screen readers get the whole line at once; under reduce motion the text appears whole.
class HmMeySays extends StatefulWidget {
  const HmMeySays({
    super.key,
    required this.text,
    this.pose = HmPic.meyWave,
    this.eyebrow,
    this.size = 96,
    this.trailing,
  });

  final String text;
  final HmPic pose;

  /// A small line above the words, such as a story scene's name.
  final String? eyebrow;
  final double size;

  /// Something under the words, such as a "Skip story" link.
  final Widget? trailing;

  @override
  State<HmMeySays> createState() => _HmMeySaysState();
}

class _HmMeySaysState extends State<HmMeySays>
    with SingleTickerProviderStateMixin {
  late final AnimationController _type = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(HmMeySays old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _start();
  }

  void _start() {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _type.value = 1;
      return;
    }
    _type
      ..duration = Duration(
        milliseconds: (widget.text.length * 18).clamp(300, 1400),
      )
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _type.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = Theme.of(context).colorScheme.onSurface;
    final pal = context.hm;
    // Dark mode: the bubble takes a raised dark surface so the light text stays readable on it.
    final dark = pal.brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        HmMey(widget.pose, size: widget.size),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            label: widget.text,
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _BubblePainter(
                  fill: dark ? pal.surface2 : Colors.white,
                  edge: dark ? pal.outline : const Color(0xFFF1D9AE),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.eyebrow != null)
                        Text(
                          widget.eyebrow!,
                          style: text.labelMedium?.copyWith(
                            color: pal.primaryText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      AnimatedBuilder(
                        animation: _type,
                        builder: (context, _) {
                          final n = (widget.text.length * _type.value).round();
                          // The full text keeps the bubble's size; the untyped part is invisible.
                          return Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: widget.text.substring(0, n)),
                                TextSpan(
                                  text: widget.text.substring(n),
                                  style: const TextStyle(
                                    color: Colors.transparent,
                                  ),
                                ),
                              ],
                            ),
                            style: text.bodyLarge?.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          );
                        },
                      ),
                      if (widget.trailing != null) widget.trailing!,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A rounded bubble with a small tail pointing left, towards Mey.
class _BubblePainter extends CustomPainter {
  _BubblePainter({required this.fill, required this.edge});

  final Color fill;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    const tail = 10.0;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(tail, 0, size.width - tail, size.height),
      const Radius.circular(20),
    );
    final path = Path()
      ..addRRect(body)
      ..moveTo(tail, size.height - 34)
      ..lineTo(0, size.height - 18)
      ..lineTo(tail, size.height - 20)
      ..close();
    canvas
      ..drawShadow(path, const Color(0x335A4020), 6, false)
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = edge,
      );
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.fill != fill || old.edge != edge;
}
