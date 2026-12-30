import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/home_shell_parts.dart';
import '../../common/ports.dart';
import '../../engage/application/analytics.dart';
import '../../engage/application/engage_providers.dart';
import '../../engage/domain/next_action.dart';
import '../../engage/presentation/next_action_hero.dart';
import '../../growth/growth.dart';
import '../../plan/application/plan_controller.dart';
import '../../plan/domain/plan_models.dart';
import '../../plan/presentation/rank_bar.dart';
import '../../practice/domain/practice_models.dart' show rankUpSubtitle;
import '../../profile/application/profile_controller.dart';
import '../../study_map/application/study_providers.dart';
import '../../tracks/tracks.dart';
import '../../play/presentation/flame_dash_card.dart';
import '../../progress/presentation/chest_card.dart';
import '../application/today_more_open.dart';
import 'today_tiles.dart';
import 'weekly_goals_card.dart';

/// Today (§10.5, §10.6 Today, INT-002-S12): rank badge + XP bar, one big Today Card, "Relight N · M min",
/// pocket sessions, then the Study Map, My Plan and the Exam Hall.
///
/// Calm Mode (§10.7, INT-002-S19): only the Today Card, Study and Relight, with slightly bigger text. The
/// rank bar and pocket sessions are hidden; switching Calm off brings them back with no data change.
class TodayTab extends ConsumerWidget {
  static bool _firstOpenSent = false;

  const TodayTab({
    super.key,
    required this.onOpenStudyMap,
    this.onOpenExamHall,
    this.onOpenFocus,
    this.onOpenPapers,
    this.onOpenPlan,
    this.onSetUpPlan,
    this.onStartItem,
    this.onOpenRelight,
    this.onStartPocket,
    this.onOpenInvite,
    this.topBar,
    this.onWritePost,
    this.onOpenLeaderboard,
    this.onOpenReadiness,
    this.onOpenAlerts,
    this.onOpenProfile,
  });

  final VoidCallback onOpenStudyMap;

  /// BOLT-0117: the readiness tile, the exam-alert tile and the avatar open these.
  final VoidCallback? onOpenReadiness;
  final VoidCallback? onOpenAlerts;
  final VoidCallback? onOpenProfile;

  /// Opens the Invite screen (plan v2 Phase 4) from the Today invite tile.
  final VoidCallback? onOpenInvite;

  /// Plan v2 home: the top bar (photo, search, chat). When set, Today ends with the For you / Mates feed.
  final Widget? topBar;

  /// Opens the composer from an empty feed.
  final VoidCallback? onWritePost;

  /// BOLT-0113: shows the XP / level + check-in card when set; opens the weekly leaderboard.
  final VoidCallback? onOpenLeaderboard;

  /// Opens the Exam Hall (§10.6). Hidden when null.
  final VoidCallback? onOpenExamHall;

  /// Opens the Study Timer (BOLT-0134). Hidden when null.
  final VoidCallback? onOpenFocus;

  /// Opens previous year question papers (BOLT-0136). Hidden when null.
  final VoidCallback? onOpenPapers;

  /// Opens My Plan. Hidden when null.
  final VoidCallback? onOpenPlan;

  /// Opens plan setup when the user has no plan yet.
  final VoidCallback? onSetUpPlan;

  /// Starts the Today Card's item (the router decides where it goes).
  final ValueChanged<PlanItemView>? onStartItem;
  final VoidCallback? onOpenRelight;

