import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/expo_controller.dart';
import '../domain/expo_models.dart';
import 'expo_challenge_screen.dart';
import 'sticker_screen.dart';

/// The stall checklist (D-2026-11-30-10, route `/expo/checklist`): 1. pass the Expo Challenge, 2. post about it
/// on the feed, 3. the sticker code. The server decides every tick and issues the code; this screen only shows it.
class ExpoChecklistScreen extends ConsumerWidget {
  const ExpoChecklistScreen({super.key, this.onStartChallenge});

  /// Opens the challenge. When null the screen pushes [ExpoChallengeScreen].
  final VoidCallback? onStartChallenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = switch (ref.watch(expoChecklistProvider)) {
      AsyncData(:final value) => _ChecklistView(
        list: value,
        onStart:
            onStartChallenge ??
            () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ExpoChallengeScreen(),
              ),
            ),
      ),
      AsyncError(:final error) => HmErrorView(
        message: messageOf(error),
        onRetry: () => ref.invalidate(expoChecklistProvider),
      ),
      _ => const HmLoadingView(label: 'Checking your steps'),
    };
    return HmScreen(
      title: 'Sticker checklist',
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: body,
          ),
        ),
      ),
    );
  }
}

class _ChecklistView extends ConsumerWidget {
  const _ChecklistView({required this.list, required this.onStart});

  final ExpoChecklist list;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final code = list.stickerCode;
    final says = code != null
        ? 'Both steps done. Here is your sticker code.'
        : list.challengeDone
        ? 'You passed! One more step: post about it on your feed.'
        : 'Two steps to your sticker. First, the Expo Challenge.';
    return RefreshIndicator(
      onRefresh: () async => ref.refresh(expoChecklistProvider.future),
      child: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          Row(
            key: const Key('checklist-mey'),
            children: [
              HmMey(
                code != null
                    ? HmPic.meySticker
                    : list.challengeDone
                    ? HmPic.meyProud
                    : HmPic.meyWave,
                size: 96,
              ),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    says,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: HmSpace.md),
          Text(
            '${list.stepsDone} of 2 steps done',
            key: const Key('checklist-progress'),
            style: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.md),
          _Step(
            key: const Key('checklist-step-challenge'),
            number: 1,
            title: list.challengeDone
                ? 'Passed ${list.score ?? 0}/${list.total ?? 0}'
                : 'Pass the Expo Challenge',
            detail: list.challengeDone
                ? 'Expo Challenge passed without leaving the app more than once.'
                : '10 questions, 20 seconds each. Get ${list.passMark} right '
                      'and leave the app at most once.',
            done: list.challengeDone,
            current: !list.challengeDone,
            action: list.challengeDone
                ? null
                : HmPrimaryButton(
                    key: const Key('checklist-start'),
                    label: 'Start the challenge',
                    onPressed: onStart,
                  ),
          ),
          const SizedBox(height: HmSpace.md),
          _Step(
            key: const Key('checklist-step-post'),
            number: 2,
            title: list.postDone ? 'Posted on your feed' : 'Post about it',
            detail: list.postDone
                ? (list.postBody ?? list.postDetail)
                : list.challengeDone
                ? 'Share your result, or write your own post about your '
                      'study. It needs 20 characters or more.'
                : 'Unlocks after you pass the challenge.',
            done: list.postDone,
            current: list.challengeDone && !list.postDone,
            locked: !list.challengeDone,
            action: list.challengeDone && !list.postDone
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HmPrimaryButton(
                        key: const Key('checklist-post'),
                        label: 'Post about it',
                        icon: Icons.edit_rounded,
                        onPressed: () => _openComposer(context, ref, list),
                      ),
                      const SizedBox(height: HmSpace.sm),
                      HmSecondaryButton(
                        key: const Key('checklist-recheck'),
                        label: 'I already posted',
                        onPressed: () => ref.invalidate(expoChecklistProvider),
                      ),
                    ],
                  )
                : null,
          ),
          const SizedBox(height: HmSpace.md),
          _Step(
            key: const Key('checklist-step-code'),
            number: 3,
            title: 'Your sticker code',
            detail: code == null
                ? 'Shows here once both steps are done.'
                : list.redeemed
                ? 'Used. You already collected your sticker.'
                : 'Show this to the staff',
            done: code != null,
            current: code != null && !list.redeemed,
            locked: code == null,
            action: code == null ? null : _CodeBlock(code: code, list: list),
          ),
        ],
      ),
    );
  }

  Future<void> _openComposer(
    BuildContext context,
    WidgetRef ref,
    ExpoChecklist list,
  ) async {
    final done = await showHmSheet<ExpoChecklist>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _Composer(preview: list.shareText ?? ''),
    );
    if (done != null) {
      ref
        ..invalidate(expoChecklistProvider)
        ..invalidate(stickerCodeProvider);
      await HapticFeedback.mediumImpact();
    }
  }
}

