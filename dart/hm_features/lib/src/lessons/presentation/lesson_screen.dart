import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../../engage/application/analytics.dart';
import '../../engage/application/engage_providers.dart';
import '../../engage/domain/next_action.dart';
import '../../study_map/application/study_providers.dart';
import '../../limits/limits.dart';
import '../../store/application/store_controller.dart'
    show subscriptionProvider;
import '../application/listen_controller.dart';
import '../domain/lesson_view.dart';

/// A clean reading view with Listen, the textbook reference and the source (§10.6). Calm, no game styling.
class LessonScreen extends ConsumerWidget {
  const LessonScreen({
    super.key,
    required this.topicId,
    this.onFinished,
    this.onPractise,
    this.onLitCheck,
  });

  final String topicId;

  /// "Take the Lit check", offered when the topic has no lesson text yet.
  final VoidCallback? onLitCheck;

  /// "Practice this topic", offered when the topic has no lesson text yet.
  final VoidCallback? onPractise;

  /// "I've finished" → the 3-question Lit check (§5.1, INT-002-S01, BOLT-0017).
  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(lessonProvider(topicId));
    // Rebuild once the saved stop point has loaded, so this lesson can become it.
    ref.watch(engageMemoryProvider.select((m) => m.value?.resume?.route));
    return HmScreen(
      title: 'Lesson',
      body: lesson.when(
        loading: () => const HmSkeletonList(label: 'Loading the lesson'),
        error: (e, _) => e is HmApiException && e.code == 'LESSON_NOT_FOUND'
            ? _NoLesson(onPractise: onPractise, onLitCheck: onLitCheck)
            : HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(lessonProvider(topicId)),
              ),
        data: (l) {
          if (l.blocks.isEmpty) {
            return _NoLesson(onPractise: onPractise, onLitCheck: onLitCheck);
          }
          _remember(ref, l);
          return LessonBody(lesson: l, onFinished: onFinished);
        },
      ),
    );
  }
}

/// No lesson text for this topic yet: say so and offer practice instead of a blank page.
class _NoLesson extends StatelessWidget {
  const _NoLesson({this.onPractise, this.onLitCheck});

  final VoidCallback? onPractise;
  final VoidCallback? onLitCheck;

  @override
  Widget build(BuildContext context) {
    final empty = HmEmptyView(
      key: const Key('lesson-empty'),
      art: null,
      kind: HmIllustrationKind.book,
      title: 'This lesson is not written yet',
      message: onLitCheck != null
          ? 'Our team is still preparing it. You can still test yourself on this topic and light its lamp.'
          : 'Our team is still preparing it. You can practice questions on this topic now.',
      actionLabel: onLitCheck != null
          ? 'Take the Lit check'
          : (onPractise == null ? null : 'Practice this topic'),
      onAction: onLitCheck ?? onPractise,
    );
    if (onLitCheck == null || onPractise == null) return empty;
    return Column(
      children: [
        Expanded(child: empty),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            HmSpace.xl,
            0,
            HmSpace.xl,
            HmSpace.xl,
          ),
          child: HmSecondaryButton(
            key: const Key('lesson-empty-practise'),
            label: 'Practice this topic',
            onPressed: onPractise,
          ),
        ),
      ],
    );
  }
}

/// Saves this lesson as the place to continue from on Today (release 2.3) until its check is done.
void _remember(WidgetRef ref, LessonView l) {
  final route = '/lesson/${l.topicId}';
  final memory = ref.read(engageMemoryProvider).value;
  if (memory == null || memory.resume?.route == route) return;
  Future.microtask(
    () => ref
        .read(engageMemoryProvider.notifier)
        .started(
          ResumePoint(
            kind: NextActionKind.lesson,
            title: l.title,
            route: route,
            at: ref.read(clockProvider)(),
            minutes: l.readingMinutes > 0 ? l.readingMinutes : null,
          ),
        ),
  );
}

class LessonBody extends ConsumerWidget {
  const LessonBody({super.key, required this.lesson, this.onFinished});

