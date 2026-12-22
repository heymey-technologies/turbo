import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../desk_admin/presentation/email_usage_screen.dart';
import '../../desk_admin/presentation/roles_screen.dart';
import '../../desk_admin/presentation/staff_screen.dart';
import '../../desk_ops/presentation/challenges_screen.dart';
import '../../desk_ops/presentation/exam_changes_screen.dart';
import '../../desk_ops/presentation/focus_apps_screen.dart';
import '../../desk_ops/presentation/ops_screens.dart';
import '../../desk_finance/presentation/finance_screen.dart';
import '../../desk_growth/presentation/growth_screen.dart';
import '../../desk_institution/presentation/institutions_screen.dart';
import '../../desk_ops/presentation/paper_coverage_screen.dart';
import '../../desk_ops/presentation/content_coverage_screen.dart';
import '../../desk_ops/presentation/mocks_screen.dart';
import '../../desk_ops/presentation/paper_sources_screen.dart';
import '../../desk_ops/presentation/automation_log_screen.dart';
import '../../desk_ops/presentation/papers_desk_screen.dart';
import '../../desk_ops/presentation/sparks_skins_screen.dart';
import '../../desk_review/presentation/paper_questions_screen.dart';
import '../../desk_ops/presentation/tracks_screen.dart';
import '../../desk_review/presentation/review_screens.dart';
import '../../desk_review/presentation/question_bank_screen.dart';
import '../../desk_moderation/presentation/feed_screen.dart';
import '../../desk_moderation/presentation/moderation_screens.dart';
import '../../desk_studio/presentation/studio_screens.dart';
import '../../desk_support/presentation/support_screens.dart';
import '../../desk_users/presentation/users_screens.dart';
import '../../desk_ops/presentation/expo_bank_screen.dart';
import '../../desk_ops/presentation/stall_screen.dart';
import '../../desk_ops/presentation/sticker_codes_screen.dart';
import '../../sign_in/application/desk_sign_in_controller.dart';
import 'desk_dashboard.dart';
import 'desk_global.dart';
import 'desk_notifications.dart';
import 'desk_sidebar.dart';
import 'desk_ui.dart';

/// Plain-English role names (§16). Every Desk role has one, so chips never go missing.
const deskRoleLabels = {
  'CREATOR': 'Content editor',
  'REVIEWER': 'Reviewer',
  'PUBLISHER': 'Publisher',
  'INSTITUTION_ADMIN': 'Institution admin',
  'SUPPORT_AGENT': 'Support agent',
  'MODERATOR': 'Moderator',
  'OPS': 'Ops',
  'FINANCE': 'Finance',
  'ADMIN': 'Admin',
};

/// Sidebar groups in the order of the work they hold. A section's [DeskSection.group] must be one of these.
const deskGroupOrder = <String>[
  'Overview',
  'Content and papers',
  'Review and quality',
  'People and support',
  'Moderation',
  'Operations',
  'Money',
  'Stall and expo',
  'Admin',
];

/// One icon per group, used in the icon rail and beside the group name.
const deskGroupIcons = <String, IconData>{
  'Overview': Icons.dashboard_outlined,
  'Content and papers': Icons.menu_book_outlined,
  'Review and quality': Icons.fact_check_outlined,
  'People and support': Icons.support_agent_rounded,
  'Moderation': Icons.shield_outlined,
  'Operations': Icons.settings_suggest_outlined,
  'Money': Icons.payments_outlined,
  'Stall and expo': Icons.storefront_outlined,
  'Admin': Icons.admin_panel_settings_outlined,
};