/// One numbered step: a tick when done, a lock while it waits for the step before.
class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.number,
    required this.title,
    required this.detail,
    required this.done,
    this.current = false,
    this.locked = false,
    this.action,
  });

  final int number;
  final String title;
  final String detail;
  final bool done;
  final bool current;
  final bool locked;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final state = done
        ? 'done'
        : locked
        ? 'locked'
        : 'to do';
    return HmCard(
      highlighted: current,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: 'Step $number, $state',
                  child: ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: done
                          ? cs.primary
                          : cs.surfaceContainerHighest,
                      foregroundColor: done ? cs.onPrimary : p.textMuted,
                      child: done
                          ? const Icon(Icons.check_rounded, size: 20)
                          : locked
                          ? const Icon(Icons.lock_rounded, size: 16)
                          : Text(
                              '$number',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: HmSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: locked ? p.textMuted : null,
                        ),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Text(
                        detail,
                        maxLines: done && number == 2 ? 4 : null,
                        overflow: done && number == 2
                            ? TextOverflow.ellipsis
                            : null,
                        style: text.bodyMedium?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (action != null) ...[const SizedBox(height: HmSpace.md), action!],
        ],
      ),
    );
  }
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.code, required this.list});

  final String code;
  final ExpoChecklist list;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Your code: ${code.split('').join(' ')}',
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SelectableText(
                code,
                key: const Key('checklist-code'),
                style: text.displayMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  color: list.redeemed ? p.textMuted : p.text,
                  decoration: list.redeemed ? TextDecoration.lineThrough : null,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
        if (!list.redeemed) ...[
          Text(
            'One code per person; staff check it once.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: HmSpace.md),
          HmSecondaryButton(
            key: const Key('checklist-ticket'),
            label: 'Show as a ticket',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StickerScreen(initialCode: code),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The small composer: the server's text (read-only, so the score cannot be changed) plus an optional own line.
class _Composer extends ConsumerStatefulWidget {
  const _Composer({required this.preview});

  final String preview;

  @override
  ConsumerState<_Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<_Composer> {
  final _line = TextEditingController();
  String? _key;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final repo = ref.read(expoRepositoryProvider);
    // One key per composed post: a retry after a network error does not post twice.
    _key ??= repo.newIdempotencyKey();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final line = _line.text.trim();
      final list = await repo.shareResult(
        line: line.isEmpty ? null : line,
        idempotencyKey: _key!,
      );
      if (mounted) Navigator.of(context).pop(list);
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = messageOf(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
        left: HmSpace.lg,
        right: HmSpace.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + HmSpace.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Post your result',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              'HeyMey writes the first line from your real score. '
              'Add your own line if you like.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
            const SizedBox(height: HmSpace.md),
            HmCard(
              key: const Key('composer-preview'),
              child: Text(widget.preview, style: text.bodyLarge),
            ),
            const SizedBox(height: HmSpace.md),
            TextField(
              key: const Key('composer-line'),
              controller: _line,
              maxLength: 200,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Your line (optional)',
                hintText: 'For example, which exam you are aiming for',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: HmSpace.sm),
              Text(
                _error!,
                key: const Key('composer-error'),
                style: text.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: HmSpace.md),
            HmPrimaryButton(
              key: const Key('composer-send'),
              label: 'Post to my feed',
              busy: _busy,
              onPressed: _post,
            ),
          ],
        ),
      ),
    );
  }
}
