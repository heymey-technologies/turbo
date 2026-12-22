import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'buttons.dart';
import 'motion.dart';

/// Progressive disclosure (R22): shows the first [visible] items of a list and puts the rest behind
/// one "See all" action. The learner sees "what is next" first and can open the rest on purpose.
///
/// The toggle is a 48 dp ghost button. Expanding is instant under reduce motion, Calm Mode and Lite Mode.
class HmShowMore extends StatefulWidget {
  const HmShowMore({
    super.key,
    required this.children,
    this.visible = 3,
    this.gap = 0,
    this.moreLabel,
    this.lessLabel = 'Show less',
    this.initiallyExpanded = false,
  }) : assert(visible > 0);

  final List<Widget> children;

  /// How many items show before "See all".
  final int visible;

  /// Space between items.
  final double gap;

  /// Defaults to "See all N".
  final String? moreLabel;
  final String lessLabel;
  final bool initiallyExpanded;

  @override
  State<HmShowMore> createState() => _HmShowMoreState();
}

class _HmShowMoreState extends State<HmShowMore> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final all = widget.children;
    final hidden = all.length - widget.visible;
    final shown = _open || hidden <= 0 ? all : all.take(widget.visible);
    final calm = hmMotionOff(context);
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, w) in shown.indexed) ...[
          if (i > 0 && widget.gap > 0) SizedBox(height: widget.gap),
          w,
        ],
        if (hidden > 0)
          Align(
            alignment: Alignment.center,
            child: HmGhostButton(
              key: const Key('show-more-toggle'),
              label: _open
                  ? widget.lessLabel
                  : (widget.moreLabel ?? 'See all ${all.length}'),
              icon: _open ? Icons.expand_less : Icons.expand_more,
              onPressed: () => setState(() => _open = !_open),
            ),
          ),
      ],
    );
    if (calm) return column;
    return AnimatedSize(
      duration: HmMotion.fast,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: column,
    );
  }
}

/// A collapsed group: a titled row that opens to show [child]. For secondary tiles that should not
/// compete with the one next action on the screen.
class HmMoreSection extends StatefulWidget {
  const HmMoreSection({
    super.key,
    required this.title,
    required this.child,
    this.summary,
    this.initiallyExpanded = false,
  });

  final String title;

  /// One short line under the title while closed, e.g. "Check-in, alerts and goals".
  final String? summary;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<HmMoreSection> createState() => _HmMoreSectionState();
}

class _HmMoreSectionState extends State<HmMoreSection> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final calm = hmMotionOff(context);
    final body = _open
        ? Padding(
            padding: const EdgeInsets.only(top: HmSpace.md),
            child: widget.child,
          )
        : const SizedBox(width: double.infinity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          label: widget.title,
          child: InkWell(
            key: const Key('more-section-toggle'),
            borderRadius: BorderRadius.circular(HmRadius.md),
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: HmSpace.xs,
                  vertical: HmSpace.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExcludeSemantics(
                            child: Text(
                              widget.title,
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (widget.summary != null && !_open)
                            ExcludeSemantics(
                              child: Text(
                                widget.summary!,
                                style: text.bodyMedium?.copyWith(
                                  color: p.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      _open ? Icons.expand_less : Icons.expand_more,
                      color: p.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        calm
            ? body
            : AnimatedSize(
                duration: HmMotion.fast,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: body,
              ),
      ],
    );
  }
}