/// A Desk section in the sidebar. [roles] empty means every Desk role. The server checks the role again on every call, and
/// each set below mirrors that check (see docs/ops/DESK_ROLES_AND_NAVIGATION.md). Declaration order is the sidebar order.
enum DeskSection {
  // Overview
  home('Overview', 'Home', Icons.home_outlined, {}),
  notifications(
    'Overview',
    'Notifications',
    Icons.notifications_none_rounded,
    {},
  ),
  // Content and papers
  studio('Content and papers', 'Studio', Icons.edit_note_rounded, {
    'CREATOR',
    'ADMIN',
  }),
  questionBank('Content and papers', 'Questions', Icons.table_rows_outlined, {
    'CREATOR',
    'REVIEWER',
    'OPS',
    'ADMIN',
  }),
  tracks('Content and papers', 'Tracks', Icons.layers_outlined, {
    'OPS',
    'ADMIN',
  }),
  papers('Content and papers', 'Question papers', Icons.description_outlined, {
    'OPS',
    'ADMIN',
  }),
  paperSources(
    'Content and papers',
    'Paper sources',
    Icons.travel_explore_outlined,
    {'OPS', 'ADMIN'},
  ),
  paperCoverage(
    'Content and papers',
    'Paper coverage',
    Icons.stacked_bar_chart,
    {'OPS', 'ADMIN'},
  ),
  contentCoverage(
    'Content and papers',
    'Content coverage',
    Icons.analytics_outlined,
    {'OPS', 'ADMIN'},
  ),
  mocks('Content and papers', 'Mock tests', Icons.timer_outlined, {
    'OPS',
    'ADMIN',
  }),
  // Review and quality
  review('Review and quality', 'Review', Icons.fact_check_outlined, {
    'REVIEWER',
    'ADMIN',
  }),
  paperQuestions('Review and quality', 'Paper questions', Icons.rule_rounded, {
    'REVIEWER',
    'OPS',
    'ADMIN',
  }),
  corrections(
    'Review and quality',
    'Correction log',
    Icons.report_gmailerrorred_outlined,
    {'REVIEWER', 'ADMIN'},
  ),
  automationLog(
    'Review and quality',
    'Automation log',
    Icons.smart_toy_outlined,
    {'OPS', 'ADMIN'},
  ),
  // People and support
  support('People and support', 'Support', Icons.support_agent_rounded, {
    'SUPPORT_AGENT',
    'ADMIN',
  }),
  users('People and support', 'Users', Icons.people_alt_outlined, {
    'SUPPORT_AGENT',
    'OPS',
    'ADMIN',
  }),
  // Moderation
  moderation('Moderation', 'Reports and cases', Icons.shield_outlined, {
    'MODERATOR',
    'ADMIN',
  }),
  feed('Moderation', 'Feed', Icons.dynamic_feed_outlined, {
    'MODERATOR',
    'ADMIN',
  }),
  // Operations
  opsHome('Operations', 'Ops', Icons.dashboard_customize_outlined, {
    'OPS',
    'ADMIN',
  }),
  examChanges('Operations', 'Exam changes', Icons.event_note_outlined, {
    'OPS',
    'ADMIN',
  }),
  examAlerts('Operations', 'Exam Alerts', Icons.campaign_outlined, {
    'OPS',
    'ADMIN',
  }),
  growth('Operations', 'Growth', Icons.insights_outlined, {'OPS', 'ADMIN'}),
  focusApps('Operations', 'Distracting apps', Icons.app_blocking_outlined, {
    'OPS',
    'ADMIN',
  }),
  flags('Operations', 'Flags and switches', Icons.toggle_on_outlined, {
    'OPS',
    'ADMIN',
  }),
  institutions('Operations', 'Institutions', Icons.school_outlined, {
    'ADMIN',
    'INSTITUTION_ADMIN',
  }),
  // Money
  finance('Money', 'Finance', Icons.payments_outlined, {'FINANCE', 'ADMIN'}),
  sparksSkins('Money', 'Sparks and skins', Icons.palette_outlined, {
    'OPS',
    'FINANCE',
    'SUPPORT_AGENT',
    'ADMIN',
  }),
  // Stall and expo
  stall('Stall and expo', 'Stall', Icons.storefront_outlined, {
    'OPS',
    'ADMIN',
    'SUPPORT_AGENT',
  }),
  stickers(
    'Stall and expo',
    'Sticker codes',
    Icons.verified_outlined,
    stickerCodeRoles,
  ),
  challenges('Stall and expo', 'Challenges', Icons.emoji_events_outlined, {
    'OPS',
    'ADMIN',
    'PUBLISHER',
  }),
  expoBank('Stall and expo', 'Challenge questions', Icons.quiz_outlined, {
    'OPS',
    'ADMIN',
    'PUBLISHER',
  }),
  // Admin: only ever ADMIN
  staff('Admin', 'Staff and roles', Icons.group_outlined, {'ADMIN'}),
  roleDefs('Admin', 'Role definitions', Icons.rule_folder_outlined, {'ADMIN'}),
  emailUsage('Admin', 'Email and OTP usage', Icons.forward_to_inbox_outlined, {
    'ADMIN',
  }),
  audit('Admin', 'Audit log', Icons.receipt_long_outlined, {'ADMIN'});

