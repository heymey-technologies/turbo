import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/ports.dart' show messageOf;

import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/trophies_controller.dart';
import 'points_explainer.dart';

/// The badge art for a tier. One picture per tier, so a trophy added in the database needs no app release.
HmArtName trophyArt(String tier) => switch (tier) {
  'gold' => HmArtName.badgeGoldLamp,
  'silver' => HmArtName.badgeTenLamps,
  _ => HmArtName.badgeFirstLamp,
};

/// Trophies (r22): every trophy from the catalogue. Unlocked ones in colour with their date; locked ones faded with
/// a hint and a bar of real progress. Rewards are Points only, never anything worth money.
class TrophiesScreen extends ConsumerWidget {
  const TrophiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(trophyListProvider);
    return HmScreen(
      title: 'Trophies',
      actions: [
        TextButton(
          key: const Key('points-explainer-open'),
          onPressed: () => showPointsExplainer(context),
          child: const Text('How Points work'),
        ),
      ],
      onRefresh: () async => ref.refresh(trophyListProvider.future),
      body: list.when(
        loading: () => const HmSkeletonList(label: 'Loading trophies'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(trophyListProvider),
        ),
        data: (l) => TrophiesBody(list: l),
      ),
    );
  }
}

/// Layout only, for tests and goldens.
class TrophiesBody extends StatelessWidget {
  const TrophiesBody({super.key, required this.list});

  final TrophyListView list;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    if (list.items.isEmpty) {
      return const HmEmptyView(
        title: 'No trophies yet',
        message: 'Trophies appear here as soon as they are set up.',
      );
    }
    final unlocked = [
      for (final t in list.items)
        if (t.unlocked) t,
    ];
    final locked = [
      for (final t in list.items)
        if (!t.unlocked) t,
    ];
    return ListView(
      key: const Key('trophies-list'),
      padding: const EdgeInsets.fromLTRB(
        HmSpace.md,
        HmSpace.sm,
        HmSpace.md,
        HmSpace.xl,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            '${list.unlockedCount} of ${list.items.length} unlocked',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          'Trophies come from what you really do in the app. Some add Points. None can be bought.',
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.md),
        if (unlocked.isNotEmpty) ...[
          const _Heading('Unlocked', key: Key('trophies-unlocked')),
          for (final t in unlocked) _TrophyCard(trophy: t),
        ],
        if (locked.isNotEmpty) ...[
          const _Heading('Still to earn', key: Key('trophies-locked')),
          for (final t in locked) _TrophyCard(trophy: t),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: HmSpace.md, bottom: HmSpace.sm),
    child: Semantics(
      header: true,
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    ),
  );
}

class _TrophyCard extends StatelessWidget {
  const _TrophyCard({required this.trophy});

  final TrophyItemView trophy;

  @override
  Widget build(BuildContext context) {
    final t = trophy;
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final reward = t.rewardPoints > 0
        ? ' Reward: ${t.rewardPoints} Points.'
        : '';
    final semantics = t.unlocked
        ? '${t.title}. Unlocked. ${t.description}$reward'
        : '${t.title}. Locked. ${t.hint}'
              '${t.hasProgress ? ' ${t.current} of ${t.target}.' : ''}$reward';
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: Semantics(
        container: true,
        label: semantics,
        excludeSemantics: true,
        child: HmCard(
          key: Key('trophy-${t.code}'),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(HmSpace.sm),
                decoration: BoxDecoration(
                  color: t.unlocked
                      ? Color.alphaBlend(
                          p.gold.withValues(alpha: 0.18),
                          p.surface,
                        )
                      : p.surface2,
                  shape: BoxShape.circle,
                ),
                child: Opacity(
                  opacity: t.unlocked ? 1 : 0.35,
                  child: HmArt(trophyArt(t.tier), size: 48),
                ),
              ),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: t.unlocked ? p.text : p.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.unlocked ? t.description : t.hint,
                      style: text.bodyMedium,
                    ),
                    if (!t.unlocked && t.hasProgress) ...[
                      const SizedBox(height: HmSpace.sm),
                      HmProgressBar(
                        key: Key('trophy-progress-${t.code}'),
                        value: t.fraction,
                        semanticLabel: '${t.title} progress',
                        height: 12,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${t.current} of ${t.target}',
                        style: text.labelMedium?.copyWith(color: p.textMuted),
                      ),
                    ],
                    if (t.unlocked && t.unlockedAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          'Unlocked ${_date(t.unlockedAt!.toLocal())}',
                          style: text.labelMedium?.copyWith(color: p.textMuted),
                        ),
                      ),
                    if (t.rewardPoints > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: HmSpace.xs),
                        child: HmTag(
                          label: t.unlocked
                              ? '${t.rewardPoints} Points earned'
                              : '${t.rewardPoints} Points when unlocked',
                          dense: true,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
