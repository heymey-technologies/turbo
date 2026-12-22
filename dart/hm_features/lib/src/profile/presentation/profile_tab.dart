import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../../tracks/application/tracks_provider.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../../progress/application/progress_controller.dart';
import '../../progress/application/trophies_controller.dart';
import '../../progress/presentation/trophies_screen.dart';
import '../../feed/presentation/feed_screens.dart' show PublicProfileScreen;
import '../../social/presentation/follow_counts.dart';
import '../../study_map/application/study_providers.dart';
import '../../store/application/cosmetics_controller.dart';
import '../application/profile_controller.dart';
import '../../feed/application/feed_controller.dart';
import '../../guardian/presentation/guardian_screens.dart';
import 'name_screen.dart';

/// Profile (§10.5, release 2.1 item 8): the learner. Avatar, name, exam, progress, trophies and posts.
/// Every control (account, privacy, alerts, appearance, deletion) lives on [SettingsScreen].
class ProfileTab extends ConsumerWidget {
  const ProfileTab({
    super.key,
    this.onOpenReadiness,
    this.onOpenReports,
    this.onOpenAlerts,
    this.onOpenAlertSettings,
    this.onReplayStory,
    this.onOpenSticker,
    this.onOpenLeaderboard,
    this.onOpenPlan,
    this.onOpenSquad,
    this.onOpenFocus,
    this.onOpenHelp,
    this.onOpenLimits,
    this.onOpenPapers,
    this.onOpenSettings,
    this.onOpenJourney,
    this.onOpenLibrary,
    this.onOpenWellbeing,
    this.onOpenCurrentAffairs,
  });

  /// Library (papers, written papers, saved, glossary), Wellbeing and Current affairs. Hidden when null.
  final VoidCallback? onOpenLibrary;
  final VoidCallback? onOpenWellbeing;
  final VoidCallback? onOpenCurrentAffairs;

  /// Opens Settings. Hidden when null.
  final VoidCallback? onOpenSettings;

  /// Opens My journey: lamps, trophies, study days and collections (release 2.3). Hidden when null.
  final VoidCallback? onOpenJourney;

  /// Previous year question papers (BOLT-0136). Hidden when null.
  final VoidCallback? onOpenPapers;

  /// Study Timer, Help, and Warnings and appeals (BOLT-0132, BOLT-0134). Hidden when null.
  final VoidCallback? onOpenFocus;
  final VoidCallback? onOpenHelp;
  final VoidCallback? onOpenLimits;

  /// Opens My Plan. Hidden when null.
  final VoidCallback? onOpenPlan;

  /// Opens Squads. Hidden when null.
  final VoidCallback? onOpenSquad;

  /// Profile links (§10.5 Profile: Readiness Meter, reports, Exam Alerts, settings). Hidden when null.
  final VoidCallback? onOpenReadiness;
  final VoidCallback? onOpenReports;
  final VoidCallback? onOpenAlerts;
  final VoidCallback? onOpenAlertSettings;

  /// Replays "The Lamplighter" story (BOLT-0111). Hidden when null.
  final VoidCallback? onReplayStory;

  /// Opens "Collect your sticker". Hidden when null.
  final VoidCallback? onOpenSticker;

  /// BOLT-0113: shows Trophies and the weekly leaderboard link when set.
  final VoidCallback? onOpenLeaderboard;

