// Study statistics (Phase 5, route /stats): a bento of this week's hours against the goal (hero), daily bars,
// a month heatmap, subjects, best time of day, practice accuracy, mock scores and lamps. Plain Flutter painting.
// Every tile loads on its own, so one slow source never hides the rest.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../growth/growth.dart';
import '../study_map/application/study_providers.dart';
import 'study_stats_data.dart';

final focusTimeStatsProvider = FutureProvider.autoDispose<FocusTimeStats>((
  ref,
) async {
  final api = ref.watch(hmApiProvider);
  final r = await Future.wait([
    api.focusStats('week'),
    api.focusStats('month'),
  ]);
  return FocusTimeStats.fromJson(r[0], r[1]);
});

final practiceTrendStatsProvider =
    FutureProvider.autoDispose<PracticeTrendStats>(
      (ref) async => PracticeTrendStats.fromJson(
        await ref.watch(hmApiProvider).getPracticeTrend(),
      ),
    );

final mockTrendStatsProvider = FutureProvider.autoDispose<MockTrendStats>(
  (ref) async => MockTrendStats.fromJson(
    await ref.watch(hmApiProvider).listMyMockAttempts(),
  ),
);

/// Null when no exam is picked yet.
final lampCountsProvider = FutureProvider.autoDispose<LampCounts?>((ref) async {
  final code = await ref.watch(mainExamCodeProvider.future);
  if (code == null) return null;
  final map = await ref.watch(studyMapProvider(code).future);
  var lit = 0;
  var gold = 0;
  for (final s in map.subjects) {
    for (final t in s.topics) {
      if (t.lamp.gold) {
        gold++;
        lit++;
      } else if (t.lamp.lit) {
        lit++;
      }
    }
  }
  return LampCounts(lit: lit, gold: gold, total: map.totalTopics);
});

class StudyStatsScreen extends ConsumerWidget {
  const StudyStatsScreen({super.key, this.onStartFocus, this.onPractice});

  final VoidCallback? onStartFocus;
  final VoidCallback? onPractice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HmScreen(
      title: 'My study stats',
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(focusTimeStatsProvider)
            ..invalidate(practiceTrendStatsProvider)
            ..invalidate(mockTrendStatsProvider)
            ..invalidate(lampCountsProvider);
        },
        child: StudyStatsBody(
          focus: ref.watch(focusTimeStatsProvider),
          practice: ref.watch(practiceTrendStatsProvider),
          mocks: ref.watch(mockTrendStatsProvider),
          lamps: ref.watch(lampCountsProvider),
          onRetry: () => ref
            ..invalidate(focusTimeStatsProvider)
            ..invalidate(practiceTrendStatsProvider)
            ..invalidate(mockTrendStatsProvider)
            ..invalidate(lampCountsProvider),
          onStartFocus: onStartFocus,
          onPractice: onPractice,
        ),
      ),
    );
  }
}

/// The stats bento. Pure: takes each source as an [AsyncValue] (goldens pass data straight in).
class StudyStatsBody extends StatelessWidget {
  const StudyStatsBody({
    super.key,
    required this.focus,
    required this.practice,
    required this.mocks,
    required this.lamps,
    this.onRetry,
    this.onStartFocus,
    this.onPractice,
  });

  final AsyncValue<FocusTimeStats> focus;
  final AsyncValue<PracticeTrendStats> practice;
  final AsyncValue<MockTrendStats> mocks;
  final AsyncValue<LampCounts?> lamps;
  final VoidCallback? onRetry;
  final VoidCallback? onStartFocus;
  final VoidCallback? onPractice;

