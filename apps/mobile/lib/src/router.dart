import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'shell.dart';

/// Routes (§10.5): onboarding when signed out, the five tabs when signed in, lessons on top.
/// The root navigator, so app-wide dialogs (the update prompt) can open above every route.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<SessionStatus>(ref.read(sessionProvider));
  ref.listen(sessionProvider, (_, next) {
    // A new session (or none) must never show the previous user's data.
    ref.invalidate(meProvider);
    ref.invalidate(dataChoicesProvider);
    ref.invalidate(mainExamCodeProvider);
    if (next == SessionStatus.signedOut) {
      ref.invalidate(onboardingControllerProvider);
    }
    session.value = next;
  });
  ref.onDispose(session.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/today',
    refreshListenable: session,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      switch (session.value) {
        case SessionStatus.unknown:
          return loc == '/loading' ? null : '/loading';
        case SessionStatus.signedOut:
          return loc == '/start' ? null : '/start';
        case SessionStatus.signedIn:
          if (loc == '/start' || loc == '/loading') {
            // Straight after onboarding: plan setup once (§17.1 step 9, BOLT-0018).
            return ref.read(planSetupPendingProvider)
                ? '/plan-setup'
                : '/today';
          }
          return null;
      }
    },
    routes: [
      GoRoute(path: '/loading', builder: (_, _) => const HmSplash()),
      // Squads (BOLT-0133): find near you, join, chat, nudge, rank.
      GoRoute(
        path: '/squad',
        builder: (context, _) => SquadsHome(
          onOpenSquad: (id) => context.push('/squad/$id'),
          onOpenRankings: () => context.push('/rankings'),
        ),
      ),
      // Cam study rooms (ADR 0016): from the Create sheet; squad rooms open from a squad.
      GoRoute(path: '/rooms', builder: (_, _) => const RoomsScreen()),
      // Chats list (Phase 4): opened from the Today top bar.
      GoRoute(
        path: '/chats',
        builder: (context, _) => ChatsScreen(
          onOpenSquad: (id) => context.push('/squad/$id'),
          onFindSquads: () => context.push('/squad'),
        ),
      ),
      // Rankings (Phase 4): study hours and Points, opt-in only. ?scope=squad&squadId= opens a squad board.
      GoRoute(
        path: '/rankings',
        builder: (_, s) => RankingsScreen(
          initialScope: switch (s.uri.queryParameters['scope']) {
            final v?
                when const ['exam', 'district', 'squad', 'all'].contains(v) =>
              v,
            _ => 'exam',
          },
          squadId: s.uri.queryParameters['squadId'],
        ),
      ),
      GoRoute(
        path: '/squad/:id',
        builder: (context, s) => SquadRoomScreen(
          id: s.pathParameters['id']!,
          onLeft: () => context.canPop() ? context.pop() : context.go('/squad'),
          onOpenRankings: (id) =>
              context.push('/rankings?scope=squad&squadId=$id'),
        ),
      ),
      // Help and appeals (BOLT-0132).
      GoRoute(
        path: '/help',
        builder: (context, _) => HelpScreen(
          onOpenTicket: (id) => context.push('/help/t/$id'),
          onNewTicket: () => context.push('/help/new'),
          onOpenLimits: () => context.push('/limits'),
        ),
      ),
      GoRoute(
        path: '/help/new',
        builder: (context, _) => NewTicketScreen(
          onCreated: (id) => context.pushReplacement('/help/t/$id'),
        ),
      ),
      GoRoute(
        path: '/help/t/:id',
        builder: (_, s) => TicketThreadScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/limits', builder: (_, _) => const MyLimitsScreen()),
      // Previous year question papers (BOLT-0136).
      GoRoute(
        path: '/papers',
        builder: (context, _) => PapersScreen(
          onOpenMocks: () => context.push('/exam-hall'),
          onOpenWritten: (exam) => context.push(
            exam == null ? '/papers/written' : '/papers/written?exam=$exam',
          ),
        ),
      ),
      GoRoute(
        path: '/library',
        builder: (context, _) => LibraryScreen(
          onOpenPapers: () => context.push('/papers'),
          onOpenWritten: () => context.push('/papers/written'),
          onOpenSaved: () => context.push('/saved'),
        ),
      ),
      GoRoute(path: '/wellbeing', builder: (_, _) => const WellbeingScreen()),
      GoRoute(
        path: '/current-affairs',
        builder: (context, _) =>
            CurrentAffairsScreen(onOpenAlerts: () => context.go('/alerts')),
      ),
      GoRoute(
        path: '/staff',
        builder: (_, _) => const StaffQuickActionsScreen(),
      ),
      // Written (descriptive) papers to read: UPSC Mains, CA, CS (r24).
      GoRoute(
        path: '/papers/written',
        builder: (_, s) =>
            DescriptivePapersScreen(examCode: s.uri.queryParameters['exam']),
      ),
      // Study Timer (BOLT-0134).
      GoRoute(
        path: '/focus',
        builder: (context, _) => StoryCoach(
          id: 'focus',
          steps: Stories.focus,
          child: FocusHome(
            onStartSession: (session, block) => context.push(
              '/focus/run',
              extra: (session: session, block: block),
            ),
            onResume: (session) => context.push(
              '/focus/run',
              extra: (session: session, block: false),
            ),
            onOpenStats: () => context.push('/stats'),
            onOpenPlanner: () => context.push('/focus/planner'),
            onOpenSquads: () => context.push('/squad'),
            onOpenAllowedApps: () => context.push('/focus/apps'),
            onOpenReminders: () => context.push('/alert-settings'),
          ),
        ),
      ),
      // My study stats (Phase 5).
      GoRoute(
        path: '/stats',
        builder: (context, _) => StudyStatsScreen(
          onStartFocus: () => context.push('/focus'),
          onPractice: () => context.go('/map'),
        ),
      ),
      GoRoute(
        path: '/focus/run',
        // A reload loses the session details: go back to the timer home, which offers to resume.
        redirect: (_, s) =>
            s.extra is ({Map<String, dynamic> session, bool block})
            ? null
            : '/focus',
        builder: (context, s) {
          final extra =
              s.extra! as ({Map<String, dynamic> session, bool block});
          return FocusRunScreen(
            session: extra.session,
            blockApps: extra.block,
            onDone: () =>
                context.canPop() ? context.pop() : context.go('/focus'),
          );
        },
      ),
      // Old links to the timer's stats land on the full stats screen.
      GoRoute(path: '/focus/stats', redirect: (_, _) => '/stats'),
      GoRoute(path: '/focus/planner', builder: (_, _) => const PlannerScreen()),
      GoRoute(
        path: '/focus/apps',
        builder: (_, _) => const AllowedAppsScreen(),
      ),
      GoRoute(
        path: '/start',
        // Stall flow: the Expo Challenge is offered first, then the normal onboarding.
        builder: (_, _) =>
            const ExpoFirstGate(child: OnboardingFlow(showIntro: true)),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, _) => NamePrompt(
                  child: ExpoResumePrompt(
                    child: HowItWorksGate(
                      onOpen: () => context.push('/how-it-works'),
                      child: StoryCoach(
                        id: 'today',
                        after: GuideKeys.seen,
                        steps: Stories.today,
                        child: TodayTab(
                          // The shell draws the top bar (fixed, hides on scroll); Today keeps its feed layout.
                          topBar: const SizedBox.shrink(),
                          onWritePost: () => context.push('/compose'),
                          onOpenStudyMap: () => context.go('/map'),
                          onOpenExamHall: () => context.push('/exam-hall'),
                          // BOLT-0018: Today Card, My Plan, relight, pocket sessions (§10.6 Today).
                          onOpenPlan: () => context.push('/plan'),
                          onSetUpPlan: () => context.push('/plan-setup'),
                          onStartItem: (item) =>
                              context.push(planItemRoute(item)),
                          onOpenRelight: () => context.push('/relight'),
                          // A pocket session is a short practice set from the learner's exam, about a
                          // question a minute (release 2.3: it used to open the map, a dead end).
                          onStartPocket: (minutes) async {
                            final exam = await ref.read(
                              mainExamCodeProvider.future,
                            );
                            if (!context.mounted) return;
                            if (exam == null) {
                              context.go('/map');
                              return;
                            }
                            await context.push(
                              '/practice/${Uri.encodeComponent(exam)}?size=${minutes.clamp(5, 20)}',
                            );
                          },
                          onOpenExpo: () => context.push('/expo'),
                          onOpenInvite: () => context.push('/invite'),
                          onOpenLeaderboard: () => context.push('/leaderboard'),
                          onOpenReadiness: () => context.push('/readiness'),
                          onOpenAlerts: () => context.push('/alerts'),
                          onOpenProfile: () => context.push('/profile'),
                          onOpenFocus: () => context.push('/focus'),
                          onOpenPapers: () => context.push('/papers'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (context, _) => StoryCoach(
                  id: 'map',
                  steps: Stories.map,
                  child: StudyMapTab(
                    onOpenTopic: (t) => context.push('/lesson/${t.id}'),
                    onStartCheck: (t, kind) =>
                        context.push('/check/${t.id}/${kind.name}'),
                    actions: (
                      onRelight: () => context.push('/relight'),
                      onPractice: (exam) => context.push('/practice/$exam'),
                      onMistakes: () => context.push('/mistakes'),
                      onPyqVault: (exam) => context.push('/pyq/$exam'),
                      onSyllabus: () => context.push('/syllabus'),
                    ),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/alerts',
                builder: (context, _) => StoryCoach(
                  id: 'alerts',
                  steps: Stories.alerts,
                  child: ExamAlertsScreen(
                    onOpenSettings: () => context.push('/alert-settings'),
                    onOpenActivity: () => context.push('/notices'),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/play',
                builder: (context, _) => StoryCoach(
                  id: 'play',
                  steps: Stories.play,
                  child: PlayTab(onOpenExpo: () => context.push('/expo')),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/exam-hall', builder: (_, _) => const ExamHallScreen()),
      // Plan v2 Phase 2: profile is a page (from the side sheet), plus the feed screens.
      GoRoute(
        path: '/profile',
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: StoryCoach(
            id: 'profile',
            steps: Stories.profile,
            child: ProfileTab(
              onOpenReadiness: () => context.push('/readiness'),
              onOpenReports: () => context.push('/reports'),
              onOpenAlerts: () => context.push('/alerts'),
              onOpenAlertSettings: () => context.push('/alert-settings'),
              onReplayStory: () => context.push('/story'),
              onOpenSticker: () => context.push('/sticker'),
              onOpenLeaderboard: () => context.push('/leaderboard'),
              onOpenPlan: () => context.push('/plan'),
              onOpenSquad: () => context.push('/squad'),
              onOpenFocus: () => context.push('/focus'),
              onOpenHelp: () => context.push('/help'),
              onOpenLimits: () => context.push('/limits'),
              onOpenPapers: () => context.push('/papers'),
              onOpenSettings: () => context.push('/settings'),
              onOpenJourney: () => context.push('/journey'),
              onOpenLibrary: () => context.push('/library'),
              onOpenWellbeing: () => context.push('/wellbeing'),
              onOpenCurrentAffairs: () => context.push('/current-affairs'),
            ),
          ),
        ),
      ),
      // Release 2.1 item 8: every control lives in Settings.
      GoRoute(
        path: '/settings',
        builder: (context, _) => SettingsScreen(
          onEditProfile: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const NameScreen())),
          onOpenExams: () => context.push('/my-exams'),
          onOpenAlertSettings: () => context.push('/alert-settings'),
          onOpenFocus: () => context.push('/focus'),
          onOpenAllowedApps: () => context.push('/focus/apps'),
          onOpenHelp: () => context.push('/help'),
          onOpenGuide: () => context.push('/how-it-works'),
        ),
      ),
      GoRoute(
        path: '/compose',
        builder: (_, state) => StoryCoach(
          id: 'create',
          steps: Stories.create,
          child: ComposerScreen(
            kind: state.uri.queryParameters['kind'] ?? 'text',
          ),
        ),
      ),
      GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
      // Plan v2 Phase 3: full syllabus and changing exams.
      GoRoute(
        path: '/syllabus',
        builder: (context, _) => SyllabusScreen(
          onOpenTopic: (t) => context.push('/lesson/${t.id}'),
          onChangeExams: () => context.push('/my-exams'),
        ),
      ),
      GoRoute(path: '/my-exams', builder: (_, _) => const ChangeExamsScreen()),
      GoRoute(path: '/saved', builder: (_, _) => const SavedPostsScreen()),
      GoRoute(path: '/invite', builder: (_, _) => const InviteScreen()),
      GoRoute(path: '/institute', builder: (_, _) => const InstituteScreen()),
      GoRoute(
        path: '/people/:id',
        builder: (_, state) =>
            PublicProfileScreen(userId: state.pathParameters['id']!),
      ),
      // Stall (BOLT-0111): Expo Challenge deep link, sticker code, story replay.
      GoRoute(path: '/expo', builder: (_, _) => const ExpoChallengeScreen()),
      // Sticker checklist (D-2026-11-30-10): pass, post about it, then the code.
      GoRoute(
        path: '/expo/checklist',
        builder: (context, _) =>
            ExpoChecklistScreen(onStartChallenge: () => context.push('/expo')),
      ),
      GoRoute(
        path: '/sticker',
        builder: (context, _) =>
            StickerScreen(onBackToToday: () => context.go('/today')),
      ),
      GoRoute(path: '/story', builder: (_, _) => const StoryReplayScreen()),
      // R22: the guided "How HeyMey works" flow. Shown once on first Today, then from Settings > Help.
      GoRoute(
        path: '/how-it-works',
        builder: (context, _) => HowItWorksScreen(
          onDone: () => context.canPop() ? context.pop() : context.go('/today'),
        ),
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (_, _) => const LeaderboardScreen(),
      ),
      GoRoute(path: '/trophies', builder: (_, _) => const TrophiesScreen()),
      // Release 2.3: My journey, the learner's own history and collections.
      GoRoute(
        path: '/journey',
        builder: (context, _) => JourneyScreen(
          onOpenMap: () => context.go('/map'),
          onOpenTrophies: () => context.push('/trophies'),
          onOpenSaved: () => context.push('/saved'),
          onOpenMistakes: () => context.push('/mistakes'),
          onOpenReports: () => context.push('/reports'),
        ),
      ),
      GoRoute(path: '/notices', builder: (_, _) => const NoticesScreen()),
      GoRoute(
        path: '/lesson/:topicId',
        builder: (context, state) {
          final id = state.pathParameters['topicId']!;
          return LessonScreen(
            topicId: id,
            onPractise: () async {
              final exam = await ref.read(mainExamCodeProvider.future);
              if (!context.mounted) return;
              await context.push(
                exam == null ? '/my-exams' : '/practice/$exam?topicId=$id',
              );
            },
            onLitCheck: () => context.pushReplacement('/check/$id/lit'),
            onFinished: () => context.pushReplacement('/check/$id/lit?done=1'),
          );
        },
      ),
      // Study screens (BOLT-0017, §5.1, §10.6, §11).
      GoRoute(
        path: '/check/:topicId/:kind',
        builder: (_, state) {
          final kind = CheckKind.values.firstWhere(
            (k) => k.name == state.pathParameters['kind'],
            orElse: () => CheckKind.lit,
          );
          final done = state.uri.queryParameters['done'] == '1';
          return _litCoach(
            kind,
            CheckScreen(
              request: (
                topicId: state.pathParameters['topicId']!,
                kind: kind,
                lessonStep: done,
              ),
              lessonAlreadyFinished: done,
            ),
          );
        },
      ),
      GoRoute(
        path: '/relight',
        builder: (context, _) => RelightQueueScreen(
          onRelight: (id) => context.push('/check/$id/relight'),
        ),
      ),
      GoRoute(
        path: '/practice/:examCode',
        builder: (context, state) => PracticeScreen(
          request: (
            mode: StudyMode.values.firstWhere(
              (m) => m.name == state.uri.queryParameters['mode'],
              orElse: () => StudyMode.practice,
            ),
            examCode: state.pathParameters['examCode']!,
            topicId: state.uri.queryParameters['topicId'],
            subjectCode: state.uri.queryParameters['subjectCode'],
            drillId: state.uri.queryParameters['drillId'],
            size: int.tryParse(
              state.uri.queryParameters['size'] ?? '',
            )?.clamp(3, 20),
          ),
          onRelight: (id) => context.push('/check/$id/relight'),
        ),
      ),
      GoRoute(
        path: '/mistakes',
        builder: (context, _) => MistakesScreen(
          onRelight: (id) => context.push('/check/$id/relight'),
          onStartDrill: (d) {
            final exam = ref.read(mainExamCodeProvider).value;
            if (exam != null) {
              context.push('/practice/$exam?mode=drill&drillId=${d.id}');
            }
          },
        ),
      ),
      GoRoute(
        path: '/pyq/:examCode',
        builder: (context, state) {
          final exam = state.pathParameters['examCode']!;
          return PyqVaultScreen(
            examCode: exam,
            onPractise: (f) => context.push(
              Uri(
                path: '/practice/$exam',
                queryParameters: {'mode': 'pyq', 'subjectCode': ?f.subjectCode},
              ).toString(),
            ),
          );
        },
      ),
      // Pro, Exam Pass, Sparks and receipts (plan v2 Phase 1, Razorpay).
      GoRoute(
        path: '/store',
        builder: (context, _) =>
            StoreScreen(onOpenReceipts: () => context.push('/receipts')),
      ),
      GoRoute(path: '/receipts', builder: (_, _) => const ReceiptsScreen()),
      // Plan, readiness, reports, alerts (BOLT-0018, INT-002-S12..S17).
      GoRoute(
        path: '/plan',
        builder: (context, _) => StoryCoach(
          id: 'plan',
          steps: Stories.plan,
          child: MyPlanScreen(
            onSetUpPlan: () => context.pushReplacement('/plan-setup'),
          ),
        ),
      ),
      GoRoute(
        path: '/plan-setup',
        builder: (context, _) => PlanSetupScreen(
          onDone: () async {
            if (context.canPop()) {
              context.pop();
              return;
            }
            // Straight after onboarding: open the first lesson, so the first win comes in minutes
            // (release 2.3). Today stays underneath for the back button.
            final router = GoRouter.of(context)..go('/today');
            try {
              final next = await ref.read(nextActionsProvider.future);
              final route = next.primary.route;
              if (route.startsWith('/lesson/') || route.startsWith('/check/')) {
                unawaited(router.push(route));
              }
            } on Object {
              // Today shows the same next step as its hero.
            }
          },
        ),
      ),
      GoRoute(
        path: '/readiness',
        builder: (context, _) => ReadinessScreen(
          onOpenReports: () => context.push('/reports'),
          onChooseExam: () => context.push('/my-exams'),
        ),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, _) => SundayReportListScreen(
          onOpenReport: (id) => context.push('/reports/$id'),
        ),
      ),
      GoRoute(
        path: '/reports/:id',
        builder: (_, state) =>
            SundayReportScreen(reportId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/alert-settings',
        builder: (_, _) => const AlertSettingsScreen(),
      ),
    ],
  );
});

/// Where a Today Card item opens (§10.6 Today). Navigation only; the server chose the item.
String planItemRoute(PlanItemView item) => routeForPlanItem(item);

/// One-time story before the first Lit check; other check kinds open straight away.
Widget _litCoach(CheckKind kind, Widget child) => kind == CheckKind.lit
    ? StoryCoach(id: 'lit-check', steps: Stories.litCheck, child: child)
    : child;
