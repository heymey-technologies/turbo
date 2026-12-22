// Rankings (plan v2 §4 Social): study hours or Points, this week or month, for my exam, district, a squad or
// everyone. Only real people who opted in appear, by display name; an empty board says so plainly.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/feedback.dart';

import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../progress/application/progress_controller.dart';
import '../../tracks/application/tracks_provider.dart';

/// The board the user picked.
typedef RankingsArgs = ({
  String board,
  String period,
  String scope,
  String? squadId,
});

/// One row on a board (contract `RankingEntry`).
class RankingRow {
  const RankingRow({
    required this.rank,
    required this.displayName,
    required this.value,
    required this.isMe,
    this.avatarKey,
  });

  factory RankingRow.fromJson(Map<String, dynamic> j) => RankingRow(
    rank: (j['rank'] as num?)?.toInt() ?? 0,
    displayName: '${j['displayName'] ?? ''}',
    avatarKey: j['avatarKey'] as String?,
    value: (j['value'] as num?)?.toInt() ?? 0,
    isMe: j['isMe'] == true,
  );

  final int rank;
  final String displayName;
  final String? avatarKey;
  final int value;
  final bool isMe;
}

/// A board (contract `Rankings`).
class RankingsView {
  const RankingsView({
    required this.board,
    required this.scope,
    required this.optedIn,
    required this.entries,
    required this.total,
    required this.squads,
    this.me,
    this.scopeKey,
    this.scopeLabel,
    this.unavailable,
  });

  factory RankingsView.fromJson(Map<String, dynamic> j) {
    final me = j['me'];
    return RankingsView(
      board: '${j['board'] ?? 'hours'}',
      scope: '${j['scope'] ?? 'exam'}',
      optedIn: j['optedIn'] == true,
      entries: [
        for (final e in (j['entries'] as List? ?? const []))
          if (e is Map) RankingRow.fromJson(e.cast<String, dynamic>()),
      ],
      me: me is Map ? RankingRow.fromJson(me.cast<String, dynamic>()) : null,
      total: (j['total'] as num?)?.toInt() ?? 0,
      squads: [
        for (final s in (j['squads'] as List? ?? const []))
          if (s is Map) (id: '${s['id']}', name: '${s['name']}'),
      ],
      scopeKey: j['scopeKey'] as String?,
      scopeLabel: j['scopeLabel'] as String?,
      unavailable: j['unavailable'] as String?,
    );
  }

  final String board;
  final String scope;
  final bool optedIn;
  final List<RankingRow> entries;
  final RankingRow? me;
  final int total;
  final List<({String id, String name})> squads;
  final String? scopeKey;
  final String? scopeLabel;
  final String? unavailable;
}

final rankingsProvider = FutureProvider.autoDispose
    .family<RankingsView, RankingsArgs>(
      (ref, a) async => RankingsView.fromJson(
        await ref
            .watch(hmApiProvider)
            .rankings(
              board: a.board,
              period: a.period,
              scope: a.scope,
              squadId: a.squadId,
            ),
      ),
    );

/// "2h 05m" for minutes; "1,250 Points" for Points.
String rankingValue(String board, int value) {
  if (board == 'points') return '$value Points';
  if (value < 60) return '${value}m';
  final m = value % 60;
  return '${value ~/ 60}h ${m.toString().padLeft(2, '0')}m';
}

class RankingsScreen extends ConsumerStatefulWidget {
  const RankingsScreen({super.key, this.initialScope = 'exam', this.squadId});

  /// exam | district | squad | all
  final String initialScope;
  final String? squadId;

