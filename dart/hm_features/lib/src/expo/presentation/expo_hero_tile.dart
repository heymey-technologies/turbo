import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/expo_controller.dart';
import '../domain/expo_models.dart';
import 'expo_checklist_screen.dart';

/// The Today tile for the Expo Challenge (BOLT-0111, design/ui/22): the stall picture, the title and a Start pill.
/// With [progress] it shows the sticker checklist's progress too (D-2026-11-30-10).
class ExpoHeroTile extends StatelessWidget {
  const ExpoHeroTile({super.key, required this.onOpen, this.progress});

  final VoidCallback onOpen;

  /// The checklist so far, when the server has answered.
  final ExpoChecklist? progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final steps = progress?.stepsDone ?? 0;
    final passed = progress?.challengeDone ?? false;
    final cta = passed ? 'Post about it' : 'Start the challenge';
    return Semantics(
      button: true,
      label: 'Expo Challenge sticker checklist: $steps of 2 steps done. $cta',
      child: ExcludeSemantics(
        child: HmCard(
          key: const Key('today-expo-hero'),
          color: context.tint(HmTint.mint),
          onTap: onOpen,
          padding: const EdgeInsets.symmetric(
            horizontal: HmSpace.md,
            vertical: HmSpace.sm,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(HmRadius.sm),
                child: const HmPicture(
                  HmPic.expoStall,
                  width: 56,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expo Challenge',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: HmSpace.xxs),
                    _StepBars(done: steps),
                  ],
                ),
              ),
              const SizedBox(width: HmSpace.sm),
              Text(
                passed ? 'Post' : 'Start',
                style: text.labelLarge?.copyWith(
                  color: p.primaryText,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.primaryText),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two short bars: the checklist's progress (2 steps).
class _StepBars extends StatelessWidget {
  const _StepBars({required this.done});

  final int done;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      key: const Key('expo-tile-progress'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(width: HmSpace.xs),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            width: 28,
            height: 6,
            decoration: BoxDecoration(
              color: i < done ? cs.primary : cs.outlineVariant,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
        const SizedBox(width: HmSpace.sm),
        Flexible(
          child: Text(
            '$done of 2 done',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ],
    );
  }
}

/// Today's Expo slot. Until the sticker code is earned: the checklist tile (Start, then "Post about it"). After it
/// (a code exists): the challenge is never offered again; the slot invites friends instead.
class ExpoEntryTile extends ConsumerWidget {
  const ExpoEntryTile({
    super.key,
    required this.onOpen,
    this.onInvite,
    this.onOpenChecklist,
  });

  /// Opens the challenge.
  final VoidCallback onOpen;

  /// Opens the checklist once the challenge is passed. When null the tile pushes [ExpoChecklistScreen].
  final VoidCallback? onOpenChecklist;

  /// Opens the Invite screen (plan v2 Phase 4). Without it the tile shares a plain link.
  final VoidCallback? onInvite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(expoChecklistProvider).value;
    final done =
        list?.stickerCode != null ||
        ref.watch(stickerCodeProvider).value?.code != null;
    if (!done) {
      final passed = list?.challengeDone ?? false;
      return ExpoHeroTile(
        progress: list,
        onOpen: !passed
            ? onOpen
            : onOpenChecklist ??
                  () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ExpoChecklistScreen(),
                    ),
                  ),
      );
    }
    return InviteFriendsTile(
      onShare:
          onInvite ??
          () => ref
              .read(shareServiceProvider)
              .shareText(
                'I am preparing for my exam on HeyMey: study map, daily practice '
                'and mock tests. Try it free: https://heymey.app/try?src=invite',
              ),
    );
  }
}

/// Shown once the Expo Challenge is done: Mey with a share button.
class InviteFriendsTile extends StatelessWidget {
  const InviteFriendsTile({super.key, required this.onShare});

  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HmCard(
      key: const Key('today-invite'),
      color: context.tint(HmTint.sky),
      onTap: onShare,
      child: Row(
        children: [
          const HmMey(HmPic.meySquad, size: 84),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Expo Challenge done',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  'Studying is easier with mates. Invite friends who are '
                  'preparing too.',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: HmSpace.sm),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.share_rounded,
                      size: 18,
                      color: context.hm.primaryText,
                    ),
                    const SizedBox(width: HmSpace.xs),
                    Text(
                      'Invite friends',
                      style: text.labelLarge?.copyWith(
                        color: context.hm.primaryText,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
