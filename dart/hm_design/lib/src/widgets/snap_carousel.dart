import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'motion.dart';

/// A horizontal swipe where one card snaps into the middle and the neighbours peek in from the sides. Used for the Pro
/// plans and the Sparks packs.
///
/// Motion is deliberately plain: a snap takes 300 ms on an ease-out curve, there is no bounce at either end, the
/// centre card is full size and the others sit at 94 percent. A light haptic tick fires when a new card lands. With the
/// OS reduce-motion setting, Calm Mode, Lite Mode or the Exam Hall the card scale stays fixed and a jump replaces the
/// slide. Screen readers get "Plan 2 of 3" on each dot, and each dot is a 48 dp target.
class HmSnapCarousel extends StatefulWidget {
  const HmSnapCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.height,
    this.page = 0,
    this.onPageChanged,
    this.fraction = 0.84,
    this.label = 'Item',
    this.keyPrefix = 'carousel',
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double height;

  /// The page to show. When it changes from outside the carousel moves there.
  final int page;
  final ValueChanged<int>? onPageChanged;

  /// Share of the width one card takes. The rest is the peek of the neighbours.
  final double fraction;

  /// Spoken before the position, for example "Plan" gives "Plan 2 of 3".
  final String label;

  /// Prefix for the dot keys (`carousel-dot-0`), so two carousels on one screen stay distinct in tests.
  final String keyPrefix;

  @override
  State<HmSnapCarousel> createState() => _HmSnapCarouselState();
}

class _HmSnapCarouselState extends State<HmSnapCarousel> {
  late final PageController _controller;
  late int _current;

  @override
  void initState() {
    super.initState();
    _current = widget.page.clamp(0, widget.itemCount - 1);
    _controller = PageController(
      initialPage: _current,
      viewportFraction: widget.fraction,
    );
  }

  @override
  void didUpdateWidget(HmSnapCarousel old) {
    super.didUpdateWidget(old);
    if (widget.page != old.page && widget.page != _current) _go(widget.page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (index == _current || index < 0 || index >= widget.itemCount) return;
    _current = index;
    if (!_controller.hasClients) return;
    if (hmMotionOff(context)) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: HmMotion.enter,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _landed(int index) {
    if (index == _current) return;
    _current = index;
    HapticFeedback.selectionClick();
    widget.onPageChanged?.call(index);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final still = hmMotionOff(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            allowImplicitScrolling: true,
            itemCount: widget.itemCount,
            physics: const PageScrollPhysics(parent: ClampingScrollPhysics()),
            onPageChanged: _landed,
            itemBuilder: (context, i) => AnimatedBuilder(
              animation: _controller,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: HmSpace.xs),
                child: widget.itemBuilder(context, i),
              ),
              builder: (context, child) {
                if (still) return child!;
                var offset = (_current - i).abs().toDouble();
                if (_controller.hasClients &&
                    _controller.position.haveDimensions) {
                  offset = ((_controller.page ?? _current.toDouble()) - i)
                      .abs();
                }
                final scale = still ? 1.0 : 1 - 0.06 * offset.clamp(0.0, 1.0);
                return Transform.scale(scale: scale, child: child);
              },
            ),
          ),
        ),
        if (widget.itemCount > 1)
          Padding(
            padding: const EdgeInsets.only(top: HmSpace.xs),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.itemCount; i++)
                  _Dot(
                    key: Key('${widget.keyPrefix}-dot-$i'),
                    selected: i == _current,
                    label: '${widget.label} ${i + 1} of ${widget.itemCount}',
                    onTap: () {
                      _go(i);
                      widget.onPageChanged?.call(i);
                      setState(() {});
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    super.key,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: HmSizes.minTapTarget,
          height: HmSizes.minTapTarget,
          child: Center(
            child: AnimatedContainer(
              duration: HmMotion.fast,
              curve: Curves.easeOutCubic,
              width: selected ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: selected ? p.primary : p.outline,
                borderRadius: BorderRadius.circular(HmRadius.pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