  /// Starts a pocket session of N minutes (§19.2 Q15).
  final ValueChanged<int>? onStartPocket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_firstOpenSent) {
      _firstOpenSent = true;
      Future.microtask(
        () => trackOnce(ref, 'first_open', 'first_open', {'screen': 'today'}),
      );
    }
    final calm = ref.watch(meProvider).value?.calmMode ?? false;
    final today = onStartItem == null ? null : ref.watch(todayViewProvider);
    if (onStartItem != null) {
      // Rank up (§5.2): a short celebration when the server reports a higher level. HmCelebration
      // itself stays silent in Calm Mode, Lite Mode and with reduce motion (§10.7, §10.8).
      ref.listen(todayViewProvider, (prev, next) {
        final before = prev?.value?.rank.level;
        final after = next.value?.rank;
        if (!calm && before != null && after != null && after.level > before) {
          // The full-screen level-up moment (plan v2 section 5). It skips itself in Calm Mode
          // and shows still under Lite Mode or reduce motion.
          HmLevelUp.show(
            context,
            level: after.level,
            title: after.title,
            note: rankUpSubtitle(after.title, after.note),
            unlocked: ['Your new title: ${after.title}'],
          );
        }
      });
    }
    final next = onStartItem == null ? null : ref.watch(nextActionsProvider);
    final body = TodayBody(
      moreInitiallyOpen: ref.watch(todayMoreOpenProvider).value ?? false,
      today: today,
      next: next,
      onOpenNext: (a) => ref.read(routeOpenerProvider)(context, a.route),
      calm: calm,
      onOpenStudyMap: onOpenStudyMap,
      onOpenExamHall: onOpenExamHall,
      onOpenFocus: onOpenFocus,
      onOpenPapers: onOpenPapers,
      onOpenPlan: onOpenPlan,
      onSetUpPlan: onSetUpPlan,
      onStartItem: onStartItem,
      onOpenRelight: onOpenRelight,
      onStartPocket: onStartPocket,
      onOpenInvite: onOpenInvite,
      topBar: topBar,
      onWritePost: onWritePost,
      live: onOpenLeaderboard != null,
      onOpenLeaderboard: onOpenLeaderboard,
      onOpenReadiness: onOpenReadiness,
      onOpenAlerts: onOpenAlerts,
      onOpenProfile: onOpenProfile,
      onMarkDone: (item) => ref
          .read(planControllerProvider.notifier)
          .mark(item, PlanItemStatusView.done),
      onRetry: () => ref.invalidate(todayProvider),
      needsExam:
          ref.watch(mainExamCodeProvider).hasValue &&
          ref.watch(mainExamCodeProvider).value == null,
      pausedNotice: ref.watch(pausedExamNoticeProvider),
      onChooseExam: () => openExamPicker(context, ref),
    );
    if (!calm) return body;
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(
        textScaler: TextScaler.linear(
          (mq.textScaler.scale(1) * 1.15).clamp(1, 2.3),
        ),
      ),
      child: body,
    );
  }
}

/// Layout only, for tests and goldens. [today] null = no plan section (Phase 1 wiring).
///
/// Warm light layout (design/ui/05, BOLT-0117): greeting header, one amber hero ("Your next lamp"),
/// then mint check-in + coral recall beside the lamps-lit ring, the sky exam-alert tile, and quieter
/// tiles below. [live] turns on the tiles that read their own providers (check-in, ring, alert).
class TodayBody extends StatelessWidget {
  const TodayBody({
    this.moreInitiallyOpen = false,
    super.key,
    required this.today,
    required this.onOpenStudyMap,
    this.next,
    this.onOpenNext,
    this.calm = false,
    this.live = false,
    this.onOpenExamHall,
    this.onOpenFocus,
    this.onOpenPapers,
    this.onOpenPlan,
    this.onSetUpPlan,
    this.onStartItem,
    this.onOpenRelight,
    this.onStartPocket,
    this.onMarkDone,
    this.onRetry,
    this.needsExam = false,
    this.pausedNotice,
    this.onChooseExam,
    this.onOpenInvite,
    this.topBar,
    this.onWritePost,
    this.onOpenLeaderboard,
    this.onOpenReadiness,
    this.onOpenAlerts,
    this.onOpenProfile,
  });

  /// Opens the Invite screen (plan v2 Phase 4) from the Today invite tile.
  final VoidCallback? onOpenInvite;

  /// Plan v2 home top bar; when set, the greeting is gone and the feed follows the study tiles.
  final Widget? topBar;
  final VoidCallback? onWritePost;

  final AsyncValue<TodayView>? today;

  /// The one next action (release 2.3). When it has a value it is the hero; otherwise the plan hero shows.
  final AsyncValue<NextActions>? next;
  final ValueChanged<NextAction>? onOpenNext;

  /// Open "More for today" once, the first time the app opens each day; then it rests as a one-line summary.
  final bool moreInitiallyOpen;

  final bool calm;
  final bool live;

  /// True when no main exam is saved: the hero asks the learner to choose one instead of showing a plan.
  final bool needsExam;

  /// Set when an exam the learner chose is not offered right now; the hero then says so.
  final PausedExamNotice? pausedNotice;
  final VoidCallback? onChooseExam;
  final VoidCallback onOpenStudyMap;
  final VoidCallback? onOpenExamHall;

  /// Opens the Study Timer (BOLT-0134). Hidden when null.
  final VoidCallback? onOpenFocus;

  /// Opens previous year question papers (BOLT-0136). Hidden when null.
  final VoidCallback? onOpenPapers;
  final VoidCallback? onOpenPlan;

