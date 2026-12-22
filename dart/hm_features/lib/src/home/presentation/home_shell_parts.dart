import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../feed/application/feed_controller.dart';
import '../../feed/presentation/feed_screens.dart';
import '../../profile/application/profile_controller.dart';
import '../../limits/pro_promo.dart';
import '../../progress/application/progress_controller.dart';
import '../../shell/shell_chrome.dart';
import '../../store/application/cosmetics_controller.dart';
import '../../store/application/store_controller.dart';

/// This week's study time, for the side sheet.
final weekFocusProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).focusStats('week'),
);

/// The app top bar (plan v2 §4): my photo (opens the side sheet), search, chat with its unread count. The shell
/// keeps it fixed on every main tab; on Today it hides while scrolling down (release 2.1).
class HomeTopBar extends ConsumerWidget {
  const HomeTopBar({
    super.key,
    required this.onOpenSheet,
    required this.onOpenSearch,
    required this.onOpenChat,
    this.onOpenAlertSettings,
    this.onOpenPro,
  });

  /// Opens the Pro screen from the quiet "Pro" chip. The chip shows for free adult learners only; null hides it.
  final VoidCallback? onOpenPro;

  final VoidCallback onOpenSheet;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenChat;

  /// Shown between search and chat on the Alerts tab only.
  final VoidCallback? onOpenAlertSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.sm,
        HmSpace.sm,
        HmSpace.sm,
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Open your profile and settings',
            child: InkWell(
              key: const Key('home-avatar'),
              customBorder: const CircleBorder(),
              onTap: onOpenSheet,
              child: HmAvatar(
                avatarKey: me?.avatarKey,
                name: me?.nickname ?? '',
                size: 40,
                ring: false,
              ),
            ),
          ),
          if (onOpenPro != null) ProTopBarChip(onOpen: onOpenPro!),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Semantics(
              button: true,
              label: 'Search learners and posts',
              child: InkWell(
                key: const Key('home-search'),
                borderRadius: BorderRadius.circular(HmRadius.pill),
                onTap: onOpenSearch,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: HmSpace.md),
                  decoration: BoxDecoration(
                    color: p.surface2,
                    borderRadius: BorderRadius.circular(HmRadius.pill),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: p.textMuted),
                      const SizedBox(width: HmSpace.sm),
                      Expanded(
                        child: Text(
                          'Search',
                          style: text.bodyLarge?.copyWith(color: p.textMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (onOpenAlertSettings != null)
            IconButton(
              key: const Key('alerts-open-settings'),
              tooltip: 'Alert settings',
              icon: const Icon(Icons.tune_rounded),
              onPressed: onOpenAlertSettings,
            ),
          Builder(
            builder: (context) {
              final unread = ref.watch(badgesProvider.select((b) => b.chats));
              return IconButton(
                key: const Key('home-chat'),
                tooltip: hmBadgeLabel('Chats', unread),
                icon: HmCountBadge(
                  key: const Key('home-chat-badge'),
                  count: unread,
                  child: const HmIcon(HmIconName.message, active: true),
                ),
                onPressed: onOpenChat,
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Where the side sheet's links go. Null hides a link.
class SideSheetLinks {
  const SideSheetLinks({
    this.onProfile,
    this.onStats,
    this.onPlan,
    this.onSubscription,
    this.onReceipts,
    this.onSaved,
    this.onGroups,
    this.onInvite,
    this.onInstitute,
    this.onTrophies,
    this.onRankings,
    this.onSettings,
    this.onNotifications,
    this.onHelp,
    this.onLogout,
  });

  final VoidCallback? onProfile;
  final VoidCallback? onStats;
  final VoidCallback? onPlan;
  final VoidCallback? onSubscription;
  final VoidCallback? onReceipts;
  final VoidCallback? onSaved;
  final VoidCallback? onGroups;

  /// Invite friends (plan v2 Phase 4).
  final VoidCallback? onInvite;

  /// Join with an institute code, or see my institute (plan v2 Phase 8).
  final VoidCallback? onInstitute;
  final VoidCallback? onTrophies;
  final VoidCallback? onRankings;
  final VoidCallback? onSettings;
  final VoidCallback? onNotifications;
  final VoidCallback? onHelp;
  final VoidCallback? onLogout;
}

/// The profile side sheet (plan v2 §4): who I am, this week's numbers, then where to go. Replaces the Me tab.
class ProfileSideSheet extends ConsumerWidget {
  const ProfileSideSheet({super.key, required this.links});

  final SideSheetLinks links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final progress = ref.watch(myProgressProvider).value;
    final week = ref.watch(weekFocusProvider).value;
    final isPro = ref.watch(isProProvider);
    final showFreePro = ref.watch(proPromoAllowedProvider);
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final name = (me?.nickname?.trim().isNotEmpty ?? false)
        ? me!.nickname!.trim()
        : 'Learner';
    final hours = ((week?['focusSeconds'] as num?) ?? 0) / 3600;
    void go(VoidCallback? f) {
      Navigator.of(context).pop();
      f?.call();
    }

    Widget link(IconData icon, String label, VoidCallback? f, {Key? key}) =>
        f == null
        ? const SizedBox.shrink()
        : ListTile(
            key: key,
            leading: Icon(icon),
            title: Text(label),
            onTap: () => go(f),
          );

    return Drawer(
      width: MediaQuery.sizeOf(context).width * 0.84,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            InkWell(
              key: const Key('sheet-profile'),
              onTap: () => go(links.onProfile),
              child: Container(
                key: const Key('sheet-banner'),
                decoration: BoxDecoration(
                  color: context.tint(HmTint.amber),
                  gradient: ref
                      .watch(myAvatarDecorProvider)
                      ?.background
                      ?.softGradient(),
                ),
                padding: const EdgeInsets.all(HmSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        HmAvatar(
                          avatarKey: me?.avatarKey,
                          name: name,
                          size: 64,
                          frame: ref.watch(myFrameColoursProvider),
                          decor: ref.watch(myAvatarDecorProvider),
                        ),
                        const Spacer(),
                        if (isPro)
                          const HmTag(
                            label: 'Pro',
                            icon: Icons.workspace_premium_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: HmSpace.md),
                    Text(
                      name,
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (progress != null)
                      Text(
                        'Level ${progress.level} · ${progress.xp} XP',
                        style: text.bodyMedium,
                      ),
                    const SizedBox(height: HmSpace.xs),
                    Text(
                      'View profile',
                      style: text.labelLarge?.copyWith(
                        color: p.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(HmSpace.md),
              child: Row(
                children: [
                  _Metric(
                    label: 'Study this week',
                    value: '${hours.toStringAsFixed(hours < 10 ? 1 : 0)} h',
                  ),
                  _Metric(label: 'Points', value: '${progress?.points ?? 0}'),
                  _Metric(
                    label: 'Trophies',
                    value: '${progress?.trophies.length ?? 0}',
                  ),
                ],
              ),
            ),
            if (progress != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(HmRadius.pill),
                  child: LinearProgressIndicator(
                    value: progress.levelFraction,
                    minHeight: 8,
                  ),
                ),
              ),
            if (links.onSubscription != null && (isPro || showFreePro))
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HmSpace.lg,
                  HmSpace.md,
                  HmSpace.lg,
                  0,
                ),
                child: _SheetProCard(
                  isPro: isPro,
                  onTap: () => go(links.onSubscription),
                ),
              ),
            const Divider(height: HmSpace.xl),
            link(Icons.bar_chart_rounded, 'My study stats', links.onStats),
            link(Icons.event_note_rounded, 'My plan', links.onPlan),
            link(Icons.groups_rounded, 'Groups', links.onGroups),
            link(
              Icons.leaderboard_outlined,
              'Rankings',
              links.onRankings,
              key: const Key('sheet-rankings'),
            ),
            link(
              Icons.person_add_alt_1_rounded,
              'Invite friends',
              links.onInvite,
              key: const Key('side-invite'),
            ),
            link(
              Icons.school_outlined,
              'Join with institute code',
              links.onInstitute,
              key: const Key('side-institute'),
            ),
            link(
              Icons.emoji_events_outlined,
              'Trophies and leaderboard',
              links.onTrophies,
            ),
            link(Icons.bookmark_border_rounded, 'Saved posts', links.onSaved),
            link(Icons.receipt_long_outlined, 'Receipts', links.onReceipts),
            const Divider(),
            link(
              Icons.settings_outlined,
              'Settings and privacy',
              links.onSettings,
            ),
            link(
              Icons.notifications_none_rounded,
              'Notifications',
              links.onNotifications,
            ),
            link(Icons.help_outline_rounded, 'Help and appeals', links.onHelp),
            link(Icons.logout_rounded, 'Log out', links.onLogout),
            const SizedBox(height: HmSpace.lg),
          ],
        ),
      ),
    );
  }
}

/// The compact Pro card under the learner's name. Free: one honest line and "See Pro". Pro: "Your Pro plan".
class _SheetProCard extends StatelessWidget {
  const _SheetProCard({required this.isPro, required this.onTap});

  final bool isPro;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: isPro
          ? ProPromoCopy.yourPlan
          : 'HeyMey Pro. ${ProPromoCopy.sideLine}',
      excludeSemantics: true,
      child: InkWell(
        key: const Key('sheet-pro'),
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.all(HmSpace.md),
          decoration: BoxDecoration(
            color: p.surface2,
            borderRadius: BorderRadius.circular(HmRadius.md),
          ),
          child: Row(
            children: [
              Icon(Icons.workspace_premium_outlined, color: p.primaryText),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPro ? ProPromoCopy.yourPlan : ProPromoCopy.title,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      isPro ? ProPromoCopy.yourPlanLine : ProPromoCopy.sideLine,
                      style: text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: HmSpace.sm),
              Text(
                isPro ? 'Open' : ProPromoCopy.seePro,
                style: text.labelLarge?.copyWith(
                  color: p.primaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(label, style: text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// The + button's sheet: everything a learner can start.
Future<void> showCreateSheet(
  BuildContext context, {
  required void Function(String kind) onWrite,
  VoidCallback? onFocus,
  VoidCallback? onGroup,
  VoidCallback? onRoom,
  VoidCallback? onMock,
  VoidCallback? onPractice,
  VoidCallback? onPapers,
  VoidCallback? onCurrentAffairs,
}) => showHmSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (sheet) {
    void go(VoidCallback f) {
      Navigator.of(sheet).pop();
      f();
    }

    final items = <(IconData, String, String, VoidCallback)>[
      (
        Icons.edit_note_rounded,
        'Write a post',
        'A tip, a win, what you studied',
        () => onWrite('text'),
      ),
      (
        Icons.help_outline_rounded,
        'Ask a doubt',
        'Mates answer; Pro adds AI help',
        () => onWrite('doubt'),
      ),
      (
        Icons.quiz_outlined,
        'Post a question',
        'Challenge your mates',
        () => onWrite('question'),
      ),
      if (onFocus != null)
        (
          Icons.timer_outlined,
          'Study',
          'Solo timer or a study room with mates',
          onFocus,
        ),
      if (onPractice != null)
        (
          Icons.bolt_rounded,
          'Quick practice',
          '10 questions, 5 minutes',
          onPractice,
        ),
      if (onMock != null)
        (
          Icons.fact_check_outlined,
          'Take a mock test',
          'Exam Hall, timed',
          onMock,
        ),
      if (onRoom != null)
        (
          Icons.video_call_outlined,
          'Start a study room',
          'Study on camera with up to 5 others',
          onRoom,
        ),
      if (onPapers != null)
        (
          Icons.description_outlined,
          'Question papers',
          'Official past papers and answer keys',
          onPapers,
        ),
      if (onCurrentAffairs != null)
        (
          Icons.newspaper_rounded,
          'Current affairs',
          'The news that matters for your exam',
          onCurrentAffairs,
        ),
      if (onGroup != null)
        (
          Icons.group_add_outlined,
          'Start a study group',
          'Invite your mates',
          onGroup,
        ),
    ];
    // Scrolls, so the last row ("Start a study group") is never cut off on a short phone or at 200% text.
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (icon, title, sub, f) in items)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: context.tint(HmTint.amber),
                  child: Icon(icon),
                ),
                title: Text(title),
                subtitle: Text(sub),
                onTap: () => go(f),
              ),
            const SizedBox(height: HmSpace.sm),
          ],
        ),
      ),
    );
  },
);

/// One-time story cards (plan v2 §4): three short panels with Mey that explain a screen and how it helps.
/// Shown once per screen per device; replayable from Help. Never blocks: Skip is always there.
class StoryStep {
  const StoryStep(this.pic, this.title, this.body);
  final HmPic pic;
  final String title;
  final String body;
}

abstract final class Stories {
  static const today = [
    StoryStep(
      HmPic.meyWave,
      'This is Today',
      'Your next study step is at the top. Do it and the rest of the day gets easier.',
    ),
    StoryStep(
      HmPic.meySquad,
      'Learn with mates',
      'For you shows posts from learners preparing for your exam. Mates shows people you follow.',
    ),
    StoryStep(
      HmPic.meyCheer,
      'Ask, help, grow',
      'Post a doubt with the + button. Answering others is one of the best ways to remember.',
    ),
  ];
  static const map = [
    StoryStep(
      HmPic.meyHoldLamp,
      'Your Study Map',
      'Every topic of your syllabus is a lamp. Read the lesson, pass the check, and it lights.',
    ),
    StoryStep(
      HmPic.meyThink,
      'Lamps fade',
      'Memory fades too. A dim lamp means it is time to relight it with a quick recall.',
    ),
    StoryStep(
      HmPic.meyWow,
      'Go for Gold',
      'Pass the later checks and a lamp turns Gold: you really know it.',
    ),
  ];
  static const play = [
    StoryStep(
      HmPic.meyWink,
      'Play to learn',
      'Games use real questions. Prizes are Points, XP and cosmetics only. Odds are always shown.',
    ),
    StoryStep(
      HmPic.meyFired,
      'No money, ever',
      'Nothing here costs money to play and nothing pays out money.',
    ),
  ];
  static const plan = [
    StoryStep(
      HmPic.meyCalendar,
      'One step at a time',
      'Your next step is at the top. Do it, tap Done, and the next one is ready. Later days wait under See all.',
    ),
  ];
  static const create = [
    StoryStep(
      HmPic.meyPencil,
      'Ask or share',
      'Write a doubt or a study note. People preparing for your exam can reply. Keep it about studying.',
    ),
  ];
  static const profile = [
    StoryStep(
      HmPic.meyProud,
      'This is you',
      'Your level, trophies and progress live here. Settings, privacy and Help are one tap away.',
    ),
  ];
  static const alerts = [
    StoryStep(
      HmPic.meyBell,
      'Never miss a date',
      'Exam notifications, admit cards and results from official sources, checked by our team.',
    ),
  ];
  static const litCheck = [
    StoryStep(
      HmPic.meyThink,
      'Your first Lit check',
      'A Lit check is a few quick questions on what you just read. Get them right and the lamp for that topic lights.',
    ),
    StoryStep(
      HmPic.meyCheer,
      'What comes next',
      'The lamp dims slowly if you stop revising, and a short recall check lights it again. Missing a day resets nothing.',
    ),
  ];
  static const focus = [
    StoryStep(
      HmPic.meyCalendar,
      'Focus timer',
      'Pick a subject and a time. On Android, HeyMey can block distracting apps until you finish.',
    ),
    StoryStep(
      HmPic.meyCheer,
      'See your hours',
      'Every session adds to your stats and your group\'s hours board.',
    ),
  ];
}

class StoryCoach extends ConsumerStatefulWidget {
  const StoryCoach({
    super.key,
    required this.id,
    required this.steps,
    required this.child,
    this.after,
  });

  /// Stored once seen, e.g. 'today'.
  final String id;

  /// A storage key that must be set before this story shows. Used when a bigger guide owns the
  /// first visit: the story waits until the guide has been shown.
  final String? after;
  final List<StoryStep> steps;
  final Widget child;

  static Future<void> reset(SecureKeyValue kv, String id) =>
      kv.delete('hm-story-$id');

  @override
  ConsumerState<StoryCoach> createState() => _StoryCoachState();
}

class _StoryCoachState extends ConsumerState<StoryCoach> {
  bool _checked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_checked) return;
    _checked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
  }

  Future<void> _maybeShow() async {
    final kv = ref.read(secureKeyValueProvider);
    final key = 'hm-story-${widget.id}';
    final after = widget.after;
    if (after != null && await kv.read(after) == null) return;
    if (await kv.read(key) != null || !mounted) return;
    await kv.write(key, '1');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _StoryDialog(steps: widget.steps),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _StoryDialog extends StatefulWidget {
  const _StoryDialog({required this.steps});
  final List<StoryStep> steps;

  @override
  State<_StoryDialog> createState() => _StoryDialogState();
}

class _StoryDialogState extends State<_StoryDialog> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.steps[_i];
    final last = _i == widget.steps.length - 1;
    final text = Theme.of(context).textTheme;
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(HmSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: HmMey(s.pic, key: ValueKey(_i), size: 140),
            ),
            const SizedBox(height: HmSpace.md),
            Text(
              s.title,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HmSpace.sm),
            Text(s.body, style: text.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: HmSpace.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var j = 0; j < widget.steps.length; j++)
                  Container(
                    width: j == _i ? 18 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: j == _i ? context.hm.primary : context.hm.outline,
                      borderRadius: BorderRadius.circular(HmRadius.pill),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: HmSpace.lg),
            Row(
              children: [
                TextButton(
                  key: const Key('story-skip'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Skip'),
                ),
                const Spacer(),
                FilledButton(
                  key: const Key('story-next'),
                  onPressed: () =>
                      last ? Navigator.of(context).pop() : setState(() => _i++),
                  child: Text(last ? 'Got it' : 'Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Today with the feed (plan v2): top bar, the study tiles, then sticky For you / Mates tabs over an endless list.
class TodayFeedScroll extends ConsumerStatefulWidget {
  const TodayFeedScroll({
    super.key,
    required this.topBar,
    required this.children,
    this.onWritePost,
  });

  final Widget topBar;
  final List<Widget> children;
  final VoidCallback? onWritePost;

  @override
  ConsumerState<TodayFeedScroll> createState() => _TodayFeedScrollState();
}

class _TodayFeedScrollState extends ConsumerState<TodayFeedScroll> {
  FeedTab _tab = FeedTab.forYou;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return RefreshIndicator(
      onRefresh: () =>
          ref.read(feedControllerProvider(_tab).notifier).refresh(),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: widget.topBar),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              HmSpace.lg,
              0,
              HmSpace.lg,
              HmSpace.lg,
            ),
            sliver: SliverList.list(children: widget.children),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabsHeader(
              color: p.background,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: HmSpace.lg,
                  vertical: HmSpace.xs,
                ),
                child: SegmentedButton<FeedTab>(
                  key: const Key('feed-tabs'),
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: FeedTab.forYou,
                      label: Text('For you'),
                    ),
                    ButtonSegment(value: FeedTab.mates, label: Text('Mates')),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (v) => setState(() => _tab = v.first),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: HmSpace.sm)),
          FeedSliver(tab: _tab, onWrite: widget.onWritePost),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader({required this.child, required this.color});
  final Widget child;
  final Color color;

  @override
  double get minExtent => 60;
  @override
  double get maxExtent => 60;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: color,
    child: Center(child: child),
  );

  @override
  bool shouldRebuild(_TabsHeader old) =>
      old.child != child || old.color != color;
}
