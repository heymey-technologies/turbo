import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../engage/application/engage_providers.dart';
import '../../engage/domain/engage_rules.dart';
import '../../engage/presentation/next_step_panel.dart';
import '../../engage/presentation/notify_explainer.dart';
import '../../feed/presentation/share_with_mates.dart';
import '../../limits/pro_upsell.dart';
import '../../profile/application/profile_controller.dart';
import '../../study_map/application/study_providers.dart';
import '../application/check_controller.dart';
import '../domain/practice_models.dart';
import '../domain/study_rules.dart';
import 'study_widgets.dart';

/// Lit, recall, relight and Gold checks (§5.1, INT-002-S01..S04). The server picks questions and grades.
class CheckScreen extends ConsumerStatefulWidget {
  const CheckScreen({
    super.key,
    required this.request,
    this.lessonAlreadyFinished = false,
  });

  final CheckRequest request;

  /// The user tapped "I've finished" on the lesson itself: record it and go straight to the Lit check.
  final bool lessonAlreadyFinished;

  @override
  ConsumerState<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends ConsumerState<CheckScreen> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    if (widget.lessonAlreadyFinished && widget.request.lessonStep) {
      Future.microtask(
        () => ref
            .read(checkControllerProvider(widget.request).notifier)
            .finishLesson(),
      );
    } else if (!widget.request.lessonStep) {
      Future.microtask(
        () => ref.read(checkControllerProvider(widget.request).notifier).load(),
      );
    }
    if (widget.request.kind == CheckKind.gold) {
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  /// Lamp lit, Gold earned and rank up get a short celebration (§5.1, §5.2, §10.4). The overlay
  /// is skipped in Calm Mode, Lite Mode and with reduce motion; the result text always shows.
  Future<void> _celebrate(SaveOutcome<CheckResultView>? outcome) async {
    if (outcome is! Graded<CheckResultView>) return;
    final v = outcome.value;
    // The first lamp gets its own milestone moment below instead of the usual one.
    final first = await _isFirstLamp(v);
    if (!mounted) return;
    if (v.passed && widget.request.kind == CheckKind.gold && v.lamp.gold) {
      await HmCelebration.show(
        context,
        kind: HmCelebrationKind.lampGold,
        title: 'Gold earned!',
        subtitle: 'This lamp now shines Gold.',
      );
    } else if (v.passed &&
        widget.request.kind == CheckKind.lit &&
        v.lamp.lit &&
        !first) {
      await HmCelebration.show(
        context,
        kind: HmCelebrationKind.lampLit,
        title: 'Lamp lit!',
        subtitle: 'Nice work. Keep it bright with short recalls.',
      );
    }
    final rank = v.rankUp;
    final calm = ref.read(meProvider).value?.calmMode ?? false;
    if (rank != null && mounted && !calm) {
      // The full-screen level-up moment (plan v2 section 5); Calm Mode skips it.
      await HmLevelUp.show(
        context,
        title: rank.title,
        note: rankUpSubtitle(rank.title, rank.note),
        unlocked: ['Your new title: ${rank.title}'],
      );
    }
    if (!mounted) return;
    await afterWin(
      context,
      ref,
      checkDone(widget.request.kind, v, widget.request.topicId),
      firstLampLit: first,
    );
    // After a passed or failed Lit check, one calm Pro sheet may show. Never on the first lamp: that moment
    // belongs to the lamp.
    if (!mounted || first || widget.request.kind != CheckKind.lit) return;
    await ref.read(proUpsellHookProvider)(
      context,
      ref,
      ProUpsellMoment.litCheckDone,
    );
  }

  /// True when this Lit check lit the learner's only lit lamp: read fresh from the server's map, never guessed.
  Future<bool> _isFirstLamp(CheckResultView v) async {
    if (!(v.passed && widget.request.kind == CheckKind.lit && v.lamp.lit)) {
      return false;
    }
    try {
      final exam = await ref.read(mainExamCodeProvider.future);
      if (exam == null) return false;
      final map = await ref.refresh(studyMapProvider(exam).future);
      var lit = 0;
      for (final s in map.subjects) {
        lit += s.topics.where((t) => t.lamp.lit).length;
      }
      return lit == 1;
    } on Object {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = checkControllerProvider(widget.request);
    final state = ref.watch(provider);
    final ctl = ref.read(provider.notifier);
    final check = state.check;
    final issued = state.issuedLocal;
    final left = check == null || issued == null
        ? null
        : goldTimeLeft(check, issued, ref.read(clockProvider)());
    ref.listen(provider, (prev, next) {
      if (prev?.stage != CheckStage.done && next.stage == CheckStage.done) {
        unawaited(_celebrate(next.outcome));
      }
    });
    return StudyBusyScope(
      child: HmScreen(
        title: StudyCopy.checkTitle(widget.request.kind),
        body: CheckBody(
          state: state,
          kind: widget.request.kind,
          timeLeft: left,
          onFinishLesson: ctl.finishLesson,
          onRetry: ctl.load,
          onChoose: ctl.choose,
          onNext: ctl.next,
          onBack: ctl.back,
          onSubmit: ctl.submit,
          onDone: () => Navigator.of(context).maybePop(),
          onReadLesson: () => ref.read(routeOpenerProvider)(
            context,
            '/lesson/${widget.request.topicId}',
          ),
          onTryAnother: () => Navigator.of(context).maybePop(),
          onPracticeTopic: () async {
            final exam = await ref.read(mainExamCodeProvider.future);
            if (!context.mounted) return;
            if (exam == null) {
              Navigator.of(context).maybePop();
              return;
            }
            ref.read(routeOpenerProvider)(
              context,
              '/practice/${Uri.encodeComponent(exam)}?topicId=${widget.request.topicId}',
            );
          },
          calm: ref.watch(meProvider).value?.calmMode ?? false,
          topicTitle:
              widget.request.kind == CheckKind.lit &&
                  state.stage == CheckStage.done
              ? ref.watch(lessonProvider(widget.request.topicId)).value?.title
              : null,
          nextStep: switch (state.outcome) {
            Graded(:final value) when state.stage == CheckStage.done =>
              NextStepPanel(
                done: checkDone(
                  widget.request.kind,
                  value,
                  widget.request.topicId,
                ),
              ),
            _ => null,
          },
        ),
      ),
    );
  }
}

/// A finished check in real numbers.
ActivityDone checkDone(CheckKind kind, CheckResultView v, String topicId) =>
    ActivityDone(
      kind: switch (kind) {
        CheckKind.lit || CheckKind.gold => ActivityKind.litCheck,
        CheckKind.recall || CheckKind.relight => ActivityKind.recall,
      },
      headline: v.passed ? StudyCopy.checkPassed(kind) : StudyCopy.checkFailed,
      correct: v.correct,
      total: v.total,
      topicId: topicId,
      facts: [
        (value: '${v.correct} of ${v.total}', label: 'right'),
        (value: lampWords(v.lamp), label: 'this lamp'),
      ],
    );

/// Layout only; decisions live in [CheckController].
class CheckBody extends StatelessWidget {
  const CheckBody({
    super.key,
    required this.state,
    required this.kind,
    required this.onFinishLesson,
    required this.onRetry,
    required this.onReadLesson,
    required this.onTryAnother,
    required this.onChoose,
    required this.onNext,
    required this.onBack,
    required this.onSubmit,
    required this.onDone,
    this.onPracticeTopic,
    this.timeLeft,
    this.calm = false,
    this.topicTitle,
    this.nextStep,
  });

  /// The topic name, for "Share with mates" when a lamp is lit. No button without it.
  final String? topicTitle;

  /// Passed to [CheckResultBody].
  final Widget? nextStep;

  /// Calm Mode hides rank lines (§10.7).
  final bool calm;

  final CheckState state;
  final CheckKind kind;
  final Duration? timeLeft;
  final VoidCallback onFinishLesson;
  final VoidCallback onRetry;
  final ValueChanged<String> onChoose;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onSubmit;
  final VoidCallback onDone;
  final VoidCallback onReadLesson;
  final VoidCallback onTryAnother;

  /// Offered with Gold when the topic has no checked questions yet. Null hides the button.
  final VoidCallback? onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    switch (state.stage) {
      case CheckStage.lesson:
        return ListView(
          padding: const EdgeInsets.all(HmSpace.xl),
          children: [
            const Center(
              child: HmIllustration(kind: HmIllustrationKind.book, size: 112),
            ),
            const SizedBox(height: HmSpace.lg),
            Semantics(
              header: true,
              child: Text(
                'Finished the lesson?',
                style: text.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: HmSpace.sm),
            Text(
              'Next is a 3-question Lit check. Get 2 right to light this lamp. The next topic opens once it is lit, and short recalls keep it bright.',
              style: text.bodyLarge?.copyWith(color: context.hm.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HmSpace.xl),
            HmPrimaryButton(
              key: const Key('lesson-finished'),
              label: "I've finished",
              onPressed: onFinishLesson,
            ),
          ],
        );
      case CheckStage.loading:
        return const HmSkeletonList(count: 2, label: 'Loading the check');
      case CheckStage.lessonNeeded:
        return ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            HmEmptyView(
              title: StudyCopy.lessonNeededTitle,
              message: StudyCopy.lessonNeededBody,
              actionLabel: StudyCopy.readLesson,
              onAction: onReadLesson,
            ),
          ],
        );
      case CheckStage.alreadyLit:
        return ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            HmEmptyView(
              title: StudyCopy.alreadyLitTitle,
              message: StudyCopy.alreadyLitBody,
              actionLabel: onPracticeTopic == null
                  ? null
                  : StudyCopy.practiceThisTopic,
              onAction: onPracticeTopic,
            ),
            const SizedBox(height: HmSpace.sm),
            HmSecondaryButton(
              key: const Key('check-try-another'),
              label: StudyCopy.backToMap,
              onPressed: onTryAnother,
            ),
          ],
        );
      case CheckStage.preparing:
        final gold = kind == CheckKind.gold;
        return ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            HmEmptyView(
              title: gold
                  ? StudyCopy.goldPreparingTitle
                  : StudyCopy.preparingTitle,
              message: gold
                  ? StudyCopy.goldPreparingBody
                  : StudyCopy.preparingBody,
              actionLabel: gold
                  ? (onPracticeTopic == null
                        ? null
                        : StudyCopy.practiceThisTopic)
                  : StudyCopy.readLesson,
              onAction: gold ? onPracticeTopic : onReadLesson,
            ),
            const SizedBox(height: HmSpace.sm),
            HmSecondaryButton(
              key: const Key('check-try-another'),
              label: gold ? StudyCopy.backToMap : StudyCopy.tryAnotherTopic,
              onPressed: onTryAnother,
            ),
          ],
        );
      case CheckStage.failed:
        return HmErrorView(
          message: state.message ?? StudyCopy.checkNeedsConnection,
          onRetry: onRetry,
        );
      case CheckStage.answering:
      case CheckStage.sending:
        final check = state.check!;
        final q = state.question!;
        final chosen = state.chosen[q.id] ?? const <String>[];
        return ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, HmSpace.xl),
          children: [
            HmStepHeader(step: state.index + 1, total: check.questions.length),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.index == 0)
                    Text(
                      StudyCopy.checkIntro(
                        kind,
                        check.questions.length,
                        check.passMark,
                      ),
                      style: text.bodyMedium?.copyWith(
                        color: context.hm.textMuted,
                      ),
                    ),
                  if (check.questions.any(
                    (x) => x.source.unverified && !x.source.isPyq,
                  ))
                    Padding(
                      padding: const EdgeInsets.only(top: HmSpace.xs),
                      child: Text(
                        SourceView.unverifiedLabel,
                        key: const Key('check-practice-label'),
                        style: text.labelLarge?.copyWith(
                          color: context.hm.textMuted,
                        ),
                      ),
                    ),
                  if (timeLeft != null)
                    Semantics(
                      label:
                          'Time left ${timeLeft!.inMinutes} minutes '
                          '${timeLeft!.inSeconds % 60} seconds',
                      excludeSemantics: true,
                      child: Text(
                        'Time left ${timeLeft!.inMinutes}:${(timeLeft!.inSeconds % 60).toString().padLeft(2, '0')}',
                        style: text.titleSmall,
                      ),
                    ),
                  const SizedBox(height: 8),
                  QuestionCard(
                    question: q,
                    number:
                        'Question ${state.index + 1} of ${check.questions.length}',
                    chosen: chosen,
                    onChoose: state.stage == CheckStage.answering
                        ? onChoose
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (state.index > 0)
                        Expanded(
                          child: HmSecondaryButton(
                            label: 'Back',
                            onPressed: onBack,
                          ),
                        ),
                      if (state.index > 0) const SizedBox(width: 12),
                      Expanded(
                        child: state.isLast
                            ? HmPrimaryButton(
                                key: const Key('check-submit'),
                                label: 'Submit',
                                busy: state.stage == CheckStage.sending,
                                onPressed: onSubmit,
                              )
                            : HmPrimaryButton(
                                key: const Key('check-next'),
                                label: 'Next',
                                onPressed: onNext,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      case CheckStage.done:
        return CheckResultBody(
          outcome: state.outcome!,
          kind: kind,
          onDone: onDone,
          calm: calm,
          topicTitle: topicTitle,
          nextStep: nextStep,
          questions: state.check?.questions ?? const [],
        );
    }
  }
}

