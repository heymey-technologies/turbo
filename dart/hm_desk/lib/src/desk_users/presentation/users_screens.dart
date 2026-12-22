// Desk Users: a searchable list of learners and a read-only page for each one (what they are doing).
// Staff view only: email is masked until staff give a reason, every view and reveal is written to the audit log
// by the server, and an under-18 account shows no activity. Nothing here is invented: every number comes from the API.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/desk_kit.dart';
import '../../home/presentation/desk_ui.dart';

/// What staff typed and picked. Empty text and null mean "no filter".
typedef UsersFilters = ({
  String q,
  String track,
  String? plan,
  String? active,
  String sort,
});

const usersNoFilters = (
  q: '',
  track: '',
  plan: null,
  active: null,
  sort: 'last_active',
);

/// Loads one page of the list. Tests replace it.
typedef UsersFetch =
    Future<Map<String, dynamic>> Function(UsersFilters f, String? cursor);

final deskUsersFetchProvider = Provider<UsersFetch>(
  (ref) =>
      (f, cursor) => ref
          .read(hmApiProvider)
          .deskUsers(
            q: f.q.isEmpty ? null : f.q,
            track: f.track.isEmpty ? null : f.track.toUpperCase(),
            plan: f.plan,
            active: f.active,
            sort: f.sort,
            cursor: cursor,
          ),
);

final deskUserDetailProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).deskUser(id),
    );

/// Shows the email after staff gave a reason. Tests replace it.
typedef UsersReveal = Future<String?> Function(String id, String reason);

final deskUserRevealProvider = Provider<UsersReveal>(
  (ref) =>
      (id, reason) => ref.read(hmApiProvider).deskUserRevealEmail(id, reason),
);

const _planOptions = {'free': 'Free', 'pro': 'Pro'};
const _activeOptions = {
  '24h': 'Last 24 hours',
  '7d': 'Last 7 days',
  '30d': 'Last 30 days',
  'never': 'Never opened the app',
};
const _sortOptions = {'last_active': 'Last active', 'joined': 'Newest first'};

