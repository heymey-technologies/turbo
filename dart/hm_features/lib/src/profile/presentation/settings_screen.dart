import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../alerts/application/alerts_controller.dart';
import '../../alerts/domain/alert_models.dart';
import '../../common/feedback.dart';
import '../../engage/application/analytics.dart';
import '../../engage/presentation/engage_settings.dart';
import '../../social/application/direct_providers.dart';
import '../../social/presentation/follow_requests_screen.dart';
import '../application/profile_controller.dart';
import '../application/settings_controller.dart';
import 'passkeys_sheet.dart';
import 'profile_tab.dart';

/// Settings (release 2.1, item 8). Every control the app has lives here, grouped the way people look for them.
/// Each switch saves at once and says so if it could not.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    super.key,
    this.onOpenExams,
    this.onOpenAlertSettings,
    this.onOpenFocus,
    this.onOpenAllowedApps,
    this.onOpenHelp,
    this.onOpenGuide,
    this.onEditProfile,
  });

  /// Change the exams I study for. Hidden when null.
  final VoidCallback? onOpenExams;
  final VoidCallback? onOpenAlertSettings;
  final VoidCallback? onOpenFocus;
  final VoidCallback? onOpenAllowedApps;
  final VoidCallback? onOpenHelp;

  /// Opens "How HeyMey works". Hidden when null.
  final VoidCallback? onOpenGuide;

  /// Name and avatar. Hidden when null.
  final VoidCallback? onEditProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider);
    return HmScreen(
      title: 'Settings',
      body: me.when(
        loading: () => const HmSkeletonList(label: 'Loading your settings'),
        error: (e, _) => HmErrorView(
          message: failureOf(e).message,
          onRetry: () => ref.invalidate(meProvider),
        ),
        data: (user) => _SettingsList(user: user, screen: this),
      ),
    );
  }
}

class _SettingsList extends ConsumerWidget {
  const _SettingsList({required this.user, required this.screen});

  final MeInfo user;
  final SettingsScreen screen;

