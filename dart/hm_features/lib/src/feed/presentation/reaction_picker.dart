import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/feed_models.dart';

/// The icon for each reaction (release 2.1). Shape differs per reaction, so colour is never the only signal.
IconData reactionIcon(Reaction r) => switch (r) {
  Reaction.like => Icons.thumb_up_alt_rounded,
  Reaction.support => Icons.volunteer_activism_rounded,
  Reaction.love => Icons.favorite_rounded,
  Reaction.insightful => Icons.lightbulb_rounded,
  Reaction.funny => Icons.sentiment_very_satisfied_rounded,
  Reaction.sad => Icons.sentiment_dissatisfied_rounded,
};

/// The 3D icon name for each reaction.
HmIconName reactionName(Reaction r) => switch (r) {
  Reaction.like => HmIconName.like,
  Reaction.support => HmIconName.support,
  Reaction.love => HmIconName.love,
  Reaction.insightful => HmIconName.insightful,
  Reaction.funny => HmIconName.funny,
  Reaction.sad => HmIconName.sad,
};

Color reactionColor(Reaction r, HmPalette p) => switch (r) {
  Reaction.like => p.primaryText,
  Reaction.support => p.success,
  Reaction.love => p.flame,
  Reaction.insightful => p.goldText,
  Reaction.funny => p.primaryText,
  Reaction.sad => p.info,
};

/// The reaction control on a post. Tap: like, or take back my reaction. Long-press (touch) or hover (mouse):
/// the six-reaction picker. Screen readers get a "Choose a reaction" action. Choosing my current reaction again
/// removes it.
class ReactionButton extends StatefulWidget {
  const ReactionButton({
    super.key,
    required this.mine,
    required this.total,
    required this.onReact,
  });

  final Reaction? mine;
  final int total;
  final ValueChanged<Reaction?> onReact;

  /// How long the mouse rests on the button before the picker opens, and how long it may be away before it closes.
  static const hoverOpen = Duration(milliseconds: 450);
  static const hoverClose = Duration(milliseconds: 350);

  @override
  State<ReactionButton> createState() => _ReactionButtonState();
}

class _ReactionButtonState extends State<ReactionButton> {
  final _link = LayerLink();
  final _portal = OverlayPortalController();
  final _group = Object();
  Timer? _hover;

  @override
  void dispose() {
    _hover?.cancel();
    super.dispose();
  }

  void _open() {
    _hover?.cancel();
    if (!_portal.isShowing) setState(_portal.show);
  }

  void _close() {
    _hover?.cancel();
    if (_portal.isShowing) setState(_portal.hide);
  }

  void _hoverIn() {
    _hover?.cancel();
    if (!_portal.isShowing) _hover = Timer(ReactionButton.hoverOpen, _open);
  }

  void _hoverOut() {
    _hover?.cancel();
    if (_portal.isShowing) _hover = Timer(ReactionButton.hoverClose, _close);
  }

