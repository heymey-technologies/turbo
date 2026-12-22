// Desk Growth (plan v2 Phase 4): real per-day counts for the last 30 days in India time. OPS or ADMIN.
// Aggregates only: no names, no ids. Days with nothing show as zero, never as an estimate.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';
import 'engagement_section.dart';

final deskGrowthProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskGrowth(),
);

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

/// What each series counts, in plain words.
const growthHelp = {
  'signups': 'New accounts with an email. Guests are not counted.',
  'activeLearners':
      'Learners who practiced, studied a lesson, ran a focus session or started a mock that day. Each counted once.',
  'posts': 'Posts written in the feed. Reposts are not counted.',
  'comments': 'Comments on feed posts.',
  'focusMinutes': 'Server-checked focus time, by the day the session started.',
  'proPurchases': 'Paid and verified Pro orders.',
};

class GrowthSeries {
  GrowthSeries(Map<String, dynamic> m)
    : key = '${m['key']}',
      label = '${m['label']}',
      points = [
        for (final p in (m['points'] as List? ?? const [])) (p as num).toInt(),
      ],
      total = (m['total'] as num?)?.toInt() ?? 0,
      peak = m['totalKind'] == 'peak';
  final String key;
  final String label;
  final List<int> points;
  final int total;
  final bool peak;

  int get today => points.isEmpty ? 0 : points.last;
  String get totalLabel => peak ? 'Busiest day' : '30-day total';
}

/// Growth cards for a date range. Each card loads on its own result: a card the server could not read says so and the
/// rest stay usable. Rates are blank, never zero, when there is nothing to divide by.
final deskGrowthInsightsProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, int>(
      (ref, days) => ref.watch(hmApiProvider).deskGrowthInsights(days: days),
    );

class GrowthScreen extends ConsumerStatefulWidget {
  const GrowthScreen({super.key});
  @override
  ConsumerState<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends ConsumerState<GrowthScreen> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(deskGrowthInsightsProvider(_days));
    final cards = <String, Map<String, dynamic>>{
      for (final c in (data.value?['cards'] as List? ?? const []))
        if (c is Map) '${c['key']}': c.cast<String, dynamic>(),
    };
    Map<String, dynamic>? d(String k) {
      final c = cards[k];
      return c != null && c['ok'] == true
          ? (c['data'] as Map?)?.cast<String, dynamic>()
          : null;
    }

