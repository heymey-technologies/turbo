import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// The kinds of callout a lesson can carry. Each has its own tint and icon, and the label is
/// always written out, so colour is never the only signal.
enum HmCalloutTone { examTip, trap, remember, note, quote }

/// A tinted card inside reading text: "Exam tip", "Trap", "Remember", a neutral note, or a plain
/// quote. A 4 dp bar on the leading edge, the tint behind, the label with its icon on top.
/// Colours come from [HmPalette] tint pairs, which the contrast test already checks in warm
/// light, rich dark and high contrast. Static: no motion, so Calm and Lite Mode need nothing.
class HmCallout extends StatelessWidget {
  const HmCallout({
    super.key,
    required this.tone,
    this.label,
    required this.child,
  });

  final HmCalloutTone tone;

  /// Shown on top with the icon. Plain quotes have none.
  final String? label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final (Color fill, Color bar, Color ink, IconData icon) = switch (tone) {
      HmCalloutTone.examTip => (
        p.infoTint,
        p.info,
        p.onInfoTint,
        Icons.lightbulb_outline_rounded,
      ),
      HmCalloutTone.trap => (
        p.errorTint,
        p.error,
        p.onErrorTint,
        Icons.warning_amber_rounded,
      ),
      HmCalloutTone.remember => (
        p.successTint,
        p.success,
        p.onSuccessTint,
        Icons.push_pin_outlined,
      ),
      HmCalloutTone.note => (
        p.surface2,
        p.primary,
        p.text,
        Icons.info_outline_rounded,
      ),
      HmCalloutTone.quote => (
        p.surface2,
        p.textMuted,
        p.textMuted,
        Icons.format_quote_rounded,
      ),
    };
    final hasLabel = label != null && label!.trim().isNotEmpty;
    return Semantics(
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HmRadius.md),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            border: Border(
              left: BorderSide(color: bar, width: 4),
              top: _edge(p),
              right: _edge(p),
              bottom: _edge(p),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              HmSpace.lg,
              HmSpace.md,
              HmSpace.lg,
              HmSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasLabel) ...[
                  Row(
                    children: [
                      ExcludeSemantics(child: Icon(icon, size: 20, color: ink)),
                      const SizedBox(width: HmSpace.sm),
                      Expanded(
                        child: Text(
                          label!,
                          style: text.labelLarge?.copyWith(color: ink),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: HmSpace.sm),
                ],
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// High contrast tints are black, so the card needs a visible edge there.
  static BorderSide _edge(HmPalette p) => p == HmPalette.highContrast
      ? BorderSide(color: p.outline)
      : BorderSide.none;
}
