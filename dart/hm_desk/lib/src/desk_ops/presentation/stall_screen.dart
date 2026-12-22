import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_home.dart';
import '../../home/presentation/desk_ui.dart';

/// `GET /v1/desk/stall`, refreshed by pull or the refresh button.
final stallStatsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).getStallStats(),
);

/// Stall dashboard (BOLT-0122): how many visitors started, finished and passed the Expo Challenge, how many sticker
/// codes exist and how many were handed out, the last codes redeemed, and this week's real leaderboard.
class StallScreen extends ConsumerWidget {
  const StallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(stallStatsProvider);
    void checkCode() =>
        ref.read(deskSectionProvider.notifier).go(DeskSection.stickers);
    int n(Map<String, dynamic> s, String k) => s[k] is int ? s[k] as int : 0;
    String v(String k) => stats.whenOrNull(data: (s) => '${n(s, k)}') ?? '–';
    final s = stats.value ?? const <String, dynamic>{};
    final passRate = n(s, 'challengesSubmitted') == 0
        ? '–'
        : '${(n(s, 'challengesPassed') * 100 / n(s, 'challengesSubmitted')).round()}%';
    return DeskPage(
      title: 'Challenge activity',
      subtitle:
          'The live challenge: how many started, finished and passed, and its redeem codes. A code is issued only for a clean pass '
          'under that challenge\x27s own rules. One code per person per challenge.',
      pic: HmPic.expoStall,
      onRefresh: () async => ref.invalidate(stallStatsProvider),
      actions: [
        DeskButton(
          key: const Key('stall-check-code'),
          label: 'Check a sticker code',
          icon: Icons.verified_outlined,
          onPressed: checkCode,
        ),
        DeskButton(
          key: const Key('stall-refresh'),
          label: 'Refresh',
          icon: Icons.refresh_rounded,
          primary: false,
          onPressed: () => ref.invalidate(stallStatsProvider),
        ),
      ],
      stats: [
        DeskStat(
          label: 'Challenges started',
          value: v('challengesStarted'),
          icon: Icons.play_circle_outline_rounded,
        ),
        DeskStat(
          label: 'Finished',
          value: v('challengesSubmitted'),
          icon: Icons.flag_outlined,
        ),
        DeskStat(
          label: 'Passed',
          value: v('challengesPassed'),
          icon: Icons.emoji_events_outlined,
          sub: 'Pass rate $passRate',
          subColor: DeskColors.success,
        ),
        DeskStat(
          label: 'Challenge step done',
          value: v('checklistChallengeDone'),
          icon: Icons.task_alt_rounded,
          sub: 'Passed without leaving the app',
        ),
        DeskStat(
          label: 'Post step done',
          value: v('checklistPostDone'),
          icon: Icons.edit_note_rounded,
          sub: 'Posted after passing',
        ),
        DeskStat(
          label: 'Codes issued',
          value: v('codesIssued'),
          icon: Icons.confirmation_number_outlined,
        ),
        DeskStat(
          label: 'Stickers given',
          value: v('codesRedeemed'),
          icon: Icons.star_outline_rounded,
        ),
      ],
      children: [
        stats.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: e is HmApiException
                ? e.message
                : 'Could not load the stall.',
            onAction: () => ref.invalidate(stallStatsProvider),
          ),
          data: (s) {
            final recent = [
              for (final r in (s['recentRedemptions'] as List? ?? const []))
                if (r is Map) r,
            ];
            final board = [
              for (final r in (s['leaderboard'] as List? ?? const []))
                if (r is Map) r,
            ];
            return DeskGrid(
              flex: const [3, 2],
              children: [
                DeskCard(
                  key: const Key('stall-leaderboard'),
                  title: "This week's leaderboard",
                  subtitle:
                      'Display names only. Only users who opt in appear here.',
                  child: board.isEmpty
                      ? const DeskState(
                          message: "Nobody has joined this week's board yet.",
                        )
                      : Column(
                          children: [
                            for (final r in board)
                              DeskRow(
                                leading: CircleAvatar(
                                  radius: 15,
                                  backgroundColor: switch (r['rank']) {
                                    1 => DeskColors.amber,
                                    2 => const Color(0xFFC9CED6),
                                    3 => const Color(0xFFCD8A4E),
                                    _ => DeskColors.raised,
                                  },
                                  child: Text(
                                    '${r['rank']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                      color: (r['rank'] as int? ?? 9) <= 3
                                          ? const Color(0xFF2B1A05)
                                          : DeskColors.text,
                                    ),
                                  ),
                                ),
                                title: '${r['displayName']}',
                                trailing: '${r['xp']} XP',
                              ),
                          ],
                        ),
                ),
                DeskCard(
                  title: 'Last stickers given',
                  child: recent.isEmpty
                      ? const DeskState(message: 'None yet.')
                      : Column(
                          children: [
                            for (final r in recent)
                              DeskRow(
                                leading: const Icon(
                                  Icons.check_circle_rounded,
                                  color: DeskColors.success,
                                ),
                                title: '${r['code']}',
                                trailing: _ist('${r['redeemedAt']}'),
                              ),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// "14:05, 10 Dec" in India time.
String _ist(String iso) {
  final t = DateTime.tryParse(iso);
  if (t == null) return '';
  final l = t.toUtc().add(const Duration(hours: 5, minutes: 30));
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(l.hour)}:${two(l.minute)}, ${l.day} ${months[l.month - 1]}';
}