    String pct(Object? v) => v is num ? '${v.round()}%' : '–';
    return DeskPage(
      title: 'Growth',
      subtitle:
          'Real counts from the app, India time. Totals only; no person is named.',
      pic: HmPic.meyCheer,
      onRefresh: () async => ref.invalidate(deskGrowthInsightsProvider(_days)),
      actions: [
        for (final n in const [7, 30, 90])
          ChoiceChip(
            key: Key('growth-range-$n'),
            label: Text('$n days'),
            selected: _days == n,
            onSelected: (_) => setState(() => _days = n),
          ),
      ],
      stats: [
        DeskStat(
          label: 'Sign-ups',
          value: '${d('signups')?['total'] ?? '–'}',
          icon: Icons.person_add_alt_1_outlined,
        ),
        DeskStat(
          label: 'Studied within 7 days',
          value: pct(d('activation')?['ratePct']),
          icon: Icons.local_fire_department_outlined,
        ),
        DeskStat(
          label: 'Mocks finished',
          value: pct(d('mocks')?['completionPct']),
          icon: Icons.fact_check_outlined,
        ),
        DeskStat(
          label: 'Pro conversion',
          value: pct(d('proConversion')?['ratePct']),
          icon: Icons.workspace_premium_outlined,
        ),
      ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(deskGrowthInsightsProvider(_days)),
          ),
          data: (r) {
            final days = [
              for (final x in (r['days'] as List? ?? const [])) '$x',
            ];
            final order = const [
              (
                'signups',
                'Sign-ups',
                'New accounts with an email. Guests are not counted.',
              ),
              (
                'activation',
                'Activation',
                'New learners who studied within 7 days of signing up.',
              ),
              (
                'activeByTrack',
                'Active learners by track',
                'Learners who started a practice session, by exam.',
              ),
              ('mocks', 'Mocks', 'Mocks started and submitted.'),
              (
                'retention',
                'Retention by sign-up week',
                'Share of each week\'s learners who studied in week 1, 2 and 4 after signing up.',
              ),
              (
                'referrals',
                'Referrals',
                'Invite codes claimed, and those that qualified.',
              ),
              (
                'proConversion',
                'Pro conversion',
                'Learners who signed up in this range and paid for Pro.',
              ),
              ('feed', 'Feed activity', 'Posts and comments written.'),
            ];
            return Column(
              children: [
                for (var i = 0; i < order.length; i += 2) ...[
                  if (i > 0) const SizedBox(height: 20),
                  DeskGrid(
                    children: [
                      for (final o in order.skip(i).take(2))
                        _GrowthCardView(
                          title: o.$2,
                          help: o.$3,
                          card: cards[o.$1],
                          days: days,
                          onRetry: () =>
                              ref.invalidate(deskGrowthInsightsProvider(_days)),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 28),
                EngagementSection(days: _days),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _GrowthCardView extends StatelessWidget {
  const _GrowthCardView({
    required this.title,
    required this.help,
    required this.card,
    required this.days,
    required this.onRetry,
  });
  final String title;
  final String help;
  final Map<String, dynamic>? card;
  final List<String> days;
  final VoidCallback onRetry;

  String _p(Object? v) => v is num ? '${v.round()}%' : 'Not enough yet';

  @override
  Widget build(BuildContext context) {
    final c = card;
    final key = c == null ? title : '${c['key']}';
    final ok = c != null && c['ok'] == true;
    final data = (c?['data'] as Map?)?.cast<String, dynamic>() ?? const {};
    Widget body;
    if (!ok) {
      body = Row(
        children: [
          Expanded(
            child: Text(
              '${c?['reason'] ?? 'No numbers came back for this card.'}',
              style: const TextStyle(color: DeskColors.muted),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      );
    } else {
      body = switch (key) {
        'signups' => _signups(data),
        'activation' => _lines([
          ('New learners', '${data['signups']}'),
          ('Studied within 7 days', '${data['activated']}'),
          ('Rate', _p(data['ratePct'])),
        ], empty: (data['signups'] ?? 0) == 0),
        'activeByTrack' => _tracks(data),
        'mocks' => _lines([
          ('Started', '${data['started']}'),
          ('Submitted', '${data['completed']}'),
          ('Completion', _p(data['completionPct'])),
        ], empty: (data['started'] ?? 0) == 0),
        'retention' => _retention(data),
        'referrals' => _lines([
          ('Claimed', '${data['claimed']}'),
          ('Qualified', '${data['qualified']}'),
          ('Qualified share', _p(data['qualifiedPct'])),
        ], empty: (data['claimed'] ?? 0) == 0),
        'proConversion' => _lines([
          ('New learners', '${data['signups']}'),
          ('Paid for Pro', '${data['payers']}'),
          ('Rate', _p(data['ratePct'])),
        ], empty: (data['signups'] ?? 0) == 0),
        'feed' => _lines([
          ('Posts', '${data['posts']}'),
          ('Comments', '${data['comments']}'),
          ('People who posted', '${data['authors']}'),
        ], empty: (data['posts'] ?? 0) == 0 && (data['comments'] ?? 0) == 0),
        _ => const SizedBox.shrink(),
      };
    }
    return DeskCard(
      key: Key('growth-$key'),
      title: title,
      subtitle: help,
      child: body,
    );
  }

  Widget _none() => const Text(
    'Nothing yet in this range.',
    style: TextStyle(color: DeskColors.muted),
  );

  Widget _signups(Map<String, dynamic> d) {
    final pts = [
      for (final p in (d['series'] as List? ?? const [])) (p as num).toInt(),
    ];
    if (pts.every((p) => p == 0)) return _none();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Figure(label: 'Total', value: '${d['total']}'),
        const SizedBox(height: 12),
        GrowthBars(points: pts, days: days, label: 'Sign-ups', height: 72),
      ],
    );
  }

  Widget _lines(List<(String, String)> rows, {required bool empty}) {
    if (empty) return _none();
    return Column(
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    r.$1,
                    style: const TextStyle(color: DeskColors.muted),
                  ),
                ),
                Text(
                  r.$2,
                  style: const TextStyle(
                    color: DeskColors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tracks(Map<String, dynamic> d) {
    final rows = [
      for (final r in (d['rows'] as List? ?? const []))
        if (r is Map) r.cast<String, dynamic>(),
    ];
    if (rows.isEmpty) return _none();
    final max = rows.fold<num>(
      1,
      (a, r) => (r['value'] as num) > a ? r['value'] as num : a,
    );
    return Column(
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    '${r['label']}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: DeskColors.text),
                  ),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: (r['value'] as num) / max,
                    color: DeskColors.amber,
                    backgroundColor: DeskColors.raised,
                    minHeight: 8,
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    '${r['value']}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: DeskColors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _retention(Map<String, dynamic> d) {
    final rows = [
      for (final r in (d['cohorts'] as List? ?? const []))
        if (r is Map) r.cast<String, dynamic>(),
    ];
    if (rows.isEmpty) return _none();
    String c(Object? v) => v is num ? '${v.round()}%' : '–';
    const h = TextStyle(color: DeskColors.muted, fontSize: 12);
    return Column(
      children: [
        const Row(
          children: [
            Expanded(flex: 3, child: Text('Week of', style: h)),
            Expanded(child: Text('Size', style: h)),
            Expanded(child: Text('Wk 1', style: h)),
            Expanded(child: Text('Wk 2', style: h)),
            Expanded(child: Text('Wk 4', style: h)),
          ],
        ),
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    '${r['weekStart']}',
                    style: const TextStyle(color: DeskColors.text),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${r['size']}',
                    style: const TextStyle(color: DeskColors.text),
                  ),
                ),
                Expanded(
                  child: Text(
                    c(r['w1Pct']),
                    style: const TextStyle(color: DeskColors.text),
                  ),
                ),
                Expanded(
                  child: Text(
                    c(r['w2Pct']),
                    style: const TextStyle(color: DeskColors.text),
                  ),
                ),
                Expanded(
                  child: Text(
                    c(r['w4Pct']),
                    style: const TextStyle(color: DeskColors.text),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        const Text(
          'A dash means that week has not finished for everyone in the group yet.',
          style: h,
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: DeskColors.text,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: DeskColors.muted, fontSize: 13),
      ),
    ],
  );
}

/// One bar per day, oldest on the left, today in amber. Each bar has a tooltip with the date and count, and the
/// whole chart reads as one sentence for screen readers.
class GrowthBars extends StatelessWidget {
  const GrowthBars({
    super.key,
    required this.points,
    required this.days,
    required this.label,
    this.height = 72,
  });
  final List<int> points;
  final List<String> days;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final max = points.fold<int>(0, (a, b) => b > a ? b : a);
    final first = days.isEmpty ? '' : days.first;
    final last = days.isEmpty ? '' : days.last;
    return Semantics(
      label:
          '$label per day from $first to $last. Highest $max. Today ${points.isEmpty ? 0 : points.last}.',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < points.length; i++)
                  Expanded(
                    child: Tooltip(
                      message:
                          '${i < days.length ? days[i] : ''}: ${points[i]}',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Container(
                          height: max == 0
                              ? 2
                              : (points[i] / max * height).clamp(2, height),
                          decoration: BoxDecoration(
                            color: i == points.length - 1
                                ? DeskColors.amber
                                : DeskColors.amber.withValues(alpha: 0.45),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                first,
                style: const TextStyle(color: DeskColors.muted, fontSize: 12),
              ),
              const Spacer(),
              Text(
                last,
                style: const TextStyle(color: DeskColors.muted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
