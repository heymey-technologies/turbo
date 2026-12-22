import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/feedback.dart';

import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/institute_controller.dart';

/// My institute (plan v2 Phase 8): when I am in a batch, what it can see and a Leave button; otherwise the join flow
/// (type the code, read exactly what is shared, then agree). Nothing is shared until I agree, and Leave stops it at once.
class InstituteScreen extends ConsumerWidget {
  const InstituteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myInstituteProvider);
    return HmScreen(
      title: 'My institute',
      body: mine.when(
        loading: () => const HmSkeletonList(label: 'Loading your institute'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(myInstituteProvider),
        ),
        data: (m) => m == null
            ? const _JoinFlow()
            : ListView(
                padding: const EdgeInsets.all(HmSpace.lg),
                children: [MyInstituteCard(institute: m)],
              ),
      ),
    );
  }
}

/// The "My institute" card: which batch I am in, until when, and what it can see. Leave is always one tap away.
class MyInstituteCard extends ConsumerStatefulWidget {
  const MyInstituteCard({super.key, required this.institute});

  final MyInstitute institute;

  @override
  ConsumerState<MyInstituteCard> createState() => _MyInstituteCardState();
}

class _MyInstituteCardState extends ConsumerState<MyInstituteCard> {
  bool _leaving = false;

  Future<void> _leave() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => HmDialog(
        title: const Text('Leave this institute?'),
        content: const Text(
          'Your institute stops seeing your progress straight away. '
          'The Pro from your institute seat ends too.',
        ),
        actions: [
          TextButton(
            key: const Key('institute-leave-cancel'),
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Stay'),
          ),
          TextButton(
            key: const Key('institute-leave-confirm'),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _leaving = true);
    try {
      await leaveInstitute(ref.read(hmApiProvider));
      ref.invalidate(myInstituteProvider);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _leaving = false);
      HmToast.of(context).failure(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.institute;
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final ends = m.seatEndsAt.toLocal();
    return HmCard(
      key: const Key('my-institute'),
      color: context.tint(HmTint.sky),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              m.institutionName,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: HmSpace.xs),
          Text('Batch: ${m.batchName}', style: text.bodyLarge),
          Text(
            'Your Pro seat runs until ${ends.day}/${ends.month}/${ends.year}.',
            key: const Key('institute-ends'),
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: HmSpace.lg),
          _NoticeLists(notice: m.notice, joined: true),
          const SizedBox(height: HmSpace.lg),
          HmGhostButton(
            key: const Key('institute-leave'),
            label: _leaving ? 'Leaving' : 'Leave institute',
            icon: Icons.logout_rounded,
            onPressed: _leaving ? null : _leave,
          ),
        ],
      ),
    );
  }
}

/// What is shared and what is not, in plain words. Shown before joining and again after.
class _NoticeLists extends StatelessWidget {
  const _NoticeLists({required this.notice, required this.joined});

  final InstituteNotice notice;
  final bool joined;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            joined
                ? 'What your institute sees'
                : 'What your institute will see',
            style: text.titleMedium,
          ),
        ),
        const SizedBox(height: HmSpace.xs),
        for (final s in notice.shared)
          Padding(
            key: Key('shared-${s.key}'),
            padding: const EdgeInsets.only(bottom: HmSpace.xs),
            child: Text('• ${s.label}', style: text.bodyMedium),
          ),
        const SizedBox(height: HmSpace.md),
        Semantics(
          header: true,
          child: Text('What it never sees', style: text.titleMedium),
        ),
        const SizedBox(height: HmSpace.xs),
        for (final line in notice.notShared)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.xs),
            child: Text('• $line', style: text.bodyMedium),
          ),
      ],
    );
  }
}

class _JoinFlow extends ConsumerStatefulWidget {
  const _JoinFlow();

  @override
  ConsumerState<_JoinFlow> createState() => _JoinFlowState();
}

class _JoinFlowState extends ConsumerState<_JoinFlow> {
  final _code = TextEditingController();
  InstitutePreview? _preview;
  bool _agreed = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final code = normaliseInstituteCode(_code.text);
    if (code == null) {
      setState(() => _error = 'Enter the code your institute gave you.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pv = await previewInstituteCode(ref.read(hmApiProvider), code);
      if (!mounted) return;
      setState(() {
        _preview = pv;
        _agreed = false;
        _busy = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = messageOf(e);
      });
    }
  }

  Future<void> _join() async {
    final pv = _preview;
    if (pv == null || !_agreed) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await joinInstitute(ref.read(hmApiProvider), pv, consent: _agreed);
      ref.invalidate(myInstituteProvider);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = messageOf(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pv = _preview;
    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        HmCard(
          key: const Key('institute-code-card'),
          color: context.tint(HmTint.sky),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Join with your institute code',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: HmSpace.xs),
              Text(
                'Your school, college or coaching centre gives you a code. '
                'You see what it would share before you join.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: HmSpace.md),
              TextField(
                key: const Key('institute-code-field'),
                controller: _code,
                enabled: !_busy && pv == null,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Institute code'),
                onSubmitted: (_) => _check(),
              ),
              if (pv == null) ...[
                const SizedBox(height: HmSpace.md),
                HmPrimaryButton(
                  key: const Key('institute-check'),
                  label: _busy ? 'Checking' : 'Check code',
                  onPressed: _busy ? null : _check,
                ),
              ],
            ],
          ),
        ),
        if (pv != null) ...[
          const SizedBox(height: HmSpace.lg),
          HmCard(
            key: const Key('institute-consent'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    pv.institutionName,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text('Batch: ${pv.batchName}', style: text.bodyLarge),
                const SizedBox(height: HmSpace.md),
                Text(pv.notice.summary, style: text.bodyMedium),
                const SizedBox(height: HmSpace.md),
                _NoticeLists(notice: pv.notice, joined: false),
                const SizedBox(height: HmSpace.md),
                CheckboxListTile(
                  key: const Key('institute-agree'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _agreed,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _agreed = v ?? false),
                  title: const Text(
                    'I agree that my institute can see these things while I am in this batch.',
                  ),
                ),
                const SizedBox(height: HmSpace.sm),
                HmPrimaryButton(
                  key: const Key('institute-join'),
                  label: _busy ? 'Joining' : 'Join and share',
                  onPressed: (_agreed && !_busy) ? _join : null,
                ),
                const SizedBox(height: HmSpace.xs),
                HmGhostButton(
                  key: const Key('institute-back'),
                  label: 'Not now',
                  onPressed: _busy
                      ? null
                      : () => setState(() => _preview = null),
                ),
              ],
            ),
          ),
        ],
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: HmSpace.md),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                key: const Key('institute-error'),
                style: text.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