  const DeskSection(this.group, this.label, this.icon, this.roles);
  final String group;
  final String label;
  final IconData icon;
  final Set<String> roles;

  bool openTo(List<String> held) => roles.isEmpty
      ? held.any(deskRoleLabels.containsKey)
      : held.any(roles.contains);

  Widget build(List<String> held) => switch (this) {
    DeskSection.home => const DeskDashboard(),
    DeskSection.notifications => const DeskNotificationsScreen(),
    DeskSection.questionBank => const QuestionBankScreen(),
    DeskSection.stall => const StallScreen(),
    DeskSection.stickers => const StickerCodesScreen(),
    DeskSection.challenges => const ChallengesScreen(),
    DeskSection.expoBank => const ExpoBankScreen(),
    DeskSection.support => const SupportScreen(),
    DeskSection.users => const UsersScreen(),
    DeskSection.moderation => const ModerationScreen(),
    DeskSection.feed => const DeskFeedScreen(),
    DeskSection.review => const _ReviewHost(),
    DeskSection.corrections => const CorrectionLogScreen(),
    DeskSection.paperQuestions => const PaperQuestionsScreen(),
    DeskSection.studio => const StudioScreen(),
    DeskSection.opsHome => const _OpsHost(),
    DeskSection.examChanges => const ExamChangesScreen(),
    DeskSection.examAlerts => const ExamAlertsScreen(),
    DeskSection.growth => const GrowthScreen(),
    DeskSection.tracks => const TracksScreen(),
    DeskSection.papers => const PapersDeskScreen(),
    DeskSection.paperCoverage => const PaperCoverageScreen(),
    DeskSection.contentCoverage => ContentCoverageScreen(
      isAdmin: held.contains('ADMIN'),
    ),
    DeskSection.mocks => const MocksDeskScreen(),
    DeskSection.paperSources => const PaperSourcesScreen(),
    DeskSection.automationLog => const AutomationLogScreen(),
    DeskSection.focusApps => const FocusAppsDeskScreen(),
    DeskSection.flags => FlagsScreen(isAdmin: held.contains('ADMIN')),
    DeskSection.finance => FinanceScreen(isAdmin: held.contains('ADMIN')),
    DeskSection.sparksSkins => SparksSkinsScreen(roles: held),
    DeskSection.institutions => InstitutionsScreen(
      isAdmin: held.contains('ADMIN'),
    ),
    DeskSection.staff => const StaffScreen(),
    DeskSection.roleDefs => const RolesScreen(),
    DeskSection.emailUsage => const EmailUsageScreen(),
    DeskSection.audit => const AuditLogScreen(),
  };
}

class DeskSectionNotifier extends Notifier<DeskSection> {
  @override
  DeskSection build() => DeskSection.home;
  void go(DeskSection s) => state = s;
}

/// The open Desk section. Pages switch sections through this, so the sidebar always matches.
final deskSectionProvider = NotifierProvider<DeskSectionNotifier, DeskSection>(
  DeskSectionNotifier.new,
);