  final LessonView lesson;
  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final status = ref.watch(listenControllerProvider);
    final listen = ref.read(listenControllerProvider.notifier);
    final opener = ref.read(linkOpenerProvider);
    final p = context.hm;
    // Lesson reader (BOLT-0110): a yellow header block (the hero) with the lamp that flew in from
    // the Study Map, then plain, readable text. Reading screens stay calm: no tiles mid-text.
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.lg,
        HmSpace.lg,
        HmSpace.xxl,
      ),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: status == ListenStatus.speaking
              ? HmChunkyButton(
                  key: const Key('lesson-stop'),
                  label: 'Stop',
                  icon: Icons.stop_rounded,
                  expand: false,
                  tone: HmButtonTone.secondary,
                  onPressed: listen.stop,
                )
              : HmChunkyButton(
                  key: const Key('lesson-listen'),
                  label: 'Listen',
                  icon: Icons.volume_up_rounded,
                  expand: false,
                  tone: HmButtonTone.secondary,
                  onPressed: () {
                    // R31: Listen is Pro. Only gate once the plan is known, so a slow network never blocks reading.
                    final plan = ref.read(subscriptionProvider).value;
                    if (plan != null && !plan.isPro) {
                      showProLimitSheetOnce(
                        context,
                        ref,
                        const FeatureLimitView(
                          feature: 'listen',
                          limit: 0,
                          used: 0,
                          period: 'total',
                          reached: true,
                        ),
                        force: true,
                      );
                      return;
                    }
                    listen.listen(lesson.listenText);
                  },
                ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: HmSpace.xs),
            child: _ListenSpeed(
              speed: ref.watch(listenSpeedProvider).value ?? 1,
              onChoose: ref.read(listenSpeedProvider.notifier).choose,
            ),
          ),
        ),
        if (status == ListenStatus.unavailable)
          Padding(
            padding: const EdgeInsets.only(top: HmSpace.sm),
            child: Text(
              'Listen is not available on this phone.',
              textAlign: TextAlign.right,
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
          ),
        const SizedBox(height: HmSpace.md),
        // Shared element with the lamp on the Study Map.
        Center(
          child: Hero(
            tag: 'lamp-${lesson.topicId}',
            child: const HmMey(HmPic.meyReading, size: 170),
          ),
        ),
        const SizedBox(height: HmSpace.lg),
        Semantics(
          header: true,
          child: Text(
            lesson.title,
            style: text.headlineLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: HmSpace.sm),
        Text(
          '${lesson.readingMinutes} min read',
          style: text.titleMedium?.copyWith(
            color: p.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: HmSpace.xl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HmSpace.xs),
          child: HmMarkdown(blocks: lesson.blocks),
        ),
        if (lesson.textbookRefs.isNotEmpty) ...[
          const SizedBox(height: HmSpace.xl),
          Semantics(
            header: true,
            child: Text('Textbook', style: text.titleLarge),
          ),
          for (final ref in lesson.textbookRefs)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 48,
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(ref.line),
              trailing: ref.url == null
                  ? null
                  : const Icon(Icons.open_in_new, semanticLabel: 'Open'),
              onTap: ref.url == null
                  ? null
                  : () async {
                      final ok = await opener.open(ref.url!);
                      if (!ok && context.mounted) {
                        HmToast.of(context).show(
                          'Could not open the link: ${ref.url}',
                          kind: HmToastKind.error,
                        );
                      }
                    },
            ),
        ],
        const SizedBox(height: HmSpace.xl),
        HmCard(
          color: p.surface2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text('Source', style: text.titleMedium),
              ),
              const SizedBox(height: HmSpace.xs),
              Text(lesson.citation, style: text.bodyMedium),
              if (lesson.citationUrl != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => opener.open(lesson.citationUrl!),
                    child: const Text('Open source'),
                  ),
                ),
            ],
          ),
        ),
        if (onFinished != null) ...[
          const SizedBox(height: HmSpace.xl),
          HmPrimaryButton(
            key: const Key('lesson-done'),
            label: "I've finished",
            onPressed: () async {
              // The Pro sheet never shows here: it waits until the Lit check is done.
              unawaited(
                trackOnce(ref, 'first_lesson_complete', Ev.milestone, {
                  'kind': 'first_lesson_complete',
                }),
              );
              onFinished!();
            },
          ),
        ],
      ],
    );
  }
}

/// 0.75× to 1.5× under the Listen button. Changing it mid-lesson applies from the next sentence.
class _ListenSpeed extends StatelessWidget {
  const _ListenSpeed({required this.speed, required this.onChoose});

  final double speed;
  final ValueChanged<double> onChoose;

  static String _label(double s) =>
      '${s == s.roundToDouble() ? s.toStringAsFixed(0) : s.toString()}×';

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Listen speed',
    child: SegmentedButton<double>(
      key: const Key('listen-speed'),
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: [
        for (final s in listenSpeeds)
          ButtonSegment(value: s, label: Text(_label(s))),
      ],
      selected: {speed},
      onSelectionChanged: (v) => onChoose(v.first),
    ),
  );
}
