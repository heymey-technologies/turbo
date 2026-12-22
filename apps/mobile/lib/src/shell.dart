import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'router.dart';

/// The tab shell (plan v2 §4): Today · Map · + · Alerts · Play. The + opens the create sheet (it is not a tab).
/// The Me tab is gone: my photo in the top bar opens the profile side sheet (this Scaffold's drawer).
/// Release 2.1: the top bar (photo, search, chat) is part of the shell, so it stays fixed on every main tab. On
/// Today both bars slide away while scrolling down and come back on scroll up. Alerts and chat show unread counts.
/// Signed in, it starts the BOLT-0016 sync triggers and shows the outbox note (§39).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// Bar items. Index 2 is the + button; branches are Today 0, Map 1, Alerts 2, Play 3.
  static const tabs = [
    HmNavItem(
      label: 'Today',
      icon: Icons.wb_sunny_outlined,
      selectedIcon: Icons.wb_sunny_rounded,
    ),
    HmNavItem(
      label: 'Map',
      icon: Icons.local_fire_department_outlined,
      selectedIcon: Icons.local_fire_department_rounded,
    ),
    HmNavItem(
      label: 'Create',
      icon: Icons.add_circle_rounded,
      selectedIcon: Icons.add_circle_rounded,
    ),
    HmNavItem(
      label: 'Alerts',
      icon: Icons.notifications_none_rounded,
      selectedIcon: Icons.notifications_rounded,
    ),
    HmNavItem(
      label: 'Play',
      icon: Icons.casino_outlined,
      selectedIcon: Icons.casino_rounded,
    ),
  ];

  static const _create = 2;
  static const _alertsBranch = 2;

  static int navIndexOf(int branch) => branch < _create ? branch : branch + 1;
  static int branchOf(int nav) => nav < _create ? nav : nav - 1;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _scaffold = GlobalKey<ScaffoldState>();
  HmApi? _api;
  bool _profileSheetOpen = false;
  int? _lastBranch;
  Timer? _trophyTimer;
  AppLifecycleListener? _life;
  StreamSubscription<String>? _taps;
  String? _lastScreen;
  GoRouter? _router;

  @override
  void dispose() {
    _api?.profileRequired.removeListener(_onProfileRequired);
    _trophyTimer?.cancel();
    _life?.dispose();
    _taps?.cancel();
    _router?.routerDelegate.removeListener(_onRoute);
    super.dispose();
  }

  /// Trophies unlock on the server from real activity. Look for new ones now, when the app comes back to the
  /// front and every few minutes while it is open, and celebrate each once.
  Future<void> _checkTrophies() =>
      ref.read(trophyCelebratorProvider).check((titles) async {
        if (mounted) await celebrateTrophies(context, titles);
      });

  /// The server answered PROFILE_REQUIRED: this account has no saved date of birth, so ask for it once.
  Future<void> _onProfileRequired() async {
    if (!mounted || _profileSheetOpen) return;
    _profileSheetOpen = true;
    final api = ref.read(hmApiProvider);
    try {
      final saved = await showProfileRequiredSheet(
        context,
        now: ref.read(clockProvider)(),
        save: api.putProfile,
        onSignOut: () {
          Navigator.of(context).pop(false);
          ref.read(meProvider.notifier).logout();
        },
      );
      if (saved && mounted) ref.invalidate(meProvider);
    } finally {
      _profileSheetOpen = false;
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final api = ref.read(hmApiProvider);
      api.profileRequired.addListener(_onProfileRequired);
      _api = api;
      ref.read(syncStatusProvider.notifier).start();
      unawaited(_checkTrophies());
      _trophyTimer = Timer.periodic(
        trophyCheckEvery,
        (_) => unawaited(_checkTrophies()),
      );
      _life = AppLifecycleListener(
        onResume: () {
          unawaited(_checkTrophies());
          unawaited(ref.read(analyticsProvider).flush());
        },
      );
      unawaited(_startEngage());
      // Exam names everywhere come from the catalogue (plan v2 Phase 3).
      ref.read(tracksProvider.future).ignore();
      // A friend's invite code from onboarding is claimed once the learner is signed in with email (plan v2 Phase 4).
      unawaited(_claimInviteCode());
      // Push token (BOLT-0018): a no-op until Firebase is set up (U-notifications, D-…-33).
      unawaited(ref.read(pushRegistrarProvider).registerIfAvailable());
    });
  }

  /// Release 2.3: a tapped notification opens its exact screen; the daily reminder is kept scheduled; screen
  /// views and notification opens go to the consented analytics queue.
  Future<void> _startEngage() async {
    final router = ref.read(routerProvider);
    _router = router;
    router.routerDelegate.addListener(_onRoute);
    _onRoute();
    final device = ref.read(deviceNotificationsProvider);
    void open(String route, String source) {
      if (!isSafeRoute(route) || !mounted) return;
      track(ref, Ev.notificationOpen, {'source': source});
      unawaited(router.push(route));
    }

    _taps = device.taps.listen((r) => open(r, 'reminder'));
    final launch = await device.takeLaunchRoute();
    if (launch != null) open(launch, 'reminder');
    try {
      final memory = await ref.read(engageMemoryProvider.future);
      // Alarms do not survive a phone restart or an app update, so set the reminder again on every start.
      if (memory.reminderOn &&
          await device.permission() == NotifyPermission.granted) {
        await device.scheduleDaily(
          minuteOfDay: memory.reminderMinute,
          title: reminderTitle,
          body: reminderBody,
          route: '/today',
        );
      }
    } on Object {
      // The reminder is optional; Settings shows its real state.
    }
    unawaited(ref.read(analyticsProvider).flush());
  }

  /// Records the route pattern ('/lesson/:topicId'), never the ids in it.
  void _onRoute() {
    final path = _router?.routerDelegate.currentConfiguration.fullPath ?? '';
    if (path.isEmpty || path == _lastScreen) return;
    _lastScreen = path;
    track(ref, Ev.screen, {'screen': path});
  }

  Future<void> _claimInviteCode() async {
    try {
      final me = await ref.read(meProvider.future);
      await claimPendingInviteCode(
        pending: ref.read(pendingInviteCodeProvider),
        api: ref.read(hmApiProvider),
        isGuest: me.isGuest,
      );
    } on Object {
      // Kept on the phone; tried again next time the app opens.
    }
  }

  void _create(BuildContext context) => showCreateSheet(
    context,
    onWrite: (kind) => context.push('/compose?kind=$kind'),
    onFocus: () => context.push('/focus'),
    onMock: () => context.push('/exam-hall'),
    onGroup: () => context.push('/squad'),
    onRoom: () => context.push('/rooms'),
    onPapers: () => context.push('/papers'),
    onCurrentAffairs: () => context.push('/current-affairs'),
  );

  /// Landing on a tab: bars come back, and opening Alerts clears its badge.
  void _entered(int branch) {
    if (_lastBranch == branch) return;
    _lastBranch = branch;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(chromeVisibleProvider.notifier).show();
      ref.read(mapJourneyProvider.notifier).set(false);
      if (branch == AppShell._alertsBranch) {
        unawaited(ref.read(badgesProvider.notifier).alertsSeen());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final onToday = shell.currentIndex == 0;
    _entered(shell.currentIndex);
    // Only Today hides the bars; everywhere else they stay put.
    // While Mey travels to the next lamp on the Map, both bars slide away.
    final journey = ref.watch(mapJourneyProvider);
    final chrome = (ref.watch(chromeVisibleProvider) || !onToday) && !journey;
    final alerts = ref.watch(badgesProvider.select((b) => b.alerts));
    return Scaffold(
      key: _scaffold,
      drawer: ProfileSideSheet(
        links: SideSheetLinks(
          onProfile: () => context.push('/profile'),
          onStats: () => context.push('/stats'),
          onPlan: () => context.push('/plan'),
          onSubscription: () => context.push('/store'),
          onReceipts: () => context.push('/receipts'),
          onSaved: () => context.push('/saved'),
          onGroups: () => context.push('/squad'),
          onInvite: () => context.push('/invite'),
          onInstitute: () => context.push('/institute'),
          onTrophies: () => context.push('/trophies'),
          onRankings: () => context.push('/rankings'),
          onSettings: () => context.push('/settings'),
          onNotifications: () => context.push('/alert-settings'),
          onHelp: () => context.push('/help'),
          onLogout: () => ref.read(meProvider.notifier).logout(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SyncStatusBar(),
            ChromeSlot(
              key: const Key('shell-top-bar'),
              visible: chrome,
              edge: VerticalDirection.up,
              child: HomeTopBar(
                onOpenSheet: () => _scaffold.currentState?.openDrawer(),
                onOpenSearch: () => context.push('/search'),
                onOpenChat: () => context.push('/chats'),
                onOpenPro: () => context.push('/store'),
                onOpenAlertSettings:
                    shell.currentIndex == AppShell._alertsBranch
                    ? () => context.push('/alert-settings')
                    : null,
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  HideChromeOnScroll(enabled: onToday, child: shell),
                  if (onToday)
                    StudyTimerShortcut(onPressed: () => context.push('/focus')),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ChromeSlot(
        key: const Key('shell-bottom-bar'),
        visible: chrome,
        edge: VerticalDirection.down,
        child: HmBottomNav(
          items: [
            for (var i = 0; i < AppShell.tabs.length; i++)
              i == AppShell.navIndexOf(AppShell._alertsBranch)
                  ? AppShell.tabs[i].withBadge(alerts)
                  : AppShell.tabs[i],
          ],
          currentIndex: AppShell.navIndexOf(shell.currentIndex),
          onSelect: (i) {
            if (i == AppShell._create) {
              _create(context);
              return;
            }
            final b = AppShell.branchOf(i);
            shell.goBranch(b, initialLocation: b == shell.currentIndex);
          },
        ),
      ),
    );
  }
}
