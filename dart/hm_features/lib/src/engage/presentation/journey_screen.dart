import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../progress/application/progress_controller.dart';
import '../../study_map/application/study_providers.dart';
import '../../study_map/domain/study_map_view.dart';
import '../application/engage_providers.dart';
import '../domain/engage_rules.dart';

/// Everything this learner has built up, in one place (release 2.3, engagement step 5, "piggy bank"):
/// lamps lit by level, level and XP, trophies with the day each was earned, the days they studied, and their
/// collections (saved posts, questions to revisit, weekly reports). All of it is their own real data.
class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({
    super.key,
    this.onOpenMap,
    this.onOpenTrophies,
    this.onOpenSaved,
    this.onOpenMistakes,
    this.onOpenReports,
  });

  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenTrophies;
  final VoidCallback? onOpenSaved;
  final VoidCallback? onOpenMistakes;
  final VoidCallback? onOpenReports;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ref.watch(mainExamCodeProvider);
    final code = exam.value;
    final map = code == null ? null : ref.watch(studyMapProvider(code));
    final progress = ref.watch(myProgressProvider);
    final memory = ref.watch(engageMemoryProvider);
    final loading =
        progress.isLoading && !progress.hasValue ||
        exam.isLoading && !exam.hasValue;
    final failed = progress.hasError && !progress.hasValue;
    return HmScreen(
      title: 'My journey',
      onRefresh: () async {
        ref.invalidate(myProgressProvider);
        if (code != null) ref.invalidate(studyMapProvider(code));
      },
      body: loading
          ? const HmSkeletonList(count: 3, label: 'Loading your journey')
          : failed
          ? HmErrorView(
              message: messageOf(progress.error!),
              onRetry: () => ref.invalidate(myProgressProvider),
            )
          : JourneyBody(
              data: JourneyData(
                now: ref.read(clockProvider)(),
                levels: map?.value == null ? null : levelsOf(map!.value!),
                gold: map?.value == null ? 0 : goldOf(map!.value!),
                level: progress.value?.level,
                xp: progress.value?.xp,
                trophies: [
                  for (final t
                      in progress.value?.trophies ?? const <TrophyView>[])
                    (title: t.title, at: t.earnedAt),
                ]..sort((a, b) => b.at.compareTo(a.at)),
                activeDays: memory.value?.activeDays ?? const [],
                noExam: exam.hasValue && code == null,
              ),
              onOpenMap: onOpenMap,
              onOpenTrophies: onOpenTrophies,
              onOpenSaved: onOpenSaved,
              onOpenMistakes: onOpenMistakes,
              onOpenReports: onOpenReports,
            ),
    );
  }
}

/// Lit and total lamps per level, in study order.
List<LevelProgress> levelsOf(StudyMapView map) {
  final lit = <String, int>{};
  final total = <String, int>{};
  for (final s in map.subjects) {
    for (final t in s.topics) {
      total[t.level] = (total[t.level] ?? 0) + 1;
      if (t.lamp.lit) lit[t.level] = (lit[t.level] ?? 0) + 1;
    }
  }
  final keys = total.keys.toList()
    ..sort((a, b) => levelRank(a).compareTo(levelRank(b)));
  return [for (final k in keys) LevelProgress(k, lit[k] ?? 0, total[k]!)];
}

int goldOf(StudyMapView map) => map.subjects.fold(
  0,
  (n, s) => n + s.topics.where((t) => t.lamp.gold).length,
);

/// What the journey shows. Null fields are not known (yet) and are left out, never filled in.
class JourneyData {
  const JourneyData({
    required this.now,
    this.levels,
    this.gold = 0,
    this.level,
    this.xp,
    this.trophies = const [],
    this.activeDays = const [],
    this.noExam = false,
  });

  final DateTime now;
  final List<LevelProgress>? levels;
  final int gold;
  final int? level;
  final int? xp;
  final List<({String title, DateTime at})> trophies;
  final List<String> activeDays;
  final bool noExam;

  int get lit => levels?.fold<int>(0, (n, l) => n + l.lit) ?? 0;
  int get total => levels?.fold<int>(0, (n, l) => n + l.total) ?? 0;
}