  @override
  Widget build(BuildContext context) {
    final f = focus.value;
    final tiles = <HmBentoTile>[
      HmBentoTile(
        span: 2,
        eyebrow: 'This week',
        child: _part(
          context,
          focus,
          (v) => _HeroWeek(stats: v, onStartFocus: onStartFocus),
        ),
      ),
      HmBentoTile(
        span: 2,
        eyebrow: 'Each day this week',
        child: _part(context, focus, (v) => _WeekBars(days: v.weekDays)),
      ),
      HmBentoTile(
        eyebrow: 'Best time',
        child: _part(context, focus, (v) => _BestTime(hours: v.monthHours)),
      ),
      HmBentoTile(
        eyebrow: 'Lamps',
        child: _part(context, lamps, (v) => _Lamps(counts: v)),
      ),
      HmBentoTile(
        span: 2,
        eyebrow: 'This month',
        child: _part(context, focus, (v) => _MonthHeatmap(stats: v)),
      ),
      HmBentoTile(
        span: 2,
        eyebrow: 'Subjects this month',
        child: _part(context, focus, (v) => _Subjects(stats: v)),
      ),
      HmBentoTile(
        span: 2,
        eyebrow: 'Practice questions',
        child: _part(
          context,
          practice,
          (v) => _PracticeTrend(stats: v, onPractice: onPractice),
        ),
      ),
      HmBentoTile(
        span: 2,
        eyebrow: 'Mock scores',
        child: _part(context, mocks, (v) => _MockTrend(stats: v)),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        if (f != null && focus.hasValue) _MeyLine(stats: f),
        HmBentoGrid(children: tiles),
        const SizedBox(height: HmSpace.lg),
      ],
    );
  }

  Widget _part<T>(
    BuildContext context,
    AsyncValue<T> v,
    Widget Function(T value) data,
  ) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    if (v.hasValue) return data(v.requireValue);
    if (v.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Could not load this.',
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          if (onRetry != null)
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
        ],
      );
    }
    return const SizedBox(height: 72, child: HmSkeleton(height: 72));
  }
}

/// Mey's one line above the bento: cheering when the week's goal is met, thinking otherwise.
class _MeyLine extends StatelessWidget {
  const _MeyLine({required this.stats});
  final FocusTimeStats stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final met = stats.weekGoalMet;
    final left = stats.weekGoalSeconds - stats.weekSeconds;
    final line = met
        ? 'You met your goal for this week. Well done.'
        : stats.weekSeconds == 0
        ? 'No focus sessions this week yet. One short session is a good start.'
        : '${studyHours(left)} to go for this week\'s goal.';
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.lg),
      child: Row(
        children: [
          ExcludeSemantics(
            child: HmMey(met ? HmPic.meyCheer : HmPic.meyThink, size: 64),
          ),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Text(
              line,
              key: const Key('stats-mey-line'),
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroWeek extends StatelessWidget {
  const _HeroWeek({required this.stats, this.onStartFocus});
  final FocusTimeStats stats;
  final VoidCallback? onStartFocus;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final goal = stats.weekGoalSeconds;
    final value = goal == 0 ? 0.0 : (stats.weekSeconds / goal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label:
              'Studied ${studyHours(stats.weekSeconds)} of a ${studyHours(goal)} goal this week',
          excludeSemantics: true,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: studyHours(stats.weekSeconds),
                  style: text.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(
                  text: '  of ${studyHours(goal)}',
                  style: text.titleMedium?.copyWith(color: p.textMuted),
                ),
              ],
            ),
            key: const Key('stats-week-hours'),
          ),
        ),
        const SizedBox(height: HmSpace.sm),
        HmProgressBar(
          value: value,
          semanticLabel: 'Weekly study goal',
          color: stats.weekGoalMet ? p.success : null,
        ),
        const SizedBox(height: HmSpace.sm),
        Text(
          'Goal: ${studyHours(stats.dailyGoalMinutes * 60)} a day.',
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        if (stats.weekSeconds == 0 && onStartFocus != null)
          Padding(
            padding: const EdgeInsets.only(top: HmSpace.sm),
            child: HmSecondaryButton(
              key: const Key('stats-start-focus'),
              label: 'Start a focus session',
              icon: Icons.play_arrow_rounded,
              onPressed: onStartFocus,
            ),
          ),
      ],
    );
  }
}

