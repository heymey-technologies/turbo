import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../data/guardian_repository.dart';

/// Parent or guardian home (plan v2 Phase 7): the young people you approved, and "Approve a request".
class GuardianHomeScreen extends ConsumerWidget {
  const GuardianHomeScreen({super.key, required this.email});

  /// The guardian's own email (for the delete code).
  final String email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(guardianChildrenProvider);
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Parent or guardian',
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          Text(
            'A young person asked you to approve their HeyMey account? Enter the code from your email.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: HmSpace.md),
          HmPrimaryButton(
            key: const Key('guardian-approve-open'),
            label: 'Approve a request',
            onPressed: () => Navigator.of(context)
                .push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ApproveRequestScreen(),
                  ),
                )
                .then((_) => ref.invalidate(guardianChildrenProvider)),
          ),
          const SizedBox(height: HmSpace.xl),
          Text('Your children', style: text.titleLarge),
          const SizedBox(height: HmSpace.sm),
          children.when(
            loading: () => const HmLoadingView(label: 'Loading'),
            error: (e, _) => HmErrorView(
              message: messageOf(e),
              onRetry: () => ref.invalidate(guardianChildrenProvider),
            ),
            data: (items) => items.isEmpty
                ? Text(
                    'No one yet. When you approve a request, they appear here.',
                    key: const Key('guardian-empty'),
                    style: text.bodyMedium,
                  )
                : Column(
                    children: [
                      for (final c in items)
                        HmCard(
                          key: Key('guardian-child-${c.childId}'),
                          child: ListTile(
                            title: Text(c.displayName),
                            subtitle: Text(_statusLine(c)),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(context)
                                .push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ChildDashboardScreen(
                                      childId: c.childId,
                                      guardianEmail: email,
                                    ),
                                  ),
                                )
                                .then(
                                  (_) =>
                                      ref.invalidate(guardianChildrenProvider),
                                ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

String _statusLine(GuardianChildInfo c) => switch (c.status) {
  'paused' => 'Paused. They cannot sign in.',
  'adult' => 'Now 18. You no longer control this account.',
  'ended' => 'Account closed.',
  _ => c.adultOn == null ? 'Active' : 'Active until their 18th birthday',
};

/// Reads the notice, then approves with the emailed code. Nothing is pre-ticked.
class ApproveRequestScreen extends ConsumerStatefulWidget {
  const ApproveRequestScreen({super.key});

  @override
  ConsumerState<ApproveRequestScreen> createState() =>
      _ApproveRequestScreenState();
}

class _ApproveRequestScreenState extends ConsumerState<ApproveRequestScreen> {
  final _code = TextEditingController();
  bool _confirmed = false;
  bool _busy = false;
  String? _error;
  bool _done = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _approve(GuardianNoticeInfo notice) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(guardianRepositoryProvider)
          .approve(_code.text.trim(), notice.version);
      if (mounted) setState(() => _done = true);
    } catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decline() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(guardianRepositoryProvider).decline(_code.text.trim());
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final notice = ref.watch(_noticeProvider);
    return HmScreen(
      title: 'Approve a request',
      body: notice.when(
        loading: () => const HmLoadingView(label: 'Loading'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(_noticeProvider),
        ),
        data: (n) => _done
            ? Padding(
                padding: const EdgeInsets.all(HmSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Approved',
                      key: const Key('guardian-approved'),
                      style: text.headlineSmall,
                    ),
                    const SizedBox(height: HmSpace.md),
                    Text(
                      'Tell them to go back to HeyMey. Their account opens as soon as they sign in with their own email.',
                      style: text.bodyLarge,
                    ),
                    const SizedBox(height: HmSpace.xl),
                    HmPrimaryButton(
                      label: 'Done',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(HmSpace.lg),
                children: [
                  Text(n.title, style: text.titleLarge),
                  const SizedBox(height: HmSpace.md),
                  for (final s in n.sections) ...[
                    Text(s.heading, style: text.titleMedium),
                    const SizedBox(height: HmSpace.xs),
                    Text(s.body, style: text.bodyMedium),
                    const SizedBox(height: HmSpace.md),
                  ],
                  Text('HeyMey never:', style: text.titleMedium),
                  for (final line in n.neverDoes)
                    Padding(
                      padding: const EdgeInsets.only(top: HmSpace.xs),
                      child: Text('• $line', style: text.bodyMedium),
                    ),
                  const SizedBox(height: HmSpace.xl),
                  TextField(
                    key: const Key('guardian-code'),
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Approval code from your email',
                      hintText: 'ABCDEF-GHJKMN',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: HmSpace.md),
                  CheckboxListTile(
                    key: const Key('guardian-confirm'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _confirmed,
                    onChanged: (v) => setState(() => _confirmed = v == true),
                    title: const Text(
                      'I am 18 or older and the parent or legal guardian of this young person. I have read the notice above.',
                    ),
                  ),
                  StepErrorText(_error),
                  const SizedBox(height: HmSpace.md),
                  HmPrimaryButton(
                    key: const Key('guardian-approve'),
                    label: 'Approve',
                    busy: _busy,
                    onPressed: _confirmed && _code.text.trim().length >= 12
                        ? () => _approve(n)
                        : null,
                  ),
                  const SizedBox(height: HmSpace.sm),
                  HmSecondaryButton(
                    key: const Key('guardian-decline'),
                    label: 'No, I do not approve',
                    onPressed: _busy || _code.text.trim().length < 12
                        ? null
                        : _decline,
                  ),
                ],
              ),
      ),
    );
  }
}

final _noticeProvider = FutureProvider.autoDispose<GuardianNoticeInfo>(
  (ref) => ref.watch(guardianRepositoryProvider).notice(),
);

/// A small red error line (kept local so the guardian screens do not depend on onboarding widgets).
class StepErrorText extends StatelessWidget {
  const StepErrorText(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.sm),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message!,
          key: const Key('guardian-error'),
          style: TextStyle(color: context.hm.error),
        ),
      ),
    );
  }
}