  Future<void> _save(BuildContext context, Future<void> Function() f) async {
    try {
      await f();
    } on Object catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.read(meProvider.notifier);
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final version = ref.watch(apiConfigProvider).appVersion;
    final theme = ref.watch(themeModeProvider);
    final studying = ref.watch(showStudyingProvider);
    final alerts = ref.watch(alertSettingsProvider).value?.settings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.sm,
        HmSpace.lg,
        HmSpace.xxxl,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Section(
                  title: 'Account',
                  children: [
                    if (screen.onEditProfile != null)
                      _Row(
                        key: const Key('settings-name'),
                        icon: Icons.face_rounded,
                        label: 'Name and avatar',
                        value: user.nickname?.trim().isNotEmpty == true
                            ? user.nickname!.trim()
                            : 'Not set',
                        onTap: screen.onEditProfile,
                      ),
                    _Row(
                      key: const Key('settings-email'),
                      icon: Icons.alternate_email_rounded,
                      label: 'Email',
                      value: user.email ?? 'Guest, no email yet',
                    ),
                    if (screen.onOpenExams != null)
                      _Row(
                        key: const Key('settings-exams'),
                        icon: Icons.school_outlined,
                        label: 'My exams',
                        value: 'Up to 3 exams',
                        onTap: screen.onOpenExams,
                      ),
                    if (user.email != null)
                      _Row(
                        key: const Key('settings-passkeys'),
                        icon: Icons.fingerprint_rounded,
                        label: 'Passkeys',
                        value: 'Sign in with your screen lock',
                        onTap: () => showPasskeysSheet(context),
                      ),
                    if (user.email != null)
                      const _Row(
                        key: Key('settings-password'),
                        icon: Icons.password_rounded,
                        label: 'Password',
                        value:
                            'To change it, sign out and choose "Forgot password?"',
                      ),
                    _Row(
                      key: const Key('logout'),
                      icon: Icons.logout_rounded,
                      label: 'Sign out',
                      onTap: () => me.logout(),
                    ),
                    _Row(
                      key: const Key('logout-all'),
                      icon: Icons.devices_other_rounded,
                      label: 'Sign out of all devices',
                      value: 'Use this if you lost a phone',
                      onTap: () => me.logout(allDevices: true),
                    ),
                  ],
                ),
                _Section(
                  title: 'Privacy',
                  children: [
                    _Switch(
                      tileKey: const Key('settings-leaderboards'),
                      label: 'Show me on rankings',
                      help: user.isMinor
                          ? 'Learners under 18 are never shown on rankings.'
                          : 'Others see your display name and score. Nothing else.',
                      value: !user.hideFromLeaderboards && !user.isMinor,
                      onChanged: user.isMinor
                          ? null
                          : (on) => _save(
                              context,
                              () => me.setHideFromLeaderboards(!on),
                            ),
                    ),
                    _Switch(
                      tileKey: const Key('settings-show-studying'),
                      label: 'Show my group when I am studying',
                      help: switch (studying) {
                        AsyncData(value: null) => 'Join a group to use this.',
                        AsyncError() =>
                          'Could not load your groups. Pull back and open Settings again.',
                        _ =>
                          'Your groups see "studying now" and your hours this week.',
                      },
                      value: studying.value ?? false,
                      onChanged: studying.value == null
                          ? null
                          : (on) => _save(
                              context,
                              () => ref
                                  .read(showStudyingProvider.notifier)
                                  .set(on),
                            ),
                    ),
                    if (!user.isMinor) _SocialPrivacy(save: _save),
                    _AnalyticsSwitch(isMinor: user.isMinor, save: _save),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: HmSpace.md),
                      child: DataChoicesSection(),
                    ),
                  ],
                ),
                _Section(
                  title: 'Notifications',
                  children: [
                    _Row(
                      key: const Key('settings-alerts'),
                      icon: Icons.notifications_outlined,
                      label: 'Alerts, reminders and quiet hours',
                      value: alerts == null ? null : _alertSummary(alerts),
                      onTap: screen.onOpenAlertSettings,
                    ),
                    const StudyReminderTile(),
                  ],
                ),
                if (screen.onOpenFocus != null ||
                    screen.onOpenAllowedApps != null)
                  _Section(
                    title: 'Focus',
                    children: [
                      if (screen.onOpenFocus != null)
                        _Row(
                          key: const Key('settings-focus'),
                          icon: Icons.timer_outlined,
                          label: 'Study Timer and app blocking',
                          onTap: screen.onOpenFocus,
                        ),
                      if (screen.onOpenAllowedApps != null)
                        _Row(
                          key: const Key('settings-allowed-apps'),
                          icon: Icons.apps_rounded,
                          label: 'Apps allowed while focusing',
                          onTap: screen.onOpenAllowedApps,
                        ),
                    ],
                  ),
                _Section(
                  title: 'Appearance',
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        HmSpace.md,
                        HmSpace.sm,
                        HmSpace.md,
                        HmSpace.sm,
                      ),
                      child: SegmentedButton<ThemeMode>(
                        key: const Key('settings-theme'),
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('Phone'),
                            icon: Icon(Icons.smartphone_rounded),
                          ),
                        ],
                        selected: {theme},
                        onSelectionChanged: (s) =>
                            ref.read(themeModeProvider.notifier).set(s.first),
                      ),
                    ),
                    _Switch(
                      tileKey: const Key('calm-mode'),
                      label: 'Calm Mode',
                      help:
                          'Simpler screens and fewer games. Same account, same progress.',
                      value: user.calmMode,
                      onChanged: (on) =>
                          _save(context, () => me.setCalmMode(on)),
                    ),
                    _Switch(
                      tileKey: const Key('settings-lite'),
                      label: 'Lite Mode',
                      help: user.liteMode == null
                          ? 'Automatic: on for phones with 3 GB of memory or less. Fewer animations, less battery.'
                          : 'Fewer animations and smaller pictures. Saves battery and data.',
                      value: user.liteMode ?? false,
                      onChanged: (on) =>
                          _save(context, () => me.setLiteMode(on)),
                    ),
                    if (user.liteMode != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          key: const Key('settings-lite-auto'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () =>
                              _save(context, () => me.setLiteMode(null)),
                          child: const Text('Let the app decide'),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        HmSpace.md,
                        0,
                        HmSpace.md,
                        HmSpace.md,
                      ),
                      child: Text(
                        'Text size follows your phone. Change it in your phone\'s display settings; '
                        'HeyMey works up to twice the normal size.',
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ),
                  ],
                ),
                _Section(
                  title: 'Your data',
                  children: [
                    ExportDataTile(onFallback: screen.onOpenHelp),
                    // A guest has no email to confirm deletion with; unsaved guest accounts are deleted
                    // automatically.
                    if (user.email case final email?)
                      _Row(
                        key: const Key('delete-account'),
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete account',
                        value: user.deletionScheduledFor == null
                            ? 'We wait 7 days before erasing anything'
                            : 'Already scheduled. Signing in cancels it.',
                        danger: true,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DeleteAccountScreen(email: email),
                          ),
                        ),
                      ),
                  ],
                ),
                _Section(
                  title: 'Help and legal',
                  children: [
                    if (screen.onOpenGuide != null)
                      _Row(
                        key: const Key('settings-guide'),
                        icon: Icons.lightbulb_outline,
                        label: 'How HeyMey works',
                        onTap: screen.onOpenGuide,
                      ),
                    if (screen.onOpenHelp != null)
                      _Row(
                        key: const Key('settings-help'),
                        icon: Icons.support_agent_outlined,
                        label: 'Help and appeals',
                        onTap: screen.onOpenHelp,
                      ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: HmSpace.xs),
                      child: LegalLinks(),
                    ),
                  ],
                ),
                const SizedBox(height: HmSpace.md),
                Center(
                  child: Text(
                    'HeyMey $version',
                    key: const Key('settings-version'),
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _alertSummary(AlertSettingsView s) {
    String clock(int m) =>
        '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
    final parts = <String>[
      s.examAlerts ? 'Exam alerts on' : 'Exam alerts off',
      if (s.studyReminders) 'reminder at ${clock(s.morningAlertMinute)}',
      if (s.quietEnabled)
        'quiet ${clock(s.quietStartMinute)} to ${clock(s.quietEndMinute)}',
    ];
    return parts.join(', ');
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: HmSpace.xs,
              bottom: HmSpace.sm,
            ),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: text.titleSmall?.copyWith(
                  color: p.textMuted,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          HmCard(
            padding: const EdgeInsets.symmetric(vertical: HmSpace.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return ListTile(
      minTileHeight: 56,
      onTap: onTap,
      leading: Icon(icon, color: danger ? p.error : p.textMuted),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: danger ? p.error : p.text,
        ),
      ),
      subtitle: value == null ? null : Text(value!),
      trailing: onTap == null
          ? null
          : Icon(Icons.chevron_right_rounded, color: p.textMuted),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.tileKey,
    required this.label,
    required this.help,
    required this.value,
    required this.onChanged,
  });

  /// On the SwitchListTile itself, so tests can read its value.
  final Key tileKey;
  final String label;
  final String help;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return SwitchListTile(
      key: tileKey,
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(help),
      activeTrackColor: p.primary,
      activeThumbColor: Colors.white,
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Private account, who may message me, and the follow requests waiting for me (r29). Both switches start off.
class _SocialPrivacy extends ConsumerWidget {
  const _SocialPrivacy({required this.save});

  final Future<void> Function(BuildContext, Future<void> Function()) save;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final social = ref.watch(mySocialProvider);
    final requests = ref.watch(followRequestCountProvider).value ?? 0;
    return social.when(
      loading: () => const ListTile(
        key: Key('settings-social-loading'),
        title: Text('Account privacy'),
        subtitle: Text('Loading your options'),
      ),
      error: (e, _) => ListTile(
        key: const Key('settings-social-error'),
        leading: const Icon(Icons.error_outline_rounded),
        title: const Text('Account privacy did not load'),
        subtitle: Text(failureOf(e).message),
        trailing: TextButton(
          onPressed: () => ref.invalidate(mySocialProvider),
          child: const Text('Try again'),
        ),
      ),
      data: (s) => Column(
        children: [
          _Switch(
            tileKey: const Key('settings-private-account'),
            label: 'Private account',
            help: s.isPrivate
                ? 'Only people you accept can follow you and see your posts.'
                : 'Anyone can follow you and see your posts. Turn this on to approve each follower.',
            value: s.isPrivate,
            onChanged: (on) => save(
              context,
              () => ref.read(mySocialProvider.notifier).setPrivate(on),
            ),
          ),
          _Switch(
            tileKey: const Key('settings-dm-anyone'),
            label: 'Anyone can message me',
            help: s.allowDmFromAnyone
                ? 'Any learner can start a chat with you.'
                : 'Only people you follow, who also follow you, can message you.',
            value: s.allowDmFromAnyone,
            onChanged: (on) => save(
              context,
              () => ref.read(mySocialProvider.notifier).setAllowDm(on),
            ),
          ),
          _Row(
            key: const Key('settings-follow-requests'),
            icon: Icons.person_add_alt_1_rounded,
            label: 'Follow requests',
            value: requests == 0
                ? 'None waiting'
                : (requests == 1
                      ? '1 person is waiting'
                      : '$requests people are waiting'),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FollowRequestsScreen(),
                ),
              );
              ref.invalidate(followRequestCountProvider);
            },
          ),
        ],
      ),
    );
  }
}

/// Product analytics, off until the learner turns it on. Under-18 accounts cannot turn it on.
class _AnalyticsSwitch extends ConsumerWidget {
  const _AnalyticsSwitch({required this.isMinor, required this.save});

  final bool isMinor;
  final Future<void> Function(BuildContext, Future<void> Function()) save;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(analyticsConsentProvider);
    final v = c.value;
    return _Switch(
      tileKey: const Key('settings-analytics'),
      label: v?.title ?? 'Share how you use the app',
      help: isMinor
          ? 'Off for learners under 18. It cannot be turned on.'
          : switch (c) {
              AsyncError() =>
                'Could not load this setting. Check your connection and open Settings again.',
              AsyncLoading() when v == null => 'Loading...',
              _ =>
                v!.description.isEmpty
                    ? 'Counts of what you open and finish. No name, email or what you type.'
                    : v.description,
            },
      value: !isMinor && (v?.granted ?? false),
      onChanged: isMinor || v == null
          ? null
          : (on) => save(
              context,
              () => ref.read(analyticsConsentProvider.notifier).set(on),
            ),
    );
  }
}