  void _choose(Reaction r) {
    _close();
    HapticFeedback.selectionClick();
    widget.onReact(widget.mine == r ? null : r);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final mine = widget.mine;
    final label = mine == null ? 'React' : mine.label;
    return TapRegion(
      groupId: _group,
      onTapOutside: (_) => _close(),
      child: CompositedTransformTarget(
        link: _link,
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: (context) => CompositedTransformFollower(
            link: _link,
            targetAnchor: Alignment.topLeft,
            followerAnchor: Alignment.bottomLeft,
            offset: const Offset(0, -HmSpace.xs),
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: TapRegion(
                groupId: _group,
                child: MouseRegion(
                  onEnter: (_) => _hover?.cancel(),
                  onExit: (_) => _hoverOut(),
                  child: ReactionPicker(
                    selected: mine,
                    onSelect: _choose,
                    onDismiss: _close,
                  ),
                ),
              ),
            ),
          ),
          child: MouseRegion(
            onEnter: (_) => _hoverIn(),
            onExit: (_) => _hoverOut(),
            child: Semantics(
              button: true,
              label: mine == null
                  ? 'React, ${widget.total} reactions'
                  : 'Your reaction: ${mine.label}. ${widget.total} reactions',
              hint: mine == null
                  ? 'Double tap to like'
                  : 'Double tap to remove',
              onLongPressHint: 'choose a reaction',
              customSemanticsActions: {
                const CustomSemanticsAction(label: 'Choose a reaction'): _open,
              },
              excludeSemantics: true,
              child: InkWell(
                key: const Key('reaction-button'),
                borderRadius: BorderRadius.circular(HmRadius.pill),
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onReact(mine == null ? Reaction.like : null);
                },
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  _open();
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 44,
                    minWidth: 56,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: HmSpace.sm),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ReactionGlyph(mine: mine),
                        const SizedBox(width: HmSpace.xs),
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: mine == null
                                    ? null
                                    : reactionColor(mine, p),
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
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

/// The row of six reactions. Each has a tooltip and a spoken label; the current one is marked selected.
class ReactionPicker extends StatelessWidget {
  const ReactionPicker({
    super.key,
    required this.selected,
    required this.onSelect,
    this.onDismiss,
  });

  final Reaction? selected;
  final ValueChanged<Reaction> onSelect;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final still = HmModes.reduceMotion(context);
    final picker = Material(
      key: const Key('reaction-picker'),
      color: p.surface,
      elevation: 6,
      shadowColor: const Color(0x33000000),
      shape: StadiumBorder(side: BorderSide(color: p.outline)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HmSpace.xs,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in Reaction.values)
              Semantics(
                selected: r == selected,
                button: true,
                label: r == selected ? '${r.label}, your reaction' : r.label,
                excludeSemantics: true,
                child: Tooltip(
                  message: r.label,
                  child: InkResponse(
                    key: Key('reaction-${r.wire}'),
                    radius: 26,
                    onTap: () => onSelect(r),
                    child: AnimatedContainer(
                      duration: still ? Duration.zero : HmMotion.fast,
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: r == selected ? p.surface2 : null,
                      ),
                      child: Center(
                        child: HmGlyph3d(
                          icon: reactionName(r).active,
                          color: reactionName(r).tint(p),
                          size: r == selected ? 30 : 26,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final keyed = Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              onDismiss?.call();
              return null;
            },
          ),
        },
        child: FocusScope(autofocus: true, child: picker),
      ),
    );
    // Fits the screen at 200% text and on narrow phones (icons scale down instead of overflowing).
    final fitted = FittedBox(fit: BoxFit.scaleDown, child: keyed);
    if (still) return fitted;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: ((v - 0.85) / 0.15).clamp(0, 1),
        child: Transform.scale(
          scale: v,
          alignment: Alignment.bottomLeft,
          child: child,
        ),
      ),
      child: fitted,
    );
  }
}

/// The small summary under a post: the top reaction icons and the total. Tapping it is not needed: counts by type
/// are read aloud.
class ReactionSummary extends StatelessWidget {
  const ReactionSummary({super.key, required this.post});

  final PostView post;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final top = post.topReactions;
    if (post.likeCount <= 0 || top.isEmpty) return const SizedBox.shrink();
    final spoken = [
      for (final r in top) '${post.reactions[r]} ${r.label}',
    ].join(', ');
    return Semantics(
      label: 'Reactions: $spoken',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final r in top.take(3))
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: HmGlyph3d(
                icon: reactionName(r).active,
                color: reactionName(r).tint(p),
                size: 16,
                shadow: false,
              ),
            ),
          const SizedBox(width: HmSpace.xs),
          Text(
            '${post.likeCount}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.textMuted),
          ),
        ],
      ),
    );
  }
}

/// The icon inside the reaction button: the plain like outline, or the 3D icon of my reaction. It pops when a
/// reaction is first chosen.
class _ReactionGlyph extends StatelessWidget {
  const _ReactionGlyph({required this.mine});

  final Reaction? mine;

  @override
  Widget build(BuildContext context) {
    final r = mine;
    return HmPop(
      trigger: r,
      playOnFirstBuild: false,
      haptic: false,
      child: HmIcon(
        r == null ? HmIconName.like : reactionName(r),
        active: r != null,
      ),
    );
  }
}
