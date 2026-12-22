import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'art.dart';
import 'buttons.dart';
import 'illustrations.dart';
import 'mey.dart';
import 'screen.dart';

/// A surface card (warm light, BOLT-0117): white, 20 px corners and a soft shadow. Tappable cards
/// dip slightly when pressed and are buttons for screen readers. Inside [HmPlain] (the Exam Hall)
/// the shadow goes and a thin outline takes its place.
class HmCard extends StatefulWidget {
  const HmCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(HmSpace.lg),
    this.highlighted = false,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  /// A gold edge, e.g. the top 5 exams on the eligibility result (§10.6).
  final bool highlighted;

  /// Optional fill (defaults to the theme surface).
  final Color? color;

  @override
  State<HmCard> createState() => _HmCardState();
}

class _HmCardState extends State<HmCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final plain = HmPlain.of(context);
    // Warm light (BOLT-0117): a soft rounded card that dips slightly when pressed. Highlighted
    // cards (selected options, "you" rows) get a 2 px amber edge.
    final radius = BorderRadius.circular(HmRadius.lg);
    final fill = context.tint(widget.color ?? p.surface);
    Widget card = AnimatedScale(
      duration: HmMotion.press,
      scale: _pressed ? 0.98 : 1,
      child: AnimatedContainer(
        duration: HmMotion.fast,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: radius,
          border: widget.highlighted
              ? Border.all(color: p.primary, width: 2)
              : plain
              ? Border.all(color: p.outline, width: HmBauhaus.strokeSmall)
              : null,
          boxShadow: plain ? null : HmBauhaus.hardShadow(p),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            type: MaterialType.transparency,
            child: widget.onTap == null
                ? Padding(padding: widget.padding, child: widget.child)
                : InkWell(
                    onTap: widget.onTap,
                    onHighlightChanged: (v) => setState(() => _pressed = v),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: HmSizes.minTapTarget,
                      ),
                      child: Padding(
                        padding: widget.padding,
                        child: widget.child,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
    if (widget.onTap == null && widget.semanticLabel == null) return card;
    card = Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: card,
    );
    return card;
  }
}

/// The Mey mood for an older illustration or art name, so every empty state shows Mey (plan v2 section 5).
HmMood _moodFor(HmIllustrationKind kind, HmArtName? art) => switch (art) {
  HmArtName.emptyNoAlerts => HmMood.bell,
  HmArtName.emptyNoMistakes => HmMood.cheer,
  HmArtName.emptyOffline => HmMood.oops,
  _ => switch (kind) {
    HmIllustrationKind.empty => HmMood.wave,
    HmIllustrationKind.error => HmMood.oops,
    HmIllustrationKind.soon => HmMood.sleep,
    HmIllustrationKind.welcome => HmMood.wave,
    HmIllustrationKind.shield => HmMood.wink,
    HmIllustrationKind.bell => HmMood.bell,
    HmIllustrationKind.book => HmMood.reading,
    HmIllustrationKind.chart => HmMood.think,
    HmIllustrationKind.trophy => HmMood.wow,
  },
};

/// A calm error state with one action and Mey looking sorry (kind, never mocking). [message] is
/// simple English (usually the API's message).
class HmErrorView extends StatelessWidget {
  const HmErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
    this.title,
    this.mood = HmMood.oops,
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final String? title;
  final HmMood mood;

  @override
  Widget build(BuildContext context) => HmMoodMessage(
    mood: mood,
    title: title,
    message: message,
    actionLabel: retryLabel,
    onAction: onRetry,
    liveRegion: true,
  );
}

/// A friendly "nothing here yet" state with Mey and an optional single action.
class HmEmptyView extends StatelessWidget {
  const HmEmptyView({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.kind = HmIllustrationKind.empty,
    this.art,
    this.mood,
  });

  /// Older art names still pick a matching Mey mood.
  final HmArtName? art;

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Older illustration kinds still pick a matching Mey mood.
  final HmIllustrationKind kind;

  /// Mey's mood; wins over [kind] and [art].
  final HmMood? mood;

  @override
  Widget build(BuildContext context) => HmMoodMessage(
    mood: mood ?? _moodFor(kind, art),
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
    primaryAction: true,
  );
}

/// A loading state: a spinner, then Mey thinking if it takes more than 2 seconds. Screen readers
/// hear [label].
class HmLoadingView extends StatelessWidget {
  const HmLoadingView({super.key, this.label = 'Loading'});

  final String label;

  @override
  Widget build(BuildContext context) => HmMoodLoading(label: label);
}

/// A calm placeholder for parts that arrive later (Play, Squad in Phase 1).
class HmComingSoon extends StatelessWidget {
  const HmComingSoon({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) =>
      HmMoodMessage(mood: HmMood.sleep, title: title, message: body);
}

/// A skeleton placeholder block that gently pulses (static in Calm/Lite Mode and [HmPlain]).
class HmSkeleton extends StatefulWidget {
  const HmSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = HmRadius.sm,
  });

  final double? width;
  final double height;
  final double radius;

  /// A ready-made card skeleton: a title line and three text lines.
  static Widget card({Key? key, String label = 'Loading'}) => Semantics(
    key: key,
    label: label,
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HmSkeleton(width: 160, height: 22),
          SizedBox(height: HmSpace.md),
          HmSkeleton(),
          SizedBox(height: HmSpace.sm),
          HmSkeleton(),
          SizedBox(height: HmSpace.sm),
          HmSkeleton(width: 120),
        ],
      ),
    ),
  );

  @override
  State<HmSkeleton> createState() => _HmSkeletonState();
}

class _HmSkeletonState extends State<HmSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = HmModes.reduceMotion(context) || HmPlain.of(context);
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: widget.width ?? double.infinity,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(p.surface2, p.surface3, _c.value),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}