/// "My child": study time, lamps, last active, pause or resume, and withdraw consent. Never messages or answers.
class ChildDashboardScreen extends ConsumerStatefulWidget {
  const ChildDashboardScreen({
    super.key,
    required this.childId,
    required this.guardianEmail,
  });

  final String childId;
  final String guardianEmail;

  @override
  ConsumerState<ChildDashboardScreen> createState() =>
      _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends ConsumerState<ChildDashboardScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _toggle(GuardianChildInfo child) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(guardianRepositoryProvider);
      if (child.paused) {
        await repo.resume(widget.childId);
      } else {
        await repo.pause(widget.childId);
      }
      ref.invalidate(guardianSummaryProvider(widget.childId));
    } catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _lastActive(DateTime? at) {
    if (at == null) return 'Not yet';
    final d = DateTime.now().difference(at);
    if (d.inMinutes < 60) return 'Just now';
    if (d.inHours < 24) return '${d.inHours} hours ago';
    return '${d.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(guardianSummaryProvider(widget.childId));
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'My child',
      body: summary.when(
        loading: () => const HmLoadingView(label: 'Loading'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () =>
              ref.invalidate(guardianSummaryProvider(widget.childId)),
        ),
        data: (s) => ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            Text(s.child.displayName, style: text.headlineSmall),
            Text(_statusLine(s.child), style: text.bodyMedium),
            const SizedBox(height: HmSpace.lg),
            HmCard(
              child: Padding(
                padding: const EdgeInsets.all(HmSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('This week', style: text.titleMedium),
                    const SizedBox(height: HmSpace.sm),
                    Text(
                      '${s.totalMinutes ~/ 60} h ${s.totalMinutes % 60} min of focused study',
                      key: const Key('guardian-study-time'),
                      style: text.bodyLarge,
                    ),
                    const SizedBox(height: HmSpace.sm),
                    Text(
                      '${s.lampsLit} of ${s.lampsTotal} lamps lit',
                      key: const Key('guardian-lamps'),
                      style: text.bodyLarge,
                    ),
                    const SizedBox(height: HmSpace.sm),
                    Text(
                      'Last active: ${_lastActive(s.lastActiveAt)}',
                      key: const Key('guardian-last-active'),
                      style: text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: HmSpace.sm),
            Text(
              'You see progress only. You never see messages, posts or answers.',
              style: text.bodySmall,
            ),
            StepErrorText(_error),
            if (s.child.controllable) ...[
              const SizedBox(height: HmSpace.lg),
              HmPrimaryButton(
                key: const Key('guardian-pause-toggle'),
                label: s.child.paused ? 'Resume account' : 'Pause account',
                busy: _busy,
                onPressed: () => _toggle(s.child),
              ),
              const SizedBox(height: HmSpace.sm),
              HmSecondaryButton(
                key: const Key('guardian-withdraw-open'),
                label: 'Withdraw consent and delete',
                onPressed: () => Navigator.of(context)
                    .push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) => WithdrawConsentScreen(
                          childId: widget.childId,
                          guardianEmail: widget.guardianEmail,
                        ),
                      ),
                    )
                    .then((deleted) {
                      if (deleted == true && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    }),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Withdraw consent: explains what happens, emails a code to the guardian, then confirms. The account closes at
/// once and the data is erased after the 7-day grace.
class WithdrawConsentScreen extends ConsumerStatefulWidget {
  const WithdrawConsentScreen({
    super.key,
    required this.childId,
    required this.guardianEmail,
  });

  final String childId;
  final String guardianEmail;

  static const explanation =
      'If you withdraw your consent, this account closes now and your child is signed out. '
      'We erase their personal data after 7 days. '
      'We keep only a record that consent was given and withdrawn, with dates and no names.';

  @override
  ConsumerState<WithdrawConsentScreen> createState() =>
      _WithdrawConsentScreenState();
}

class _WithdrawConsentScreenState extends ConsumerState<WithdrawConsentScreen> {
  final _code = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(guardianRepositoryProvider)
          .requestActionCode(widget.guardianEmail);
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(guardianRepositoryProvider)
          .deleteChild(widget.childId, _code.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Withdraw consent',
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          Text(WithdrawConsentScreen.explanation, style: text.bodyLarge),
          const SizedBox(height: HmSpace.lg),
          if (!_sent)
            HmPrimaryButton(
              key: const Key('guardian-send-code'),
              label: 'Email me a code',
              busy: _busy,
              onPressed: _sendCode,
            )
          else ...[
            Text('We sent a 6-digit code to ${widget.guardianEmail}.'),
            const SizedBox(height: HmSpace.md),
            TextField(
              key: const Key('guardian-delete-code'),
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(labelText: 'Code'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: HmSpace.md),
            HmPrimaryButton(
              key: const Key('guardian-delete-confirm'),
              label: 'Withdraw consent and delete',
              tone: HmButtonTone.danger,
              busy: _busy,
              onPressed: _code.text.trim().length == 6 ? _confirm : null,
            ),
          ],
          StepErrorText(_error),
        ],
      ),
    );
  }
}