  @override
  ConsumerState<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends ConsumerState<RankingsScreen> {
  String _board = 'hours';
  String _period = 'week';
  late String _scope = widget.initialScope;
  late String? _squadId = widget.squadId;

  RankingsArgs get _args => (
    board: _board,
    period: _period,
    scope: _scope,
    squadId: _scope == 'squad' ? _squadId : null,
  );

  Future<void> _optIn(bool on) async {
    final messenger = HmToast.of(context);
    try {
      final listed = await setLeaderboardOptIn(ref, on);
      ref.invalidate(rankingsProvider);
      if (on && !listed) {
        messenger.show(
          'Set a nickname in your profile so boards can show you.',
        );
      }
    } on Object catch (e) {
      messenger.failure(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final board = ref.watch(rankingsProvider(_args));
    Widget chip(String label, bool selected, VoidCallback onTap, String key) =>
        Padding(
          padding: const EdgeInsets.only(right: HmSpace.sm),
          child: ChoiceChip(
            key: Key(key),
            label: Text(label),
            selected: selected,
            onSelected: (_) => onTap(),
          ),
        );
    return HmScreen(
      title: 'Rankings',
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(rankingsProvider(_args)),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                HmSpace.lg,
                HmSpace.sm,
                HmSpace.lg,
                HmSpace.xxl,
              ),
              children: [
                SegmentedButton<String>(
                  key: const Key('rankings-board'),
                  segments: const [
                    ButtonSegment(
                      value: 'hours',
                      label: Text('Study hours'),
                      icon: Icon(Icons.timer_outlined),
                    ),
                    ButtonSegment(
                      value: 'points',
                      label: Text('Points'),
                      icon: Icon(Icons.stars_outlined),
                    ),
                  ],
                  selected: {_board},
                  onSelectionChanged: (s) => setState(() => _board = s.first),
                ),
                const SizedBox(height: HmSpace.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      chip('This week', _period == 'week', () {
                        setState(() => _period = 'week');
                      }, 'rankings-week'),
                      chip('This month', _period == 'month', () {
                        setState(() => _period = 'month');
                      }, 'rankings-month'),
                    ],
                  ),
                ),
                const SizedBox(height: HmSpace.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (v, l) in const [
                        ('exam', 'My exam'),
                        ('district', 'My district'),
                        ('squad', 'My squad'),
                        ('all', 'Everyone'),
                      ])
                        chip(l, _scope == v, () {
                          setState(() => _scope = v);
                        }, 'rankings-scope-$v'),
                    ],
                  ),
                ),
                const SizedBox(height: HmSpace.md),
                board.when(
                  loading: () =>
                      const HmSkeletonList(label: 'Loading the rankings'),
                  error: (e, _) => HmErrorView(
                    message: messageOf(e),
                    onRetry: () => ref.invalidate(rankingsProvider(_args)),
                  ),
                  data: (b) => _Board(
                    view: b,
                    squadId: _squadId,
                    onSquad: (id) => setState(() => _squadId = id),
                    onOptIn: _optIn,
                  ),
                ),
                const SizedBox(height: HmSpace.lg),
                Text(
                  _board == 'hours'
                      ? 'Counts finished focus sessions only. Missing a day resets nothing.'
                      : 'Counts Points earned in this period. Spending Points never lowers your place.',
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({
    required this.view,
    required this.squadId,
    required this.onSquad,
    required this.onOptIn,
  });

  final RankingsView view;
  final String? squadId;
  final ValueChanged<String> onSquad;
  final ValueChanged<bool> onOptIn;

  String get _scopeName => switch (view.scope) {
    'exam' => examName(view.scopeKey),
    'district' => view.scopeLabel ?? 'your district',
    'squad' => view.scopeLabel ?? 'your squad',
    _ => 'everyone',
  };

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final b = view;
    final children = <Widget>[];

    if (b.scope == 'squad' && b.squads.length > 1) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: HmSpace.md),
          child: DropdownButtonFormField<String>(
            key: const Key('rankings-squad'),
            initialValue: b.scopeKey ?? squadId,
            decoration: const InputDecoration(labelText: 'Squad'),
            items: [
              for (final s in b.squads)
                DropdownMenuItem(value: s.id, child: Text(s.name)),
            ],
            onChanged: (v) => v == null ? null : onSquad(v),
          ),
        ),
      );
    }

    if (b.scope != 'squad' && !b.optedIn) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: HmSpace.md),
          child: HmCard(
            key: const Key('rankings-opt-in'),
            color: context.tint(HmTint.amber),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("You're not on these boards", style: text.titleMedium),
                const SizedBox(height: HmSpace.xs),
                Text(
                  'Boards show only people who chose to join, by nickname. Your nickname and your total are all others see.',
                  style: text.bodyMedium,
                ),
                SwitchListTile(
                  key: const Key('rankings-opt-in-switch'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show me on rankings'),
                  value: false,
                  onChanged: onOptIn,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final unavailable = switch (b.unavailable) {
      'no_exam' => 'Choose your main exam to see its board.',
      'no_district' => 'Choose your district in your profile to see its board.',
      'no_squad' => 'Join a squad to see your squad board.',
      _ => null,
    };
    if (unavailable != null) {
      children.add(HmEmptyView(art: HmArtName.mascotThink, title: unavailable));
      return Column(children: children);
    }

    if (b.entries.isEmpty) {
      children.add(
        HmEmptyView(
          art: HmArtName.mascotSleep,
          title: 'No one is on this board yet.',
          message: b.board == 'hours'
              ? 'No one who joined the $_scopeName board has logged study time in this period. A focus session puts you on it.'
              : 'No one who joined the $_scopeName board has earned Points in this period yet.',
        ),
      );
      return Column(children: children);
    }

    final top = b.entries.take(3).toList();
    final rest = b.entries.skip(3).toList();
    final me = b.me;
    final meInList = me != null && b.entries.any((e) => e.isMe);
    children.addAll([
      Text(
        b.total == 1
            ? '1 person on the $_scopeName board'
            : '${b.total} people on the $_scopeName board',
        textAlign: TextAlign.center,
        style: text.bodyMedium?.copyWith(color: p.textMuted),
      ),
      const SizedBox(height: HmSpace.md),
      _Podium(top: top, board: b.board),
      const SizedBox(height: HmSpace.lg),
      for (final e in rest) _Row(entry: e, board: b.board),
      if (me != null && !meInList) ...[
        const SizedBox(height: HmSpace.sm),
        _Row(entry: me, board: b.board, pinned: true),
      ],
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// The top three: 2nd left, 1st in the middle with Mey cheering, 3rd right.
class _Podium extends StatelessWidget {
  const _Podium({required this.top, required this.board});

  final List<RankingRow> top;
  final String board;

  static const _gold = Color(0xFFE5A823);
  static const _silver = Color(0xFFB4B8BF);
  static const _bronze = Color(0xFFC9825A);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final still = HmModes.reduceMotion(context);
    Widget column(int place) {
      if (place > top.length) return const Expanded(child: SizedBox());
      final e = top[place - 1];
      final (colour, height) = switch (place) {
        1 => (_gold, 96.0),
        2 => (_silver, 72.0),
        _ => (_bronze, 52.0),
      };
      return Expanded(
        child: Semantics(
          key: Key('rankings-podium-$place'),
          label:
              'Rank ${e.rank}, ${e.displayName}${e.isMe ? ', you' : ''}, ${rankingValue(board, e.value)}',
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (place == 1) const HmMey(HmPic.meyCheer, size: 72),
              HmAvatar(
                avatarKey: e.avatarKey,
                name: e.displayName,
                size: place == 1 ? 64 : 52,
              ),
              const SizedBox(height: HmSpace.xs),
              Text(
                e.isMe ? '${e.displayName} (you)' : e.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
              Text(rankingValue(board, e.value), style: text.bodyMedium),
              const SizedBox(height: HmSpace.xs),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: still ? 1 : 0, end: 1),
                duration: HmMotion.progress,
                curve: HmMotion.spring,
                builder: (context, t, child) => Container(
                  height: height * t,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colour,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(HmRadius.md),
                    ),
                  ),
                  child: child,
                ),
                child: FittedBox(
                  child: Text(
                    '${e.rank}',
                    style: text.headlineMedium?.copyWith(
                      color: const Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [column(2), column(1), column(3)],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.board, this.pinned = false});

  final RankingRow entry;
  final String board;
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final e = entry;
    final mine = pinned || e.isMe;
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: HmCard(
        key: pinned
            ? const Key('rankings-me')
            : Key('rankings-row-${e.rank}-${e.displayName}'),
        color: mine ? context.tint(HmTint.amber) : null,
        highlighted: mine,
        padding: const EdgeInsets.symmetric(
          horizontal: HmSpace.lg,
          vertical: HmSpace.md,
        ),
        child: MergeSemantics(
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text('${e.rank}', style: text.titleMedium),
              ),
              HmAvatar(
                avatarKey: e.avatarKey,
                name: e.displayName,
                size: 40,
                ring: false,
              ),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Text(
                  e.isMe ? '${e.displayName} (you)' : e.displayName,
                  style: text.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                rankingValue(board, e.value),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