  /// Profile links that have somewhere to go (a null callback hides its tile).
  List<(String, String, IconData, VoidCallback)> get _links => [
    ('profile-plan', 'My plan', Icons.calendar_month_outlined, onOpenPlan),
    (
      'profile-readiness',
      'Readiness',
      Icons.insights_outlined,
      onOpenReadiness,
    ),
    (
      'profile-reports',
      'Sunday Reports',
      Icons.event_note_outlined,
      onOpenReports,
    ),
    ('profile-alerts', 'Exam Alerts', Icons.campaign_outlined, onOpenAlerts),
    (
      'profile-replay-story',
      'Replay the story',
      Icons.auto_stories_outlined,
      onReplayStory,
    ),
    (
      'profile-sticker',
      'Your sticker code',
      Icons.confirmation_number_outlined,
      onOpenSticker,
    ),
    ('profile-focus', 'Study Timer', Icons.timer_outlined, onOpenFocus),
    (
      'profile-papers',
      'Question papers',
      Icons.description_outlined,
      onOpenPapers,
    ),
    ('profile-library', 'Library', Icons.local_library_outlined, onOpenLibrary),
    (
      'profile-current-affairs',
      'Current affairs',
      Icons.newspaper_outlined,
      onOpenCurrentAffairs,
    ),
    ('profile-squad', 'Squads', Icons.groups_outlined, onOpenSquad),
    (
      'profile-wellbeing',
      'Wellbeing',
      Icons.favorite_border_rounded,
      onOpenWellbeing,
    ),
    ('profile-help', 'Help', Icons.support_agent_outlined, onOpenHelp),
    (
      'profile-limits',
      'Warnings and appeals',
      Icons.shield_outlined,
      onOpenLimits,
    ),
  ].where((l) => l.$4 != null).map((l) => (l.$1, l.$2, l.$3, l.$4!)).toList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider);
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final progress = ref.watch(myProgressProvider).value;
    final trophyCount = ref.watch(trophyListProvider).value?.items.length;
    final exam = ref.watch(mainExamCodeProvider).value;
    final map = exam == null ? null : ref.watch(studyMapProvider(exam)).value;
    final lit = map?.subjects
        .expand((s) => s.topics)
        .where((t) => t.lamp.lit)
        .length;
    return me.when(
      loading: () => const HmSkeletonList(label: 'Loading your profile'),
      error: (e, _) => HmErrorView(
        message: messageOf(e),
        onRetry: () => ref.invalidate(meProvider),
      ),
      data: (user) {
        final name = (user.nickname ?? '').trim().isNotEmpty
            ? user.nickname!.trim()
            : (user.isGuest ? 'Guest' : 'Add your name');
        final examTitle = exam == null ? null : examName(exam);
        final canOpenPublic = !user.isGuest && !user.isMinor;
        final header = HmCard(
          key: const Key('profile-header'),
          onTap: canOpenPublic
              ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PublicProfileScreen(userId: user.id),
                  ),
                )
              : null,
          child: Row(
            children: [
              HmAvatar(
                avatarKey: user.avatarKey,
                frame: ref.watch(myFrameColoursProvider),
                decor: ref.watch(myAvatarDecorProvider),
                name: name,
                size: 84,
              ),
              const SizedBox(width: HmSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      [
                        ?examTitle,
                        if (progress != null) 'Level ${progress.level}',
                      ].join(' · '),
                      style: text.bodyLarge,
                    ),
                    if (user.email case final email?)
                      Text(
                        email,
                        key: const Key('profile-email'),
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    if (progress != null) ...[
                      const SizedBox(height: HmSpace.sm),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${progress.xp}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' / ${progress.nextLevelXp} XP to Level ${progress.level + 1}',
                            ),
                          ],
                        ),
                        style: text.bodySmall,
                      ),
                      const SizedBox(height: HmSpace.xs),
                      HmProgressBar(
                        value: progress.levelFraction,
                        semanticLabel:
                            '${(progress.levelFraction * 100).round()}% of the way to level ${progress.level + 1}',
                      ),
                    ],
                    if (canOpenPublic) ...[
                      const SizedBox(height: HmSpace.xs),
                      MyFollowCounts(userId: user.id, compact: true),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );

        final trophies = HmCard(
          key: const Key('profile-trophies'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TrophiesScreen()),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trophies',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              if (trophyCount != null)
                Text(
                  '${progress?.trophies.length ?? 0} of $trophyCount unlocked',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              const SizedBox(height: HmSpace.sm),
              if (progress == null || progress.trophies.isEmpty)
                Text(
                  'Light your first lamp to earn your first trophy.',
                  style: text.bodyMedium,
                )
              else
                Wrap(
                  spacing: HmSpace.sm,
                  runSpacing: HmSpace.sm,
                  children: [
                    for (final (i, t) in progress.trophies.take(3).indexed)
                      _TrophyBadge(
                        title: t.title,
                        pic: const [
                          HmPic.icTrophy,
                          HmPic.icShieldCheck,
                          HmPic.icTrophyGold,
                        ][i % 3],
                        tint: [
                          context.tint(HmTint.coral),
                          context.tint(HmTint.mint),
                          context.tint(HmTint.amber),
                        ][i % 3],
                      ),
                    if (progress.trophies.length > 3)
                      _MoreBadge(count: progress.trophies.length - 3),
                  ],
                ),
            ],
          ),
        );
        final stats = Column(
          children: [
            _StatTile(
              key: const Key('profile-lamps'),
              pic: HmPic.icDiya,
              value: lit == null ? '…' : '$lit',
              label: lit == 1 ? 'Lamp lit' : 'Lamps lit',
              color: context.tint(HmTint.amber),
            ),
            const SizedBox(height: HmSpace.md),
            _StatTile(
              key: const Key('profile-points'),
              pic: HmPic.coin,
              value: progress == null ? '…' : '${progress.points}',
              label: 'Points',
              color: context.tint(HmTint.sky),
            ),
          ],
        );

        final menu = HmCard(
          padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
          child: Column(
            children: [
              if (onOpenJourney != null)
                _MenuRow(
                  key: const Key('profile-journey'),
                  icon: Icons.auto_graph_rounded,
                  label: 'My journey',
                  onTap: onOpenJourney!,
                ),
              _MenuRow(
                key: const Key('profile-edit-name'),
                icon: Icons.face_rounded,
                label: 'Name and avatar',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const NameScreen()),
                ),
              ),
              if (user.email case final guardianEmail?)
                _MenuRow(
                  key: const Key('profile-guardian'),
                  icon: Icons.family_restroom_rounded,
                  label: 'Parent or guardian',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GuardianHomeScreen(email: guardianEmail),
                    ),
                  ),
                ),
              for (final (key, label, icon, onTap) in _links)
                _MenuRow(key: Key(key), icon: icon, label: label, onTap: onTap),
              if (onOpenLeaderboard != null)
                _MenuRow(
                  key: const Key('profile-open-leaderboard'),
                  icon: Icons.leaderboard_outlined,
                  label: 'Weekly leaderboard',
                  onTap: onOpenLeaderboard!,
                ),
              if (onOpenSettings != null)
                _MenuRow(
                  key: const Key('profile-settings'),
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: onOpenSettings!,
                ),
            ],
          ),
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            HmSpace.lg,
            HmSpace.lg,
            HmSpace.lg,
            120,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HmEnter(child: header),
                    if (user.isGuest) ...[
                      const SizedBox(height: HmSpace.md),
                      HmCard(
                        color: context.tint(HmTint.amber),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Save your progress',
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: HmSpace.sm),
                            Text(
                              'You are trying HeyMey as a guest. Sign in with your email to keep your progress. '
                              'A guest account that is not saved is deleted after a while.',
                              style: text.bodyMedium,
                            ),
                            const SizedBox(height: HmSpace.md),
                            HmPrimaryButton(
                              key: const Key('profile-save-progress'),
                              label: 'Save your progress',
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SaveProgressScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: HmSpace.md),
                    const SizedBox(height: HmSpace.md),
                    HmEnter(
                      index: 1,
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: trophies),
                            const SizedBox(width: HmSpace.md),
                            Expanded(child: stats),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: HmSpace.md),
                    HmEnter(index: 2, child: menu),
                    const SizedBox(height: HmSpace.md),
                    HmEnter(index: 3, child: _MyPosts(userId: user.id)),
                    const SizedBox(height: HmSpace.md),
                    Center(
                      child: Text(
                        "HeyMey is still being built. Thanks for trying it early.",
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// My recent posts, so Profile shows what I share as well as how I study.
class _MyPosts extends ConsumerWidget {
  const _MyPosts({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final profile = ref.watch(publicProfileProvider(userId));
    return HmCard(
      key: const Key('profile-posts'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Posts',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.sm),
          switch (profile) {
            AsyncData(:final value) when value.recentPosts.isEmpty => Text(
              'You have not posted yet. Share a note or a question from the + button.',
              style: text.bodyMedium,
            ),
            AsyncData(:final value) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${value.posts} ${value.posts == 1 ? 'post' : 'posts'} · '
                  '${value.followers} ${value.followers == 1 ? 'follower' : 'followers'}',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
                for (final post in value.recentPosts.take(3))
                  Padding(
                    padding: const EdgeInsets.only(top: HmSpace.sm),
                    child: Text(
                      post.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                  ),
              ],
            ),
            AsyncError() => Text(
              'Your posts could not load. They are safe; open Profile again to retry.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
            _ => const HmLoadingView(label: 'Loading your posts'),
          },
        ],
      ),
    );
  }
}

class _TrophyBadge extends StatelessWidget {
  const _TrophyBadge({
    required this.title,
    required this.pic,
    required this.tint,
  });

  final String title;
  final HmPic pic;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(HmSpace.sm),
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(HmRadius.md),
            ),
            child: HmPicture(pic),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _MoreBadge extends StatelessWidget {
  const _MoreBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.hm.surface,
        borderRadius: BorderRadius.circular(HmRadius.md),
        border: Border.all(color: context.hm.outline, width: 1.5),
      ),
      child: Text(
        '+$count\nmore',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    super.key,
    required this.pic,
    required this.value,
    required this.label,
    required this.color,
  });

  final HmPic pic;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HmCard(
      color: color,
      semanticLabel: '$value $label',
      child: Row(
        children: [
          HmPicture(pic, width: 48, height: 48),
          const SizedBox(width: HmSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: text.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(label, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final color = p.text;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: p.textMuted),
      title: Text(
        label,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: p.textMuted),
    );
  }
}

/// Explains the 7-day grace period in simple English, then confirms with an email code (§38 step 7).
class DeleteAccountScreen extends ConsumerWidget {
  const DeleteAccountScreen({super.key, required this.email});

  final String email;

  static const explanation =
      'When you delete your account, we wait 7 days first. '
      'If you sign in again within 7 days, your account comes back and nothing is lost. '
      'After 7 days, we erase your personal data for good. '
      'We keep payment records only because the law asks us to.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deleteAccountProvider);
    final c = ref.read(deleteAccountProvider.notifier);
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Delete account',
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.xl),
        children: switch (state.step) {
          DeleteStep.explain => [
            Text(explanation, style: text.bodyLarge),
            const SizedBox(height: 16),
            Text(
              'We will send a code to $email to confirm.',
              style: text.bodyLarge,
            ),
            if (state.error != null) ...[
              const SizedBox(height: 12),
              Text(
                state.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            HmPrimaryButton(
              key: const Key('delete-send-code'),
              label: 'Send code',
              busy: state.busy,
              onPressed: () => c.sendCode(email),
            ),
            const SizedBox(height: 8),
            HmSecondaryButton(
              label: 'Not now',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
          DeleteStep.code => [
            Text('Enter the code we sent to $email.', style: text.bodyLarge),
            const SizedBox(height: 16),
            HmCodeEntry(
              onSubmit: c.confirm,
              onResend: () => c.sendCode(email),
              resendAfter: Duration(seconds: state.resendAfterSeconds),
              errorText: state.error,
              busy: state.busy,
              submitLabel: 'Delete my account',
            ),
          ],
          DeleteStep.scheduled => [
            Text(
              'Your account will be deleted on ${_date(state.scheduledFor!)}. '
              'Sign in before then if you change your mind.',
              key: const Key('delete-scheduled'),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 24),
            HmPrimaryButton(
              label: 'Done',
              onPressed: () {
                c.finish();
                Navigator.of(context).maybePop();
              },
            ),
          ],
        },
      ),
    );
  }

  static String _date(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', //
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final ist = d.toUtc().add(const Duration(hours: 5, minutes: 30));
    return '${ist.day} ${months[ist.month - 1]} ${ist.year}';
  }
}

/// "Your data choices": each OPTIONAL purpose as a switch, saved at once.
class DataChoicesSection extends ConsumerWidget {
  const DataChoicesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choices = ref.watch(dataChoicesProvider);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Your data choices', style: text.titleMedium),
        ),
        const SizedBox(height: 4),
        Text(
          'Switch these on or off any time. The app works either way.',
          style: text.bodyMedium,
        ),
        choices.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(HmSpace.lg),
            child: HmLoadingView(label: 'Loading your data choices'),
          ),
          error: (e, _) => HmErrorView(
            message: messageOf(e),
            onRetry: () => ref.invalidate(dataChoicesProvider),
          ),
          data: (c) => Column(
            children: [
              for (final p in c.optional)
                SwitchListTile(
                  key: Key('data-choice-${p.purpose}'),
                  title: Text(p.title),
                  subtitle: Text(p.description),
                  value: c.granted(p.purpose),
                  onChanged: (on) async {
                    try {
                      await ref
                          .read(dataChoicesProvider.notifier)
                          .setOptional(p.purpose, on);
                    } on Exception catch (e) {
                      if (context.mounted) showFailure(context, e);
                    }
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Privacy Policy, Terms of Use and the grievance contact.
class LegalLinks extends ConsumerWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opener = ref.read(linkOpenerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          key: const Key('privacy-link'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => opener.open(privacyUrl),
          child: const Text('Privacy Policy'),
        ),
        TextButton(
          key: const Key('terms-link'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => opener.open(termsUrl),
          child: const Text('Terms of Use'),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: SelectableText('Questions or complaints: $grievanceEmail'),
        ),
      ],
    );
  }
}

/// Guest mode "Save your progress": email, then the 6-digit code. Same account when the email is new;
/// when the email already has an account, the app says plainly that the guest progress was not moved.
class SaveProgressScreen extends ConsumerStatefulWidget {
  const SaveProgressScreen({super.key});

  @override
  ConsumerState<SaveProgressScreen> createState() => _SaveProgressScreenState();
}

class _SaveProgressScreenState extends ConsumerState<SaveProgressScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(saveProgressProvider);
    final c = ref.read(saveProgressProvider.notifier);
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Save your progress',
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.xl),
        children: switch (state.step) {
          SaveProgressStep.email => [
            Text(
              'We will send a 6-digit code to your email. You do not need a password.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('save-progress-email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.mail_outline_rounded),
                errorText: state.error,
              ),
              onSubmitted: c.sendCode,
            ),
            const SizedBox(height: 16),
            HmPrimaryButton(
              key: const Key('save-progress-send'),
              label: 'Send code',
              busy: state.busy,
              onPressed: () => c.sendCode(_email.text),
            ),
          ],
          SaveProgressStep.code => [
            Text(
              'Enter the code we sent to ${state.email}.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: 16),
            HmCodeEntry(
              onSubmit: c.confirm,
              onResend: () => c.sendCode(state.email),
              resendAfter: Duration(seconds: state.resendAfterSeconds),
              errorText: state.error,
              busy: state.busy,
            ),
          ],
          SaveProgressStep.done => [
            Text(
              state.merged
                  ? 'Your progress is saved. Sign in with ${state.email} on any phone to continue.'
                  : '${state.email} already has a HeyMey account, so you are now signed in to it. '
                        'Your guest progress was not moved into that account.',
              key: const Key('save-progress-result'),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 16),
            HmPrimaryButton(
              label: 'Done',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        },
      ),
    );
  }
}