/// "Staff view. Access is logged." Shown on every Users screen.
class UsersBanner extends StatelessWidget {
  const UsersBanner({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Container(
      key: const Key('users-banner'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: DeskColors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(HmRadius.md),
        border: Border.all(color: DeskColors.amber.withValues(alpha: 0.5)),
      ),
      child: const Row(
        children: [
          Icon(Icons.visibility_outlined, size: 18, color: DeskColors.amber),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Staff view. Access is logged.',
              style: TextStyle(
                color: DeskColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// "10 Dec 2026" in India time.
String usersDay(String? iso) {
  final t = DateTime.tryParse(iso ?? '');
  if (t == null) return 'Unknown';
  final l = t.toUtc().add(const Duration(hours: 5, minutes: 30));
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${l.day} ${months[l.month - 1]} ${l.year}';
}

/// "3h 20m", "45m", "0m".
String usersMinutes(int minutes) {
  if (minutes < 60) return '${minutes}m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

String usersAgeBand(String band) => switch (band) {
  'under_18' => 'Under 18',
  '18_24' => '18 to 24',
  '25_34' => '25 to 34',
  '35_44' => '35 to 44',
  '45_plus' => '45 and over',
  _ => 'Not given',
};

Color _planColor(String plan) =>
    plan == 'pro' ? DeskColors.amber : DeskColors.muted;

// ================================================================ list

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final _scroll = ScrollController();
  UsersFilters _f = usersNoFilters;
  final _items = <Map<String, dynamic>>[];
  String? _cursor;
  bool _loading = true;
  bool _more = false;
  String? _error;
  String? _moreError;
  String? _open;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_near);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _near() {
    if (_scroll.hasClients &&
        _scroll.position.extentAfter < 400 &&
        _cursor != null &&
        !_more &&
        !_loading &&
        _moreError == null) {
      _loadMore();
    }
  }

  Future<void> _load() async {
    final gen = ++_gen;
    setState(() {
      _loading = true;
      _error = null;
      _moreError = null;
    });
    try {
      final page = await ref.read(deskUsersFetchProvider)(_f, null);
      if (!mounted || gen != _gen) return;
      setState(() {
        _items
          ..clear()
          ..addAll(deskItems(page));
        _cursor = page['nextCursor'] as String?;
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted || gen != _gen) return;
      setState(() {
        _error = deskError(e);
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    final cursor = _cursor;
    if (cursor == null || _more) return;
    final gen = _gen;
    setState(() {
      _more = true;
      _moreError = null;
    });
    try {
      final page = await ref.read(deskUsersFetchProvider)(_f, cursor);
      if (!mounted || gen != _gen) return;
      setState(() {
        _items.addAll(deskItems(page));
        _cursor = page['nextCursor'] as String?;
        _more = false;
      });
    } on Object catch (e) {
      if (!mounted || gen != _gen) return;
      setState(() {
        _moreError = deskError(e);
        _more = false;
      });
    }
  }

  void _set(UsersFilters f) {
    _f = f;
    _load();
  }

  bool get _filtered =>
      _f.q.isNotEmpty ||
      _f.track.isNotEmpty ||
      _f.plan != null ||
      _f.active != null;

  @override
  Widget build(BuildContext context) {
    final open = _open;
    if (open != null) {
      return UserDetailScreen(
        id: open,
        onBack: () => setState(() => _open = null),
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= DeskBreak.rail;
    final pad = EdgeInsets.fromLTRB(wide ? 28 : 14, 20, wide ? 28 : 14, 40);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: pad,
            children: [
              const Text(
                'Users',
                style: TextStyle(
                  color: DeskColors.text,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Everyone who uses the app. Open a learner to see what they are doing.',
                style: TextStyle(color: DeskColors.muted),
              ),
              const SizedBox(height: 14),
              const UsersBanner(),
              const SizedBox(height: 16),
              DeskFilterBar(
                onClear: _filtered ? () => _set(usersNoFilters) : null,
                children: [
                  DeskSearchField(
                    key: const Key('users-search'),
                    label: 'Name or email start',
                    width: 280,
                    initial: _f.q,
                    onChanged: (v) => _set((
                      q: v,
                      track: _f.track,
                      plan: _f.plan,
                      active: _f.active,
                      sort: _f.sort,
                    )),
                  ),
                  DeskSearchField(
                    key: const Key('users-track'),
                    label: 'Track code',
                    width: 170,
                    initial: _f.track,
                    onChanged: (v) => _set((
                      q: _f.q,
                      track: v,
                      plan: _f.plan,
                      active: _f.active,
                      sort: _f.sort,
                    )),
                  ),
                  DeskSelect<String>(
                    key: const Key('users-plan'),
                    label: 'Plan',
                    value: _f.plan,
                    options: _planOptions,
                    onChanged: (v) => _set((
                      q: _f.q,
                      track: _f.track,
                      plan: v,
                      active: _f.active,
                      sort: _f.sort,
                    )),
                  ),
                  DeskSelect<String>(
                    key: const Key('users-active'),
                    label: 'Active',
                    value: _f.active,
                    options: _activeOptions,
                    width: 220,
                    onChanged: (v) => _set((
                      q: _f.q,
                      track: _f.track,
                      plan: _f.plan,
                      active: v,
                      sort: _f.sort,
                    )),
                  ),
                  DeskSelect<String>(
                    key: const Key('users-sort'),
                    label: 'Sort',
                    value: _f.sort,
                    options: _sortOptions,
                    allLabel: 'Last active',
                    onChanged: (v) => _set((
                      q: _f.q,
                      track: _f.track,
                      plan: _f.plan,
                      active: _f.active,
                      sort: v ?? 'last_active',
                    )),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ..._body(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body() {
    if (_loading) return const [DeskLoading()];
    if (_error != null) {
      return [DeskState.error(message: _error!, onAction: _load)];
    }
    if (_items.isEmpty) {
      return [
        DeskState(
          message: _filtered
              ? 'No learner matches these filters.'
              : 'No learners yet.',
          actionLabel: _filtered ? 'Clear filters' : null,
          onAction: _filtered ? () => _set(usersNoFilters) : null,
        ),
      ];
    }
    return [
      for (final u in _items)
        _UserRow(user: u, onTap: () => setState(() => _open = '${u['id']}')),
      const SizedBox(height: 12),
      if (_more) const DeskLoading(),
      if (_moreError != null)
        DeskState.error(message: _moreError!, onAction: _loadMore)
      else if (_cursor != null && !_more)
        Center(
          child: DeskButton(
            key: const Key('users-load-more'),
            label: 'Load more',
            primary: false,
            onPressed: _loadMore,
          ),
        )
      else if (_cursor == null)
        Center(
          child: Text(
            '${_items.length} ${_items.length == 1 ? 'learner' : 'learners'} shown',
            style: const TextStyle(color: DeskColors.muted, fontSize: 13),
          ),
        ),
    ];
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.user, required this.onTap});
  final Map<String, dynamic> user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = '${user['displayName']}';
    final tracks = [
      for (final t in (user['tracks'] as List? ?? const [])) '$t',
    ];
    final plan = '${user['plan']}';
    final restricted = user['restricted'] == true;
    final last = user['lastActiveAt'] as String?;
    final lastText = restricted
        ? 'Activity hidden (under 18)'
        : last == null
        ? 'Never opened the app'
        : 'Active ${deskAgo(last)}';
    final trackText = tracks.isEmpty
        ? 'No track chosen yet'
        : tracks.join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label:
            '$name, ${plan == 'pro' ? 'Pro' : 'Free'}, $trackText, $lastText',
        excludeSemantics: true,
        child: InkWell(
          key: Key('user-${user['id']}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(HmRadius.md),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: DeskColors.surface,
              borderRadius: BorderRadius.circular(HmRadius.md),
              border: Border.all(color: DeskColors.border),
            ),
            child: Row(
              children: [
                HmAvatar(
                  avatarKey: user['avatarKey'] as String?,
                  name: name,
                  size: 44,
                  ring: false,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DeskColors.text,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        trackText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DeskColors.muted,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        lastText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DeskColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                DeskChip(
                  plan == 'pro' ? 'Pro' : 'Free',
                  color: _planColor(plan),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: DeskColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================================ detail

class UserDetailScreen extends ConsumerWidget {
  const UserDetailScreen({super.key, required this.id, required this.onBack});
  final String id;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(deskUserDetailProvider(id));
    final wide = MediaQuery.sizeOf(context).width >= DeskBreak.rail;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(deskUserDetailProvider(id)),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              wide ? 28 : 14,
              16,
              wide ? 28 : 14,
              40,
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('users-back'),
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('All users'),
                ),
              ),
              const UsersBanner(),
              const SizedBox(height: 16),
              ...detail.when(
                loading: () => const [DeskLoading()],
                error: (e, _) => [
                  DeskState.error(
                    message: deskError(e),
                    onAction: () => ref.invalidate(deskUserDetailProvider(id)),
                  ),
                ],
                data: (d) => _content(context, ref, d),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> d,
  ) {
    final profile = (d['profile'] as Map).cast<String, dynamic>();
    final activity = (d['activity'] as Map?)?.cast<String, dynamic>();
    final tracks = _listOf(d['tracks']);
    final squads = _listOf(d['squads']);
    final tickets = (d['tickets'] as Map?)?.cast<String, dynamic>() ?? const {};
    final restricted = profile['restricted'] == true;
    final lamps = (activity?['lamps'] as Map?)?.cast<String, dynamic>();
    final practice = (activity?['practice'] as Map?)?.cast<String, dynamic>();
    final mocks = (activity?['mocks'] as Map?)?.cast<String, dynamic>();
    final accuracy = practice?['accuracyPct'];
    return [
      _Header(profile: profile),
      if (restricted) ...[
        const SizedBox(height: 16),
        const DeskCard(
          key: Key('users-restricted'),
          child: Text(
            'This is an under-18 account. Activity, squads and progress are not shown to staff.',
            style: TextStyle(
              color: DeskColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
      if (activity != null) ...[
        const SizedBox(height: 16),
        DeskStatsRow([
          DeskStat(
            label: 'Study time',
            value: usersMinutes(deskInt(activity['totalStudyMinutes'])),
            icon: Icons.timer_outlined,
            sub: 'Focus timer, all time',
          ),
          DeskStat(
            label: 'Lamps lit',
            value: '${deskInt(lamps?['lit'])}',
            icon: Icons.lightbulb_outline_rounded,
            sub:
                '${deskInt(lamps?['gold'])} Gold, ${deskInt(lamps?['dimming']) + deskInt(lamps?['dim'])} dimming',
          ),
          DeskStat(
            label: 'Practice accuracy',
            value: accuracy is int ? '$accuracy%' : 'None yet',
            icon: Icons.check_circle_outline_rounded,
            sub: '${deskInt(practice?['answered'])} answered',
          ),
          DeskStat(
            label: 'Mocks taken',
            value: '${deskInt(mocks?['taken'])}',
            icon: Icons.fact_check_outlined,
          ),
          DeskStat(
            label: 'Active days',
            value: '${deskInt(activity['activeDays30'])}',
            icon: Icons.calendar_month_outlined,
            sub:
                'Last 30 days, ${deskInt(activity['currentStreak'])} in a row now',
          ),
        ]),
        const SizedBox(height: 20),
        DeskGrid(
          flex: const [3, 2],
          children: [
            DeskCard(
              title: 'Study time, last 14 days',
              subtitle: 'Minutes in the focus timer, by day (India time)',
              child: StudyBars(days: _listOf(activity['studyDays'])),
            ),
            _TracksCard(tracks: tracks),
          ],
        ),
        const SizedBox(height: 20),
        DeskGrid(
          flex: const [3, 2],
          children: [
            _TimelineCard(events: _listOf(activity['timeline'])),
            Column(
              children: [
                _MocksCard(recent: _listOf(mocks?['recent'])),
                const SizedBox(height: 20),
                _SquadsCard(squads: squads),
                const SizedBox(height: 20),
                _SupportCard(tickets: tickets),
                const SizedBox(height: 20),
                _EmailCard(id: id, masked: profile['maskedEmail'] as String?),
              ],
            ),
          ],
        ),
      ] else ...[
        const SizedBox(height: 20),
        DeskGrid(
          children: [
            _TracksCard(tracks: tracks),
            Column(
              children: [
                _SupportCard(tickets: tickets),
                const SizedBox(height: 20),
                _EmailCard(id: id, masked: profile['maskedEmail'] as String?),
              ],
            ),
          ],
        ),
      ],
    ];
  }
}

/// `{items}` style list from any dynamic value.
List<Map<String, dynamic>> _listOf(Object? v) => [
  for (final i in (v as List? ?? const []))
    if (i is Map) i.cast<String, dynamic>(),
];

class _Header extends StatelessWidget {
  const _Header({required this.profile});
  final Map<String, dynamic> profile;

  @override
  Widget build(BuildContext context) {
    final name = '${profile['displayName']}';
    final plan = '${profile['plan']}';
    final goal = profile['dailyGoalMinutes'];
    final last = profile['lastActiveAt'] as String?;
    final ends = profile['planEndsAt'] as String?;
    final facts = <(String, String)>[
      ('Joined', usersDay(profile['joinedAt'] as String?)),
      (
        'Last active',
        profile['restricted'] == true
            ? 'Hidden (under 18)'
            : last == null
            ? 'Never opened the app'
            : deskAgo(last),
      ),
      ('Age', usersAgeBand('${profile['ageBand']}')),
      (
        'Setup',
        switch ('${profile['onboarding']}') {
          'complete' => 'Finished',
          'track_pending' => 'Has not chosen a track',
          _ => 'Has not finished their profile',
        },
      ),
      ('Daily goal', goal is int ? usersMinutes(goal) : 'Not changed'),
      if (plan == 'pro' && ends != null) ('Pro until', usersDay(ends)),
    ];
    return DeskCard(
      key: const Key('users-header'),
      child: Wrap(
        spacing: 18,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          HmAvatar(
            avatarKey: profile['avatarKey'] as String?,
            name: name,
            size: 72,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 220, maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: DeskColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    DeskChip(
                      plan == 'pro' ? 'Pro' : 'Free',
                      color: _planColor(plan),
                    ),
                    if (profile['isGuest'] == true)
                      const DeskChip('Guest', color: DeskColors.muted),
                    if (profile['restricted'] == true)
                      const DeskChip('Under 18', color: DeskColors.danger),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 24,
                  runSpacing: 8,
                  children: [
                    for (final f in facts)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.$1,
                            style: const TextStyle(
                              color: DeskColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            f.$2,
                            style: const TextStyle(
                              color: DeskColors.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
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

/// A 14-bar chart of minutes per day. Each bar is announced to screen readers with its day and minutes.
class StudyBars extends StatelessWidget {
  const StudyBars({super.key, required this.days});
  final List<Map<String, dynamic>> days;

  @override
  Widget build(BuildContext context) {
    final peak = days.fold<int>(
      0,
      (m, d) => deskInt(d['minutes']) > m ? deskInt(d['minutes']) : m,
    );
    final total = days.fold<int>(0, (s, d) => s + deskInt(d['minutes']));
    if (days.isEmpty || total == 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Text(
          'No focus-timer study in the last 14 days.',
          key: Key('users-study-empty'),
          style: TextStyle(
            color: DeskColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${usersMinutes(total)} in 14 days, best day ${usersMinutes(peak)}',
          style: const TextStyle(color: DeskColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final d in days)
                Expanded(
                  child: Semantics(
                    label:
                        '${usersDayShort('${d['day']}')}: ${usersMinutes(deskInt(d['minutes']))}',
                    excludeSemantics: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: deskInt(d['minutes']) == 0
                                    ? 0.02
                                    : (deskInt(d['minutes']) / peak).clamp(
                                        0.04,
                                        1.0,
                                      ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: deskInt(d['minutes']) == 0
                                        ? DeskColors.border
                                        : DeskColors.amber,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${int.tryParse('${d['day']}'.substring(8)) ?? ''}',
                              style: const TextStyle(
                                color: DeskColors.muted,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "8 Dec" from `2026-12-08`.
String usersDayShort(String day) {
  final p = day.split('-');
  if (p.length != 3) return day;
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final m = int.tryParse(p[1]) ?? 1;
  return '${int.tryParse(p[2]) ?? ''} ${months[(m - 1).clamp(0, 11)]}';
}

class _TracksCard extends StatelessWidget {
  const _TracksCard({required this.tracks});
  final List<Map<String, dynamic>> tracks;

  @override
  Widget build(BuildContext context) => DeskCard(
    title: 'Tracks and progress',
    child: tracks.isEmpty
        ? const Text(
            'No track chosen yet.',
            style: TextStyle(
              color: DeskColors.muted,
              fontWeight: FontWeight.w700,
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final t in tracks) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${t['examCode']}',
                        style: const TextStyle(
                          color: DeskColors.text,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (t['isMain'] == true)
                      const DeskChip('Main', color: DeskColors.success),
                  ],
                ),
                const SizedBox(height: 4),
                _readiness((t['readiness'] as Map?)?.cast<String, dynamic>()),
                const SizedBox(height: 14),
              ],
            ],
          ),
  );

  Widget _readiness(Map<String, dynamic>? r) {
    if (r == null) {
      return const Text(
        'No readiness saved yet.',
        style: TextStyle(color: DeskColors.muted, fontSize: 13),
      );
    }
    String pct(Object? v) => v is int ? '$v%' : 'not enough data';
    return Text(
      'Readiness: ${'${r['label']}'.replaceAll('_', ' ')} (${usersDayShort('${r['day']}')}). '
      'Coverage ${pct(r['coverage'])}, memory ${pct(r['memory'])}, exam practice ${pct(r['examPerformance'])}, speed ${pct(r['speed'])}. '
      'Lit ${deskInt(r['litPct'])}%, Steady ${deskInt(r['steadyPct'])}%, Gold ${deskInt(r['goldPct'])}%.',
      style: const TextStyle(
        color: DeskColors.muted,
        fontSize: 13,
        height: 1.4,
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.events});
  final List<Map<String, dynamic>> events;

  static IconData _icon(String kind) => switch (kind) {
    'lesson_done' => Icons.menu_book_outlined,
    'lit_pass' || 'gold' || 'relight' => Icons.lightbulb_rounded,
    'lit_fail' || 'recall_fail' => Icons.replay_rounded,
    'recall_pass' => Icons.check_circle_outline_rounded,
    'practice' => Icons.edit_note_rounded,
    'mock' => Icons.fact_check_outlined,
    'post' => Icons.dynamic_feed_outlined,
    'squad_join' => Icons.groups_outlined,
    'purchase' => Icons.payments_outlined,
    _ => Icons.login_rounded,
  };

  @override
  Widget build(BuildContext context) => DeskCard(
    key: const Key('users-timeline'),
    title: 'Recent activity',
    subtitle: 'The last ${events.length} things they did',
    child: events.isEmpty
        ? const Text(
            'Nothing yet.',
            style: TextStyle(
              color: DeskColors.muted,
              fontWeight: FontWeight.w700,
            ),
          )
        : Column(
            children: [
              for (final e in events)
                DeskRow(
                  leading: Icon(
                    _icon('${e['kind']}'),
                    size: 20,
                    color: DeskColors.amber,
                  ),
                  title: '${e['label']}',
                  subtitle: deskIst('${e['at']}'),
                  trailing: deskAgo('${e['at']}'),
                ),
            ],
          ),
  );
}

class _MocksCard extends StatelessWidget {
  const _MocksCard({required this.recent});
  final List<Map<String, dynamic>> recent;

  @override
  Widget build(BuildContext context) => DeskCard(
    title: 'Mocks',
    child: recent.isEmpty
        ? const Text(
            'No finished mocks.',
            style: TextStyle(
              color: DeskColors.muted,
              fontWeight: FontWeight.w700,
            ),
          )
        : Column(
            children: [
              for (final m in recent)
                DeskRow(
                  title: '${m['title']}',
                  subtitle: usersDay(m['submittedAt'] as String?),
                  trailing: m['scorePct'] is int
                      ? '${m['scorePct']}%'
                      : 'No score',
                ),
            ],
          ),
  );
}

class _SquadsCard extends StatelessWidget {
  const _SquadsCard({required this.squads});
  final List<Map<String, dynamic>> squads;

  @override
  Widget build(BuildContext context) => DeskCard(
    title: 'Squads',
    subtitle: 'Names only. Chat is never shown here.',
    child: squads.isEmpty
        ? const Text(
            'Not in a squad.',
            style: TextStyle(
              color: DeskColors.muted,
              fontWeight: FontWeight.w700,
            ),
          )
        : Column(
            children: [
              for (final s in squads)
                DeskRow(
                  title: '${s['name']}',
                  subtitle: 'Joined ${usersDay(s['joinedAt'] as String?)}',
                  trailing: '${s['role']}',
                ),
            ],
          ),
  );
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({required this.tickets});
  final Map<String, dynamic> tickets;

  @override
  Widget build(BuildContext context) {
    final total = deskInt(tickets['total']);
    final open = deskInt(tickets['open']);
    return DeskCard(
      title: 'Support tickets',
      child: Text(
        total == 0 ? 'None.' : '$total in all, $open open.',
        key: const Key('users-tickets'),
        style: const TextStyle(
          color: DeskColors.text,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// The email stays masked until staff give a reason. The server writes the reveal to the audit log.
class _EmailCard extends ConsumerStatefulWidget {
  const _EmailCard({required this.id, required this.masked});
  final String id;
  final String? masked;

  @override
  ConsumerState<_EmailCard> createState() => _EmailCardState();
}

class _EmailCardState extends ConsumerState<_EmailCard> {
  String? _email;
  bool _busy = false;

  Future<void> _reveal() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _ReasonDialog(),
    );
    if (reason == null || !mounted) return;
    final toast = HmToast.of(context);
    setState(() => _busy = true);
    try {
      final e = await ref.read(deskUserRevealProvider)(widget.id, reason);
      if (mounted) setState(() => _email = e ?? 'No email on this account');
    } on Object catch (e) {
      toast.show(deskError(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final masked = widget.masked;
    final canReveal = ref.watch(deskCanRevealEmailProvider);
    return DeskCard(
      title: 'Email',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _email ?? masked ?? 'No email on this account',
            key: const Key('users-email'),
            style: const TextStyle(
              color: DeskColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            canReveal
                ? 'Showing an email needs a reason and is recorded in the audit log.'
                : 'Your role sees the masked email only. Support and Admin can show it.',
            key: const Key('users-email-note'),
            style: const TextStyle(color: DeskColors.muted, fontSize: 12),
          ),
          if (canReveal && _email == null && masked != null) ...[
            const SizedBox(height: 10),
            DeskButton(
              key: const Key('users-reveal'),
              label: 'Reveal email',
              icon: Icons.visibility_outlined,
              primary: false,
              busy: _busy,
              onPressed: _busy ? null : _reveal,
            ),
          ],
        ],
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ok = _c.text.trim().length >= 5 && !_c.text.contains('@');
    return AlertDialog(
      title: const Text('Why do you need this email?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your reason is saved in the audit log with your name.'),
            const SizedBox(height: 12),
            TextField(
              key: const Key('users-reveal-reason'),
              controller: _c,
              autofocus: true,
              maxLength: 300,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(
                labelText: 'Reason (at least 5 characters)',
                helperText: 'Do not type an email address here.',
                errorText: _c.text.contains('@')
                    ? 'Remove the email address.'
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('users-reveal-confirm'),
          onPressed: ok
              ? () => Navigator.of(context).pop(_c.text.trim())
              : null,
          child: const Text('Show email'),
        ),
      ],
    );
  }
}