/// Layout only, for tests and goldens.
class JourneyBody extends StatelessWidget {
  const JourneyBody({
    super.key,
    required this.data,
    this.onOpenMap,
    this.onOpenTrophies,
    this.onOpenSaved,
    this.onOpenMistakes,
    this.onOpenReports,
  });

  final JourneyData data;
  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenTrophies;
  final VoidCallback? onOpenSaved;
  final VoidCallback? onOpenMistakes;
  final VoidCallback? onOpenReports;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final d = data;
    var n = 0;
    Widget enter(Widget w) => HmEnter(index: n++, child: w);
    const gap = SizedBox(height: HmSpace.lg);
    final days = d.activeDays.length;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          key: const Key('journey'),
          padding: const EdgeInsets.fromLTRB(
            HmSpace.lg,
            HmSpace.lg,
            HmSpace.lg,
            HmSpace.xxl,
          ),
          children: [
            enter(_lampsHero(context)),
            gap,
            enter(
              HmBentoGrid(
                children: [
                  HmBentoTile(
                    key: const Key('journey-level'),
                    eyebrow: 'Level',
                    child: d.level == null
                        ? Text('Not loaded yet', style: text.bodyMedium)
                        : HmStat(
                            value: '${d.level}',
                            label: d.xp == null ? 'level' : '${d.xp} XP',
                          ),
                  ),
                  HmBentoTile(
                    key: const Key('journey-trophies'),
                    eyebrow: 'Trophies',
                    onTap: onOpenTrophies,
                    semanticLabel: onOpenTrophies == null
                        ? null
                        : 'Open trophies. ${d.trophies.length} earned',
                    child: HmStat(
                      value: '${d.trophies.length}',
                      label: 'earned',
                    ),
                  ),
                ],
              ),
            ),
            gap,
            enter(
              HmCard(
                key: const Key('journey-days'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Days you studied', style: text.titleMedium),
                    const SizedBox(height: HmSpace.xs),
                    Text(
                      days == 0
                          ? 'Finish a lesson, check or practice set and the day shows here.'
                          : days == 1
                          ? '1 day so far, counted on this phone. Missed days never reset anything.'
                          : '$days days so far, counted on this phone. Missed days never reset anything.',
                      style: text.bodyMedium?.copyWith(color: p.textMuted),
                    ),
                    const SizedBox(height: HmSpace.md),
                    StudyDaysGrid(days: d.activeDays.toSet(), now: d.now),
                  ],
                ),
              ),
            ),
            gap,
            enter(_history(context)),
            gap,
            enter(
              HmCard(
                key: const Key('journey-collections'),
                padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        HmSpace.lg,
                        HmSpace.sm,
                        HmSpace.lg,
                        HmSpace.xs,
                      ),
                      child: Text('Your collections', style: text.titleMedium),
                    ),
                    if (onOpenSaved != null)
                      _Link(
                        key: const Key('journey-saved'),
                        icon: Icons.bookmark_outline_rounded,
                        title: 'Saved posts',
                        line: 'Posts you kept for later',
                        onTap: onOpenSaved!,
                      ),
                    if (onOpenMistakes != null)
                      _Link(
                        key: const Key('journey-mistakes'),
                        icon: Icons.replay_rounded,
                        title: 'Questions to revisit',
                        line: 'Every question you got wrong, with its answer',
                        onTap: onOpenMistakes!,
                      ),
                    if (onOpenReports != null)
                      _Link(
                        key: const Key('journey-reports'),
                        icon: Icons.insights_rounded,
                        title: 'Sunday reports',
                        line: 'Your week in numbers',
                        onTap: onOpenReports!,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lampsHero(BuildContext context) {
    final d = data;
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    if (d.noExam) {
      return HmBentoHero(
        key: const Key('journey-lamps'),
        eyebrow: 'Lamps',
        title: 'Pick your exam to start',
        message: 'Your Study Map and its lamps follow the exam you choose.',
        pic: HmPic.meyThink,
        actionLabel: onOpenMap == null ? null : 'Open Study Map',
        onAction: onOpenMap,
      );
    }
    final levels = d.levels;
    return HmBentoHero(
      key: const Key('journey-lamps'),
      eyebrow: 'Lamps lit',
      title: levels == null
          ? 'Your Study Map'
          : '${d.lit} of ${d.total} lamps lit',
      message: levels == null
          ? 'The map could not load. Pull down to try again.'
          : d.gold > 0
          ? (d.gold == 1
                ? '1 of them shines Gold.'
                : '${d.gold} of them shine Gold.')
          : d.lit == 0
          ? 'Your first lamp lights when you pass its check.'
          : null,
      pic: d.lit == 0 ? HmPic.meyHoldLamp : HmPic.lampLit,
      footer: levels == null || levels.isEmpty
          ? null
          : Column(
              children: [
                for (final l in levels)
                  Padding(
                    padding: const EdgeInsets.only(bottom: HmSpace.sm),
                    child: Semantics(
                      label:
                          '${topicLevels[l.level] ?? l.level}: ${l.lit} of ${l.total} lit',
                      excludeSemantics: true,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 112,
                            child: Text(
                              topicLevels[l.level] ?? l.level,
                              style: text.labelLarge,
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                HmRadius.pill,
                              ),
                              child: LinearProgressIndicator(
                                value: l.total == 0 ? 0 : l.lit / l.total,
                                minHeight: 8,
                                backgroundColor: p.surface2,
                                color: p.flame,
                              ),
                            ),
                          ),
                          const SizedBox(width: HmSpace.sm),
                          Text(
                            '${l.lit}/${l.total}',
                            style: text.labelLarge?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
      actionLabel: onOpenMap == null ? null : 'Open Study Map',
      onAction: onOpenMap,
    );
  }

  Widget _history(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final items = data.trophies.take(6).toList();
    return HmCard(
      key: const Key('journey-history'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Milestones', style: text.titleMedium),
          const SizedBox(height: HmSpace.sm),
          if (items.isEmpty)
            Text(
              'Trophies you earn show here with the day you earned them.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            )
          else
            for (final t in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: HmSpace.xs),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events_rounded, color: p.gold),
                    const SizedBox(width: HmSpace.md),
                    Expanded(child: Text(t.title, style: text.bodyLarge)),
                    Text(
                      shortDate(t.at),
                      style: text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
          if (data.trophies.length > items.length && onOpenTrophies != null)
            TextButton(
              onPressed: onOpenTrophies,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text('See all ${data.trophies.length}'),
            ),
        ],
      ),
    );
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "3 Dec" in India time.
String shortDate(DateTime at) {
  final ist = at.toUtc().add(const Duration(hours: 5, minutes: 30));
  return '${ist.day} ${_months[ist.month - 1]}';
}

/// The last 12 weeks as small squares, one per day; a filled square is a day with finished study.
class StudyDaysGrid extends StatelessWidget {
  const StudyDaysGrid({super.key, required this.days, required this.now});

  final Set<String> days;
  final DateTime now;

  static const weeks = 12;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final today = DateTime.parse(istDayKey(now));
    // Columns are weeks (oldest left), rows are Monday to Sunday.
    final start = today.subtract(
      Duration(days: (weeks - 1) * 7 + (today.weekday - 1)),
    );
    final studied = [
      for (var i = 0; i < weeks * 7; i++)
        days.contains(_key(start.add(Duration(days: i)))),
    ];
    final count = studied.where((s) => s).length;
    return Semantics(
      label: '$count days studied in the last $weeks weeks',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final cell = ((box.maxWidth - (weeks - 1) * 4) / weeks).clamp(
            8.0,
            18.0,
          );
          return Row(
            children: [
              for (var w = 0; w < weeks; w++) ...[
                if (w > 0) const SizedBox(width: 4),
                Column(
                  children: [
                    for (var d = 0; d < 7; d++) ...[
                      if (d > 0) const SizedBox(height: 4),
                      Container(
                        width: cell,
                        height: cell,
                        decoration: BoxDecoration(
                          color:
                              start
                                  .add(Duration(days: w * 7 + d))
                                  .isAfter(today)
                              ? Colors.transparent
                              : studied[w * 7 + d]
                              ? p.flame
                              : p.surface2,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

String _key(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class _Link extends StatelessWidget {
  const _Link({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    leading: Icon(icon, color: context.hm.primary),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(line),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