/// Desk shell (design/ui/desk): sidebar, header and the open section. The sidebar becomes an icon rail on tablets
/// and a drawer on phones. Only sections the signed-in roles can open are listed.
class DeskHome extends ConsumerWidget {
  const DeskHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(deskSignInProvider).me;
    final held = me?.roles ?? const <String>[];
    final sections = [
      for (final s in DeskSection.values)
        if (s.openTo(held)) s,
    ];
    var current = ref.watch(deskSectionProvider);
    if (!sections.contains(current)) current = DeskSection.home;
    final width = MediaQuery.sizeOf(context).width;
    final mode = width >= DeskBreak.sidebar
        ? DeskNavMode.full
        : width >= DeskBreak.rail
        ? DeskNavMode.rail
        : DeskNavMode.drawer;
    final notices = ref.watch(deskNoticesProvider).value ?? const [];
    final badges = <DeskSection, int>{};
    for (final n in notices) {
      badges[n.section] = (badges[n.section] ?? 0) + n.count;
    }
    final nav = DeskSidebar(
      sections: sections,
      current: current,
      compact: mode == DeskNavMode.rail,
      email: me?.email ?? '',
      roles: held,
      badges: badges,
      onSelect: (s) {
        ref.read(deskSectionProvider.notifier).go(s);
        if (mode == DeskNavMode.drawer) Navigator.of(context).maybePop();
      },
    );
    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: DeskColors.bg,
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: DeskColors.amber,
          onPrimary: const Color(0xFF2B1A05),
          surface: DeskColors.surface,
        ),
      ),
      child: Scaffold(
        backgroundColor: DeskColors.bg,
        drawer: mode == DeskNavMode.drawer
            ? Drawer(backgroundColor: DeskColors.bg, width: 280, child: nav)
            : null,
        body: Row(
          children: [
            if (mode != DeskNavMode.drawer) nav,
            Expanded(
              child: Column(
                children: [
                  _Header(
                    section: current,
                    showMenu: mode == DeskNavMode.drawer,
                    sections: sections,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: KeyedSubtree(
                        key: ValueKey(current),
                        child: current.build(held),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.section,
    required this.showMenu,
    required this.sections,
  });
  final DeskSection section;
  final bool showMenu;
  final List<DeskSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staging =
        ref.watch(apiConfigProvider).baseUrl.contains('staging') ||
        ref.watch(apiConfigProvider).baseUrl.contains('localhost');
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DeskColors.border)),
      ),
      child: Row(
        children: [
          if (showMenu)
            Builder(
              builder: (c) => IconButton(
                key: const Key('desk-menu'),
                tooltip: 'Menu',
                icon: const Icon(Icons.menu_rounded, color: DeskColors.text),
                onPressed: () => Scaffold.of(c).openDrawer(),
              ),
            ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (!showMenu)
                    TextSpan(
                      text: '${section.group}  /  ',
                      style: const TextStyle(color: DeskColors.muted),
                    ),
                  TextSpan(
                    text: section.label,
                    style: const TextStyle(
                      color: DeskColors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17),
            ),
          ),
          DeskSearchButton(sections: sections),
          const SizedBox(width: 8),
          const DeskBell(),
          const SizedBox(width: 8),
          DeskChip(
            staging ? 'Staging' : 'Production',
            color: staging ? DeskColors.info : DeskColors.danger,
            solid: true,
          ),
          const SizedBox(width: 12),
          TextButton.icon(
            key: const Key('desk-logout'),
            onPressed: ref.read(deskSignInProvider.notifier).logout,
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
              color: DeskColors.danger,
            ),
            label: Text(
              MediaQuery.sizeOf(context).width < 480 ? '' : 'Log out',
              style: const TextStyle(
                color: DeskColors.danger,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewHost extends ConsumerWidget {
  const _ReviewHost();
  @override
  Widget build(BuildContext context, WidgetRef ref) => ReviewScreen(
    onOpenCorrections: () =>
        ref.read(deskSectionProvider.notifier).go(DeskSection.corrections),
  );
}

class _OpsHost extends ConsumerWidget {
  const _OpsHost();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void go(DeskSection s) => ref.read(deskSectionProvider.notifier).go(s);
    return OpsHomeScreen(
      onExamChanges: () => go(DeskSection.examChanges),
      onAlerts: () => go(DeskSection.examAlerts),
      onFlags: () => go(DeskSection.flags),
    );
  }
}
