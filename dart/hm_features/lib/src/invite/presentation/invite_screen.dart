import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/invite_controller.dart';

/// Invite friends (plan v2 Phase 4): my code, Copy, Share, how each invite is going and the rules in plain words.
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A friend qualified while this screen was open (after a refresh): Mey celebrates the real
    // reward. Skipped in Calm Mode, Lite Mode and with reduce motion.
    ref.listen(myReferralProvider, (prev, next) {
      final before = prev?.value?.qualified;
      final after = next.value;
      if (before != null && after != null && after.qualified > before) {
        HmCelebration.show(
          context,
          kind: HmCelebrationKind.referral,
          title: 'A friend is studying!',
          subtitle: 'You both get ${after.rewardPoints} Points.',
        );
      }
    });
    final mine = ref.watch(myReferralProvider);
    return HmScreen(
      title: 'Invite friends',
      body: mine.when(
        loading: () => const HmSkeletonList(label: 'Loading your invite code'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(myReferralProvider),
        ),
        data: (r) => RefreshIndicator(
          onRefresh: () => ref.refresh(myReferralProvider.future),
          child: _InviteBody(r: r),
        ),
      ),
    );
  }
}

class _InviteBody extends ConsumerWidget {
  const _InviteBody({required this.r});

  final MyReferral r;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    void toast(String msg) => HmToast.of(context).show(msg);

    final shareText =
        'I am preparing for my exam on HeyMey. Join with my invite code '
        '${r.code}: ${r.link}';

    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        HmCard(
          key: const Key('invite-hero'),
          color: context.tint(HmTint.sky),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const HmMey(HmPic.meySquad, size: 84),
                  const SizedBox(width: HmSpace.md),
                  Expanded(
                    child: Text(
                      'Study with friends who are preparing too.',
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HmSpace.md),
              Text('Your invite code', style: text.labelLarge),
              const SizedBox(height: HmSpace.xs),
              Semantics(
                label: 'Your invite code: ${r.code.split('').join(' ')}',
                child: ExcludeSemantics(
                  child: SelectableText(
                    r.code,
                    key: const Key('invite-code'),
                    style: text.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: HmSpace.md),
              Row(
                children: [
                  Expanded(
                    child: HmGhostButton(
                      key: const Key('invite-copy'),
                      label: 'Copy',
                      icon: Icons.copy_rounded,
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: r.code));
                        toast('Code copied');
                      },
                    ),
                  ),
                  const SizedBox(width: HmSpace.sm),
                  Expanded(
                    child: HmPrimaryButton(
                      key: const Key('invite-share'),
                      label: 'Share',
                      icon: Icons.share_rounded,
                      onPressed: () =>
                          ref.read(shareServiceProvider).shareText(shareText),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: HmSpace.lg),
        HmCard(
          key: const Key('invite-rules'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text('How it works', style: text.titleMedium),
              ),
              const SizedBox(height: HmSpace.sm),
              for (final line in [
                'Your friend signs up and enters your code in their first '
                    '${r.claimWindowDays} days.',
                'You both get ${r.rewardPoints} Points when your friend '
                    'studies on ${r.daysToQualify} different days.',
                'Points buy cosmetics; they are never money.',
                'You can be rewarded for up to ${r.monthlyCap} friends a '
                    'month. A friend who studies still gets their Points.',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.xs),
                  child: Text('• $line', style: text.bodyMedium),
                ),
            ],
          ),
        ),
        const SizedBox(height: HmSpace.lg),
        Semantics(
          header: true,
          child: Text('Your invites', style: text.titleMedium),
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          '${r.joined} joined · ${r.qualified} studied ${r.daysToQualify} '
          'days · ${r.pointsEarned} Points earned',
          key: const Key('invite-counts'),
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.sm),
        if (r.invites.isEmpty)
          Text(
            'No one has used your code yet.',
            key: const Key('invite-empty'),
            style: text.bodyMedium,
          )
        else
          for (final (i, row) in r.invites.indexed)
            _InviteTile(
              label: 'Friend ${i + 1}',
              row: row,
              days: r.daysToQualify,
            ),
        if (r.invitedBy case final by?) ...[
          const SizedBox(height: HmSpace.lg),
          Semantics(
            header: true,
            child: Text('You joined with a code', style: text.titleMedium),
          ),
          _InviteTile(label: 'You', row: by, days: r.daysToQualify),
        ],
      ],
    );
  }
}

class _InviteTile extends StatelessWidget {
  const _InviteTile({
    required this.label,
    required this.row,
    required this.days,
  });

  final String label;
  final InviteRow row;
  final int days;

  @override
  Widget build(BuildContext context) {
    final shown = row.studyDays > days ? days : row.studyDays;
    final (icon, status) = switch (row.status) {
      'rewarded' => (Icons.check_circle_rounded, 'Rewarded'),
      'studying' => (Icons.menu_book_rounded, 'Studied $shown of $days days'),
      _ => (Icons.person_add_alt_1_rounded, 'Joined'),
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(status),
    );
  }
}

/// "Have an invite code?" on the last onboarding step. Keeps the code on this phone; it is claimed after sign-in.
/// On the web app a `?ref=CODE` link fills it in.
class InviteCodeField extends ConsumerStatefulWidget {
  const InviteCodeField({super.key});

  @override
  ConsumerState<InviteCodeField> createState() => _InviteCodeFieldState();
}

class _InviteCodeFieldState extends ConsumerState<InviteCodeField> {
  final _controller = TextEditingController();
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pending = ref.read(pendingInviteCodeProvider);
    var code = await pending.read();
    if (code == null && kIsWeb) {
      code = PendingInviteCode.normalise(Uri.base.queryParameters['ref']);
      if (code != null) await pending.save(code);
    }
    if (!mounted || code == null) return;
    setState(() {
      _controller.text = code!;
      _open = true;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          key: const Key('invite-code-open'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => setState(() => _open = true),
          child: const Text('Have an invite code?'),
        ),
      );
    }
    return TextField(
      key: const Key('invite-code-field'),
      controller: _controller,
      textCapitalization: TextCapitalization.characters,
      maxLength: 12,
      decoration: const InputDecoration(
        labelText: 'Invite code (optional)',
        helperText: 'We add it once you are signed in with email.',
      ),
      onChanged: (v) => ref.read(pendingInviteCodeProvider).save(v),
    );
  }
}