const _weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.days});
  final List<({DateTime day, int seconds})> days;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final maxSec = days.fold<int>(0, (a, d) => math.max(a, d.seconds));
    final summary = [
      for (final d in days)
        '${_weekdayShort[d.day.weekday - 1]} ${studyHours(d.seconds)}',
    ].join(', ');
    return Semantics(
      label: 'Focus time each day: $summary',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: _Grow(
              child: (t) => CustomPaint(
                size: Size.infinite,
                painter: _BarsPainter(
                  values: [
                    for (final d in days)
                      maxSec == 0 ? 0 : d.seconds / maxSec * t,
                  ],
                  color: p.primary,
                  track: p.surface2,
                ),
              ),
            ),
          ),
          const SizedBox(height: HmSpace.xs),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: Text(
                    _weekdayShort[d.day.weekday - 1].substring(
                      0,
                      MediaQuery.textScalerOf(context).scale(10) > 14 ? 1 : 3,
                    ),
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ),
            ],
          ),
          if (maxSec == 0)
            Padding(
              padding: const EdgeInsets.only(top: HmSpace.sm),
              child: Text(
                'No focus time logged this week.',
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grows its painting from 0 to 1 once (300 ms, spring-like). Still under reduce motion, Calm or Lite Mode.
class _Grow extends StatelessWidget {
  const _Grow({required this.child});
  final Widget Function(double t) child;

  @override
  Widget build(BuildContext context) {
    if (HmModes.reduceMotion(context)) return child(1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (_, t, _) => child(t.clamp(0.0, 1.05)),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.values,
    required this.color,
    required this.track,
  });
  final List<double> values;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final slot = size.width / values.length;
    final w = math.min(28.0, slot * 0.6);
    final r = Radius.circular(math.min(8, w / 2));
    for (var i = 0; i < values.length; i++) {
      final x = slot * i + (slot - w) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 0, w, size.height), r),
        Paint()..color = track,
      );
      final h = (values[i].clamp(0.0, 1.05)) * size.height;
      if (h <= 0) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x,
            size.height - math.min(h, size.height),
            w,
            math.min(h, size.height),
          ),
          r,
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.values != values || old.color != color || old.track != track;
}

class _BestTime extends StatelessWidget {
  const _BestTime({required this.hours});
  final List<int> hours;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final best = bestDayPart(hours);
    if (best == null) {
      return Text(
        'Shows up after your first focus session this month.',
        style: text.bodyMedium?.copyWith(color: p.textMuted),
      );
    }
    final to = best.part.to % 24;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          best.part.name,
          key: const Key('stats-best-time'),
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: HmSpace.xxs),
        Text(
          '${_clock(best.part.from)} to ${_clock(to)}, ${studyHours(best.seconds)} this month',
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
      ],
    );
  }

  static String _clock(int h) {
    final hour = h % 12 == 0 ? 12 : h % 12;
    return '$hour ${h < 12 ? 'am' : 'pm'}';
  }
}

