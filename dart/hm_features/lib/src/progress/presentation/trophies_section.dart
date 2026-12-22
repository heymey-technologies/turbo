import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../application/progress_controller.dart';

/// Every trophy the server can award, in shelf order, with its badge art and how to earn it.
/// Titles match the server's `TROPHIES` table; an earned trophy shows the server's own title.
const trophyShelf = <({String code, String title, String how, HmArtName art})>[
  (
    code: 'first_lamp',
    title: 'First lamp lit',
    how: 'Pass a Lit check',
    art: HmArtName.badgeFirstLamp,
  ),
  (
    code: 'first_gold',
    title: 'First Gold',
    how: 'Earn Gold on a lamp',
    art: HmArtName.badgeGoldLamp,
  ),
  (
    code: 'subject_lit',
    title: 'A whole subject lit',
    how: 'Light every lamp of a subject',
    art: HmArtName.badgeTenLamps,
  ),
  (
    code: 'first_mock',
    title: 'First mock finished',
    how: 'Finish an Exam Hall mock',
    art: HmArtName.badgeMockDone,
  ),
  (
    code: 'five_study_days',
    title: 'Five study days',
    how: 'Study on any five days',
    art: HmArtName.badgeWeekPlan,
  ),
  (
    code: 'expo_challenge',
    title: 'Expo Challenge finished',
    how: 'Finish the Expo Challenge',
    art: HmArtName.badgeLevelUp,
  ),
  (
    code: 'first_referral',
    title: 'First friend invited',
    how: 'Invite a friend who studies',
    art: HmArtName.badgeLevelUp,
  ),
];

/// Profile: the trophy shelf (plan v2 section 5). Earned badges in full colour, the rest faded with
/// how to earn them. Badges only: they carry nothing worth money.
class TrophiesSection extends ConsumerWidget {
  const TrophiesSection({super.key, this.onOpenLeaderboard});

  final VoidCallback? onOpenLeaderboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = ref.watch(myProgressProvider).value;
    if (p == null) return const SizedBox.shrink();
    final earned = {for (final t in p.trophies) t.code: t};
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.lg),
      child: HmCard(
        child: Column(
          key: const Key('profile-trophies'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Trophies', style: text.titleLarge),
                  ),
                ),
                Text(
                  '${earned.length} of ${trophyShelf.length}',
                  style: text.labelLarge?.copyWith(color: context.hm.textMuted),
                ),
              ],
            ),
            if (p.trophies.isEmpty) ...[
              const SizedBox(height: HmSpace.sm),
              Text(
                'Light your first lamp to earn your first trophy.',
                style: text.bodyMedium,
              ),
            ],
            const SizedBox(height: HmSpace.md),
            LayoutBuilder(
              builder: (context, box) {
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                final perRow = box.maxWidth < 300 || scale > 1.4 ? 2 : 3;
                final w = (box.maxWidth - HmSpace.md * (perRow - 1)) / perRow;
                return Wrap(
                  spacing: HmSpace.md,
                  runSpacing: HmSpace.md,
                  children: [
                    for (final t in trophyShelf)
                      SizedBox(
                        width: w,
                        child: _Badge(
                          key: Key('trophy-${t.code}'),
                          art: t.art,
                          title: earned[t.code]?.title ?? t.title,
                          how: t.how,
                          earned: earned.containsKey(t.code),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (onOpenLeaderboard != null)
              ListTile(
                key: const Key('profile-open-leaderboard'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.leaderboard_outlined),
                title: const Text('Weekly leaderboard'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenLeaderboard,
              ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    super.key,
    required this.art,
    required this.title,
    required this.how,
    required this.earned,
  });

  final HmArtName art;
  final String title;
  final String how;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: earned ? '$title. Earned.' : '$title. Not earned yet. $how.',
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(HmSpace.sm),
            decoration: BoxDecoration(
              color: earned
                  ? Color.alphaBlend(p.gold.withValues(alpha: 0.18), p.surface)
                  : p.surface2,
              shape: BoxShape.circle,
            ),
            child: Opacity(
              opacity: earned ? 1 : 0.35,
              child: HmArt(art, size: 52),
            ),
          ),
          const SizedBox(height: HmSpace.xs),
          Text(
            title,
            textAlign: TextAlign.center,
            style: text.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: earned ? p.text : p.textMuted,
            ),
          ),
          if (!earned)
            Text(
              how,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
        ],
      ),
    );
  }
}