class CheckResultBody extends StatelessWidget {
  const CheckResultBody({
    super.key,
    required this.outcome,
    required this.kind,
    required this.onDone,
    this.calm = false,
    this.topicTitle,
    this.nextStep,
    this.questions = const [],
  });

  /// The check's questions, so a wrong answer can show the right option.
  final List<QuestionView> questions;

  final SaveOutcome<CheckResultView> outcome;
  final CheckKind kind;
  final VoidCallback onDone;

  /// The topic name, for "Share with mates" when a lamp is lit. No button without it.
  final String? topicTitle;

  /// The next step and "Done for today" (release 2.3), shown in place of Done after a graded check.
  final Widget? nextStep;

  /// Calm Mode hides rank lines (§10.7).
  final bool calm;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final done = HmPrimaryButton(
      key: const Key('check-done'),
      label: 'Done',
      onPressed: onDone,
    );
    return ListView(
      padding: const EdgeInsets.all(HmSpace.xl),
      children: switch (outcome) {
        Graded(:final value) => [
          Center(
            child: HmLampAdvance(
              label: 'This lamp',
              from: lampBefore(kind, value.lamp, passed: value.passed),
              to: value.lamp,
              size: 96,
            ),
          ),
          const SizedBox(height: HmSpace.lg),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              value.passed
                  ? StudyCopy.checkPassed(kind)
                  : StudyCopy.checkFailed,
              style: text.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: HmSpace.sm),
          Text(
            '${value.correct} of ${value.total} right · ${lampWords(value.lamp)}',
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: context.hm.textMuted),
          ),
          if (value.lateAnswersIgnored > 0)
            Text(
              '${value.lateAnswersIgnored} answers came after the time limit and were not counted.',
              textAlign: TextAlign.center,
            ),
          // Rank lines are hidden in Calm Mode (§10.7, compliance C-P2-3).
          if (value.rankUp != null && !calm) ...[
            const SizedBox(height: 12),
            HmCard(
              highlighted: true,
              child: Row(
                children: [
                  HmIconBadge(
                    icon: Icons.emoji_events_rounded,
                    color: context.hm.gold,
                  ),
                  const SizedBox(width: HmSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New rank: ${value.rankUp!.title}',
                          style: text.titleMedium,
                        ),
                        Text(value.rankUp!.note, style: text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (final g in value.graded.where((g) => !g.correct)) ...[
            FeedbackPanel(
              graded: g,
              question: questions
                  .where((x) => x.id == g.questionId)
                  .firstOrNull,
            ),
            const SizedBox(height: 8),
          ],
          if (value.passed &&
              kind == CheckKind.lit &&
              value.lamp.lit &&
              topicTitle != null) ...[
            ShareWithMatesButton(
              kind: 'milestone',
              body: 'I lit $topicTitle on HeyMey',
            ),
            const SizedBox(height: 8),
          ],
          nextStep ?? done,
        ],
        SavedOffline() => [
          const WillSyncNote(detail: StudyCopy.savedOffline),
          const SizedBox(height: 12),
          done,
        ],
        NotSaved(:final message) => [
          CouldNotSaveNote(message: message),
          const SizedBox(height: 12),
          done,
        ],
        LimitReached() => [done],
      },
    );
  }
}