class _Lamps extends StatelessWidget {
  const _Lamps({required this.counts});
  final LampCounts? counts;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final c = counts;
    if (c == null) {
      return Text(
        'Pick your exam to see your lamps.',
        style: text.bodyMedium?.copyWith(color: p.textMuted),
      );
    }
    return Semantics(
      label: '${c.lit} of ${c.total} lamps lit, ${c.gold} Gold',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${c.lit}',
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                TextSpan(
                  text: ' of ${c.total} lit',
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: HmSpace.xxs),
          Row(
            children: [
              Icon(Icons.star_rounded, size: 18, color: p.gold),
              const SizedBox(width: HmSpace.xs),
              Flexible(
                child: Text(
                  '${c.gold} Gold',
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: p.goldText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthHeatmap extends StatelessWidget {
  const _MonthHeatmap({required this.stats});
  final FocusTimeStats stats;

  /// 0 none, 1 under 30 min, 2 under 1 h, 3 under 2 h, 4 two hours or more.
  static int level(int seconds) => seconds <= 0
      ? 0
      : seconds < 1800
      ? 1
      : seconds < 3600
      ? 2
      : seconds < 7200
      ? 3
      : 4;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final days = stats.monthDays;
    if (days.isEmpty) return const SizedBox.shrink();
    final lead = days.first.day.weekday - 1;
    Color fill(int l) => l == 0
        ? p.surface2
        : Color.lerp(
            p.surface2,
            p.primary,
            const <double>[0, .35, .55, .78, 1][l],
          )!;
    final cells = <Widget>[
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (final d in days)
        Tooltip(
          message: '${d.day.day}: ${studyHours(d.seconds)}',
          child: Container(
            decoration: BoxDecoration(
              color: fill(level(d.seconds)),
              borderRadius: BorderRadius.circular(HmRadius.sm),
              border: level(d.seconds) == 0
                  ? Border.all(color: p.outline.withValues(alpha: .4))
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '${d.day.day}',
              style: text.labelSmall?.copyWith(
                color: level(d.seconds) >= 3 ? p.onPrimary : p.textMuted,
                fontWeight: FontWeight.w700,
              ),
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Studied on ${stats.monthStudyDays} of ${days.length} days',
          key: const Key('stats-month-days'),
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: HmSpace.sm),
        ExcludeSemantics(
          child: Column(
            children: [
              Row(
                children: [
                  for (final w in _weekdayShort)
                    Expanded(
                      child: Text(
                        w.substring(0, 1),
                        textAlign: TextAlign.center,
                        style: text.labelSmall?.copyWith(color: p.textMuted),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: HmSpace.xs),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                children: cells,
              ),
              const SizedBox(height: HmSpace.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('Less', style: text.labelSmall),
                  for (var l = 0; l <= 4; l++)
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: fill(l),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  Text('2h+', style: text.labelSmall),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Subjects extends StatelessWidget {
  const _Subjects({required this.stats});
  final FocusTimeStats stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final subs = stats.monthSubjects;
    if (subs.isEmpty) {
      return Text(
        'No subjects yet. Pick one when you start a focus session.',
        style: text.bodyMedium?.copyWith(color: p.textMuted),
      );
    }
    final total = subs.fold<int>(0, (a, s) => a + s.seconds);
    final top = subs.first.seconds;
    return Column(
      children: [
        for (final s in subs.take(6))
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: HmSpace.md,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      child: Text(
                        s.subject,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      '${studyHours(s.seconds)} · ${(s.seconds * 100 / total).round()}%',
                    ),
                  ],
                ),
                const SizedBox(height: HmSpace.xs),
                HmProgressBar(
                  value: s.seconds / top,
                  height: 10,
                  animate: !HmModes.reduceMotion(context),
                  semanticLabel: '${s.subject} ${studyHours(s.seconds)}',
                ),
              ],
            ),
          ),
        if (subs.length > 6)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${subs.length - 6} more subjects',
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
      ],
    );
  }
}

class _PracticeTrend extends StatelessWidget {
  const _PracticeTrend({required this.stats, this.onPractice});
  final PracticeTrendStats stats;
  final VoidCallback? onPractice;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    if (stats.totalAnswered == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stats.limitedToWeeks == null
                ? 'No practice questions in the last 8 weeks.'
                : 'No practice questions in the last ${stats.limitedToWeeks} weeks.',
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          if (onPractice != null)
            TextButton(
              key: const Key('stats-practice'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onPractice,
              child: const Text('Practice now'),
            ),
        ],
      );
    }
    final overall = (stats.totalCorrect * 100 / stats.totalAnswered).round();
    final acc = stats.thisWeekAccuracy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: HmSpace.xl,
          runSpacing: HmSpace.sm,
          children: [
            SizedBox(
              child: HmStat(
                value: '${stats.totalAnswered}',
                label: stats.limitedToWeeks == null
                    ? 'answered in 8 weeks'
                    : 'answered in ${stats.limitedToWeeks} weeks',
              ),
            ),
            SizedBox(
              child: HmStat(value: '$overall%', label: 'correct overall'),
            ),
          ],
        ),
        const SizedBox(height: HmSpace.md),
        Text(
          acc == null
              ? 'Accuracy by week. None answered this week yet.'
              : 'Accuracy by week. This week: $acc% of ${stats.thisWeekAnswered}.',
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.sm),
        _LineChart(
          values: [for (final w in stats.weeks) w.accuracyPct?.toDouble()],
          maxValue: 100,
          semanticLabel:
              'Accuracy by week, oldest first: ${[for (final w in stats.weeks) w.accuracyPct == null ? 'none' : '${w.accuracyPct}%'].join(', ')}',
        ),
        if (stats.limitedToWeeks != null) ...[
          const EarnedSeenMarker(EarnedTrigger.statsWeeks),
          const SizedBox(height: HmSpace.sm),
          Text(
            key: const Key('stats-free-window'),
            'The free plan shows your latest ${stats.limitedToWeeks} weeks. Pro shows your full history. Nothing is removed.',
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
        ],
      ],
    );
  }
}

class _MockTrend extends StatelessWidget {
  const _MockTrend({required this.stats});
  final MockTrendStats stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final s = stats.scores;
    if (s.isEmpty) {
      return Text(
        'No mocks submitted yet. Your scores show here after your first Exam Hall mock.',
        style: text.bodyMedium?.copyWith(color: p.textMuted),
      );
    }
    final last = s.last;
    final best = s.map((e) => e.score).reduce(math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: HmSpace.xl,
          runSpacing: HmSpace.sm,
          children: [
            SizedBox(
              child: HmStat(
                value: scoreText(last.score),
                label: 'latest score',
              ),
            ),
            SizedBox(
              child: HmStat(value: scoreText(best), label: 'best score'),
            ),
          ],
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          'Latest: ${last.title}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall?.copyWith(color: p.textMuted),
        ),
        if (s.length >= 2) ...[
          const SizedBox(height: HmSpace.sm),
          _LineChart(
            values: [for (final e in s) e.score],
            maxValue: math.max(1.0, best),
            semanticLabel:
                'Mock scores, oldest first: ${s.map((e) => scoreText(e.score)).join(', ')}',
          ),
        ],
      ],
    );
  }
}

/// A small line chart. Null points are gaps (a week with no answers), never zeros.
class _LineChart extends StatelessWidget {
  const _LineChart({
    required this.values,
    required this.maxValue,
    required this.semanticLabel,
  });
  final List<double?> values;
  final double maxValue;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        height: 96,
        child: _Grow(
          child: (t) => CustomPaint(
            size: Size.infinite,
            painter: _LinePainter(
              values: values,
              maxValue: maxValue,
              color: p.primary,
              grid: p.outline.withValues(alpha: .35),
              dot: p.surface,
              progress: t.clamp(0.0, 1.0),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.values,
    required this.maxValue,
    required this.color,
    required this.grid,
    required this.dot,
    required this.progress,
  });
  final List<double?> values;
  final double maxValue;
  final Color color;
  final Color grid;
  final Color dot;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final g = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final y = 6 + (size.height - 12) * f;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), g);
    }
    if (values.isEmpty || maxValue <= 0) return;
    final step = values.length == 1
        ? 0.0
        : (size.width - 12) / (values.length - 1);
    Offset? at(int i) {
      final v = values[i];
      if (v == null) return null;
      final y =
          6 +
          (size.height - 12) * (1 - (v / maxValue).clamp(0.0, 1.0) * progress);
      return Offset(6 + step * i, y);
    }

    final line = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    Offset? prev;
    for (var i = 0; i < values.length; i++) {
      final o = at(i);
      if (o != null && prev != null) canvas.drawLine(prev, o, line);
      prev = o;
    }
    for (var i = 0; i < values.length; i++) {
      final o = at(i);
      if (o == null) continue;
      canvas
        ..drawCircle(o, 5, Paint()..color = color)
        ..drawCircle(o, 2.5, Paint()..color = dot);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.values != values || old.progress != progress || old.color != color;
}