  /// Opens plan setup when the user has no plan yet.
  final VoidCallback? onSetUpPlan;
  final ValueChanged<PlanItemView>? onStartItem;
  final VoidCallback? onOpenRelight;
  final ValueChanged<int>? onStartPocket;
  final ValueChanged<PlanItemView>? onMarkDone;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenLeaderboard;
  final VoidCallback? onOpenReadiness;
  final VoidCallback? onOpenAlerts;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final t = today?.value;
    final wide = MediaQuery.textScalerOf(context).scale(16) / 16 <= 1.4;
    var n = 0;
    Widget enter(Widget w) => HmEnter(index: n++, child: w);
    const gap = SizedBox(height: HmSpace.lg);
    final stretch = t == null ? null : PlanCopy.stretch(t.stretch);
    final children = <Widget>[
      if (topBar != null)
        const SizedBox.shrink()
      else if (live)
        TodayHeader(onOpenProfile: onOpenProfile)
      else
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Today',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
            ),
          ],
        ),
      SizedBox(height: topBar != null ? HmSpace.sm : HmSpace.xl),
      enter(_hero(context)),
      if (today case AsyncError(:final error)) ...[
        gap,
        enter(
          HmCard(
            key: const Key('today-plan-error'),
            child: Row(
              children: [
                const HmMey(HmPic.meySleepy, size: 72, float: false),
                const SizedBox(width: HmSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(messageOf(error)),
                      Wrap(
                        spacing: HmSpace.sm,
                        children: [
                          if (onRetry != null)
                            TextButton(
                              onPressed: onRetry,
                              child: const Text('Try again'),
                            ),
                          // Release 2.3: an error always offers a way on, not only a retry.
                          TextButton(
                            key: const Key('today-error-map'),
                            onPressed: onOpenStudyMap,
                            child: const Text('Open Study Map'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      // One next action first (the hero), then what needs doing now. Everything else waits under
      // "More for today" so the screen is not a long flat list.
      if (live && !calm) ...[
        gap,
        enter(
          wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (t != null && t.relightCount > 0) ...[
                      Expanded(
                        child: RecallTile(
                          count: t.relightCount,
                          minutes: t.relightMinutes,
                          onOpen: onOpenRelight,
                        ),
                      ),
                      const SizedBox(width: HmSpace.lg),
                    ],
                    Expanded(child: ReadinessTile(onOpen: onOpenReadiness)),
                  ],
                )
              : Column(
                  children: [
                    if (t != null && t.relightCount > 0) ...[
                      RecallTile(
                        count: t.relightCount,
                        minutes: t.relightMinutes,
                        onOpen: onOpenRelight,
                      ),
                      gap,
                    ],
                    ReadinessTile(onOpen: onOpenReadiness),
                  ],
                ),
        ),
      ] else if (t != null && t.relightCount > 0 && onOpenRelight != null) ...[
        gap,
        enter(
          RecallTile(
            count: t.relightCount,
            minutes: t.relightMinutes,
            onOpen: onOpenRelight,
          ),
        ),
      ],
      if (onOpenPlan != null && !calm) ...[
        gap,
        enter(
          HmBentoTile(
            key: const Key('today-open-plan'),
            semanticLabel: 'Open My Plan, the next 14 days',
            onTap: onOpenPlan,
            span: 2,
            child: const _TileLink(
              pic: HmPic.meyCalendar,
              title: 'My Plan',
              line: 'The next 14 days',
            ),
          ),
        ),
      ],
      // One calm Pro tile for free adult learners; it hides itself for Pro, guests, under-18 and after "Not now".
      if (live && !calm) ...[
        enter(const ProNudgeSlot()),
        gap,
        enter(const FlameDashCard()),
      ],
      gap,
      enter(
        HmMoreSection(
          key: ValueKey('today-more-$moreInitiallyOpen'),
          initiallyExpanded: moreInitiallyOpen,
          title: 'More for today',
          summary: calm
              ? 'Shortcuts and papers'
              : 'Check-in, alerts, goals and shortcuts',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (live && !calm) ...[
                const CheckInTile(),
                // The daily chest and weekly goals take no space until they have something real to show.
                const ChestCard(),
                gap,
                AlertTile(onOpen: onOpenAlerts),
                if (onStartItem != null) const WeeklyGoalsCard(),
                gap,
              ],
              if (t != null &&
                  (t.welcomeBack != null || (stretch != null && !calm))) ...[
                _notes(context, t, stretch),
                gap,
              ],
              HmBentoGrid(children: _links(context)),
              if (!calm &&
                  t != null &&
                  onStartPocket != null &&
                  t.pocketSessions.isNotEmpty) ...[
                gap,
                _pocket(context, t),
              ],
              // The rank lives in the side sheet once the feed is on (plan v2): Today stays short.
              if (!calm && t != null && topBar == null) ...[
                gap,
                HmBentoTile(
                  span: 2,
                  eyebrow: 'Your rank',
                  child: RankBar(rank: t.rank),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
    if (topBar != null) {
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: TodayFeedScroll(
            topBar: topBar!,
            children: children,
            onWritePost: onWritePost,
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            HmSpace.xl,
            HmSpace.lg,
            HmSpace.xl,
            96,
          ),
          children: children,
        ),
      ),
    );
  }

  /// True when the next action, not the plan card, is the hero. The plan card stays when the plan is what comes
  /// next (it keeps "Mark as done"); any other step (a lesson to continue, the learning path, relights) leads.
  bool get _nextIsHero {
    final t = today?.value;
    final n = next?.value;
    if (needsExam || n == null || onOpenNext == null) return false;
    final planLeads =
        t != null &&
        ((t.hasPlan &&
                t.todayCard?.canMark == true &&
                n.primary.route == routeForPlanItem(t.todayCard!)) ||
            (!t.hasPlan && n.primary.kind == NextActionKind.setUpPlan));
    return !planLeads;
  }

  /// The amber hero: the plan's next step (or its done state), "set up your plan", or the Study Map.
  Widget _hero(BuildContext context) {
    final t = today?.value;
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final n = next?.value;
    // The plan card stays the hero when the plan is what comes next (it keeps "Mark as done"); any other next
    // step (a lesson to continue, the learning path, relights) takes its place.
    final paused = pausedNotice;
    if (needsExam && paused != null) {
      return HmBentoHero(
        key: const Key('today-paused-exam'),
        eyebrow: 'About your exam',
        title: paused.title,
        message: paused.message,
        pic: HmPic.meyThink,
        actionKey: const Key('today-paused-exam-action'),
        actionLabel: 'Choose another exam',
        onAction: onChooseExam,
      );
    }
    if (needsExam && t != null && !t.hasPlan) {
      return HmBentoHero(
        key: const Key('today-choose-exam'),
        eyebrow: 'Start here',
        title: 'Choose your exam',
        message:
            'Your Study Map, lessons, plan and mocks are built around your main exam. Pick it to begin.',
        pic: HmPic.meyThink,
        actionKey: const Key('today-choose-exam-action'),
        actionLabel: 'Choose your exam',
        onAction: onChooseExam,
      );
    }
    if (_nextIsHero) {
      return NextActionHero(
        next: n!,
        onOpen: onOpenNext!,
        note:
            t != null &&
                t.hasPlan &&
                t.todayCard?.status == PlanItemStatusView.done
            ? 'Done. Well done.'
            : null,
      );
    }
    if (next != null && next!.isLoading && t == null) {
      return Semantics(
        label: 'Finding your next step',
        liveRegion: true,
        child: ExcludeSemantics(child: HmSkeleton.card()),
      );
    }
    if (today != null && t == null && today is! AsyncError) {
      return Semantics(
        label: 'Loading today',
        liveRegion: true,
        child: ExcludeSemantics(child: HmSkeleton.card()),
      );
    }
    if (t != null && t.hasPlan && t.todayCard != null) {
      final item = t.todayCard!;
      final lesson = item.kind == PlanItemKindView.lesson;
      if (item.canMark) {
        return HmCompactHero(
          key: const Key('today-card'),
          eyebrow: lesson ? 'Your next lamp' : 'Your next step',
          title: item.title,
          message:
              '${item.minutes} min ${PlanCopy.kind(item.kind).toLowerCase()}',
          pic: HmPic.meyHoldLamp,
          primaryKey: const Key('today-card-start'),
          primaryLabel: 'Start',
          primaryIcon: Icons.play_arrow_rounded,
          onPrimary: onStartItem == null ? null : () => onStartItem!(item),
          actions: [
            if (n?.quick case final quick? when onOpenNext != null)
              HmGhostButton(
                key: const Key('today-next-quick'),
                label: '2-minute session',
                semanticLabel:
                    '2-minute session: ${quick.title}. ${quick.reason}',
                icon: Icons.bolt_rounded,
                onPressed: () => onOpenNext!(quick),
              ),
            if (onMarkDone != null)
              HmGhostButton(
                key: const Key('today-card-done'),
                label: 'Mark as done',
                semanticLabel: 'Mark ${item.title} as done',
                onPressed: () => onMarkDone!(item),
              ),
          ],
        );
      }
      return HmBentoHero(
        key: const Key('today-card'),
        eyebrow: "Today's step",
        title: item.title,
        pic: HmPic.meyCheer,
        footer: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: p.success),
              const SizedBox(width: HmSpace.sm),
              Expanded(
                child: Text(
                  item.status == PlanItemStatusView.done
                      ? 'Done. Well done.'
                      : PlanCopy.status(item.status),
                  style: text.bodyLarge,
                ),
              ),
            ],
          ),
        ),
        actionKey: const Key('today-open-map'),
        actionLabel: 'Open Study Map',
        onAction: onOpenStudyMap,
      );
    }
    if (t != null && onSetUpPlan != null) {
      return HmBentoHero(
        key: const Key('today-no-plan'),
        eyebrow: 'Start here',
        title: 'Build your study plan',
        message: PlanCopy.noPlan,
        pic: HmPic.meyThink,
        actionKey: const Key('today-setup-plan'),
        actionLabel: 'Set up your plan',
        onAction: onSetUpPlan,
      );
    }
    return HmBentoHero(
      key: Key(t == null ? 'today-study' : 'today-no-plan'),
      eyebrow: 'Study',
      title: 'Light your next lamp',
      message: t == null
          ? 'Open a topic on the Study Map and read its lesson.'
          : PlanCopy.noPlan,
      pic: HmPic.meyHoldLamp,
      actionKey: const Key('today-open-map'),
      actionLabel: 'Open Study Map',
      onAction: onOpenStudyMap,
    );
  }

  Widget _notes(BuildContext context, TodayView t, String? stretch) => HmCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (t.welcomeBack != null)
          Semantics(
            liveRegion: true,
            child: Text(
              t.welcomeBack!,
              key: const Key('today-welcome-back'),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        if (stretch != null && !calm) ...[
          if (t.welcomeBack != null) const SizedBox(height: HmSpace.sm),
          Chip(
            key: const Key('today-stretch'),
            avatar: const Icon(Icons.flag_outlined),
            label: Text(stretch),
          ),
        ],
      ],
    ),
  );

  List<HmBentoTile> _links(BuildContext context) {
    return [
      if (onOpenPapers != null)
        HmBentoTile(
          key: const Key('today-open-papers'),
          semanticLabel: 'Open previous year question papers',
          onTap: onOpenPapers,
          child: const _TileLink(
            pic: HmPic.meyReading,
            title: 'Question papers',
            line: 'Past papers and keys',
          ),
        ),
      if (onOpenFocus != null)
        HmBentoTile(
          key: const Key('today-open-focus'),
          semanticLabel: 'Open Study: solo timer or study room',
          onTap: onOpenFocus,
          child: const _TileLink(
            pic: HmPic.meyCalendar,
            title: 'Study',
            line: 'Timer, rooms, stats',
          ),
        ),
      if (onOpenExamHall != null)
        HmBentoTile(
          key: const Key('today-open-exam-hall'),
          semanticLabel: 'Open Exam Hall mocks',
          onTap: onOpenExamHall,
          child: const _TileLink(
            pic: HmPic.chest,
            title: 'Exam Hall',
            line: 'Timed mock tests',
          ),
        ),
      if (onOpenLeaderboard != null && !calm)
        HmBentoTile(
          key: const Key('today-open-leaderboard'),
          semanticLabel: 'Open the weekly leaderboard',
          onTap: onOpenLeaderboard,
          child: const _TileLink(
            pic: HmPic.meyCelebrate,
            title: 'Leaderboard',
            line: 'Opt-in, XP from learning',
          ),
        ),
    ];
  }

  Widget _pocket(BuildContext context, TodayView t) => HmCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Short on time?', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: HmSpace.sm),
        Wrap(
          spacing: HmSpace.sm,
          runSpacing: HmSpace.sm,
          children: [
            for (final m in t.pocketSessions)
              HmSecondaryButton(
                key: Key('today-pocket-$m'),
                label: '$m min',
                semanticLabel: 'Start a $m minute session',
                expand: false,
                onPressed: () => onStartPocket!(m),
              ),
          ],
        ),
      ],
    ),
  );
}

/// A tile body that opens something: a picture, a bold title and one short line.
class _TileLink extends StatelessWidget {
  const _TileLink({required this.pic, required this.title, required this.line});

  final HmPic pic;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HmPicture(pic, height: 52),
        const SizedBox(height: HmSpace.sm),
        Text(title, style: text.titleMedium),
        const SizedBox(height: HmSpace.xxs),
        Text(
          line,
          style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
        ),
      ],
    );
  }
}
