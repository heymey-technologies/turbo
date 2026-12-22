// Desk Growth engagement cards (r23): consent-given adults only, aggregates only. A rate with no base shows a dash.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

final deskGrowthEngagementProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, int>(
      (ref, days) => ref.watch(hmApiProvider).deskGrowthEngagement(days: days),
    );

const _titles = [
  (
    'engagement_active',
    'Active learners',
    'Learners who opened the app each day, and in the last 7 days.',
  ),
  (
    'engagement_retention',
    'Return rate',
    'Share of each first-day group who came back 1, 3, 7 and 30 days later.',
  ),
  (
    'engagement_onboarding',
    'Onboarding',
    'Learners who started and finished onboarding, by step.',
  ),
  (
    'engagement_core_actions',
    'Core study actions',
    'Learners who finished each kind of study, summed by day.',
  ),
  ('engagement_features', 'Features used', 'Learners who opened each feature.'),
  (
    'engagement_notifications',
    'Notification opens',
    'Notifications sent and opened, per template.',
  ),
];

const _actionLabels = {
  'lesson_complete': 'Lessons finished',
  'lit_check_pass': 'Lit checks passed',
  'practice_done': 'Practice sets done',
  'mock_submit': 'Mocks submitted',
};

String _rate(Object? v) => v is num ? '${(v * 100).round()}%' : '–';

class EngagementSection extends ConsumerWidget {
  const EngagementSection({super.key, required this.days});
  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskGrowthEngagementProvider(days));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Engagement',
          style: TextStyle(
            color: DeskColors.text,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'From learners who allowed analytics. Under-18 accounts are never counted.',
          style: TextStyle(color: DeskColors.muted),
        ),
        const SizedBox(height: 12),
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: e is HmApiException
                ? e.message
                : 'Engagement numbers could not be loaded. Check your connection and try again.',
            onAction: () => ref.invalidate(deskGrowthEngagementProvider(days)),
          ),
          data: (r) {
            final cards = <String, Map<String, dynamic>>{
              for (final c in (r['cards'] as List? ?? const []))
                if (c is Map) '${c['key']}': c.cast<String, dynamic>(),
            };
            return Column(
              children: [
                for (var i = 0; i < _titles.length; i += 2) ...[
                  if (i > 0) const SizedBox(height: 20),
                  DeskGrid(
                    children: [
                      for (final t in _titles.skip(i).take(2))
                        DeskCard(
                          key: Key('growth-${t.$1}'),
                          title: t.$2,
                          subtitle: t.$3,
                          child: _body(t.$1, cards[t.$1], () {
                            ref.invalidate(deskGrowthEngagementProvider(days));
                          }),
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _body(String key, Map<String, dynamic>? c, VoidCallback retry) {
    if (c == null || c['ok'] != true) {
      return Row(
        children: [
          Expanded(
            child: Text(
              '${c?['reason'] ?? 'No numbers came back for this card.'}',
              style: const TextStyle(color: DeskColors.muted),
            ),
          ),
          TextButton(onPressed: retry, child: const Text('Try again')),
        ],
      );
    }
    final d = (c['data'] as Map?)?.cast<String, dynamic>() ?? const {};
    switch (key) {
      case 'engagement_active':
        final dau = [for (final p in (d['dau'] as List? ?? const [])) '$p'];
        return _lines([
          ('Today', dau.isEmpty ? '0' : dau.last),
          ('Last 7 days', '${d['wau'] ?? 0}'),
          (
            'Sessions per active learner',
            d['sessionsPerActive'] is num
                ? (d['sessionsPerActive'] as num).toStringAsFixed(1)
                : '–',
          ),
        ]);
      case 'engagement_retention':
        return _lines([
          ('Day 1', _rate(d['d1'])),
          ('Day 3', _rate(d['d3'])),
          ('Day 7', _rate(d['d7'])),
          ('Day 30', _rate(d['d30'])),
        ]);
      case 'engagement_onboarding':
        final steps = [
          for (final s in (d['steps'] as List? ?? const []))
            if (s is Map) ('Step: ${s['step']}', '${s['users']}'),
        ];
        if ((d['started'] ?? 0) == 0) return _none();
        return _lines([
          ('Started', '${d['started']}'),
          ('Finished', '${d['completed']}'),
          ('Finish rate', _rate(d['rate'])),
          ...steps,
        ]);
      case 'engagement_core_actions':
        final rows = [
          for (final e in _actionLabels.entries) (e.value, '${d[e.key] ?? 0}'),
        ];
        return rows.every((r) => r.$2 == '0') ? _none() : _lines(rows);
      case 'engagement_features':
        final rows = [for (final e in d.entries) (e.key, '${e.value}')];
        return rows.isEmpty ? _none() : _lines(rows);
      case 'engagement_notifications':
        final rows = [
          for (final t in (d['templates'] as List? ?? const []))
            if (t is Map)
              (
                '${t['templateKey']}',
                '${t['opened']} of ${t['sent']} (${_rate(t['openRate'])})',
              ),
        ];
        return rows.isEmpty ? _none() : _lines(rows);
    }
    return const SizedBox.shrink();
  }

  Widget _none() => const Text(
    'Nothing yet in this range.',
    style: TextStyle(color: DeskColors.muted),
  );

  Widget _lines(List<(String, String)> rows) => Column(
    children: [
      for (final r in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  r.$1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: DeskColors.muted),
                ),
              ),
              const SizedBox(width: 8),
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
