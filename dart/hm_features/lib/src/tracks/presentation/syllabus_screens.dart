import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/feedback.dart';

import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../study_map/application/study_providers.dart';
import '../../study_map/domain/study_map_view.dart';
import '../../limits/limits.dart';
import '../application/tracks_provider.dart';
import 'choose_exam_prompt.dart';
import 'track_picker.dart';

/// The full syllabus of my main exam, unit by unit (tester feedback: "is there a complete syllabus?").
/// Every topic shows its lamp, and whether its lesson is ready or still being written.
class SyllabusScreen extends ConsumerWidget {
  const SyllabusScreen({super.key, this.onOpenTopic, this.onChangeExams});

  final ValueChanged<TopicView>? onOpenTopic;
  final VoidCallback? onChangeExams;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ref.watch(mainExamCodeProvider);
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return HmScreen(
      title: 'Syllabus',
      actions: [
        if (onChangeExams != null)
          TextButton(
            onPressed: onChangeExams,
            child: const Text('Change exam'),
          ),
      ],
      body: exam.when(
        loading: () => const HmSkeletonList(label: 'Loading syllabus'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(mainExamCodeProvider),
        ),
        data: (code) {
          if (code == null) {
            return HmEmptyView(
              title: 'Choose your exam first',
              actionLabel: onChangeExams == null ? null : 'Choose exam',
              onAction: onChangeExams,
            );
          }
          final map = ref.watch(studyMapProvider(code));
          return map.when(
            loading: () => const HmSkeletonList(label: 'Loading syllabus'),
            error: (e, _) => HmErrorView(
              message: messageOf(e),
              onRetry: () => ref.invalidate(studyMapProvider(code)),
            ),
            data: (m) {
              final all = m.subjects.expand((s) => s.topics).toList();
              final lit = all.where((t) => t.lamp.lit).length;
              final ready = all.where((t) => t.hasLesson).length;
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  HmSpace.lg,
                  HmSpace.md,
                  HmSpace.lg,
                  HmSpace.xl,
                ),
                children: [
                  HmCard(
                    padding: const EdgeInsets.all(HmSpace.md),
                    color: context.tint(HmTint.amber),
                    child: Row(
                      children: [
                        const HmMey(HmPic.meyReading, size: 56),
                        const SizedBox(width: HmSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${all.length} topics in ${m.subjects.length} units',
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '$lit lit by you · lessons ready for $ready',
                                style: text.bodyMedium,
                              ),
                              Text(
                                'From the official syllabus. Lessons are added as our team writes and checks them.',
                                style: text.bodySmall?.copyWith(
                                  color: p.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: HmSpace.md),
                  for (final s in m.subjects)
                    Card(
                      margin: const EdgeInsets.only(bottom: HmSpace.sm),
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        key: PageStorageKey('syl-${s.code}'),
                        title: Text(
                          s.name,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          '${s.topics.where((t) => t.lamp.lit).length} of ${s.topics.length} lit',
                          style: text.bodySmall?.copyWith(color: p.textMuted),
                        ),
                        children: [
                          for (final t in s.topics)
                            ListTile(
                              dense: true,
                              minVerticalPadding: 0,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: HmSpace.md,
                              ),
                              minTileHeight: 48,
                              leading: Icon(
                                t.lamp.gold
                                    ? Icons.workspace_premium_rounded
                                    : t.lamp.lit
                                    ? Icons.lightbulb_rounded
                                    : Icons.lightbulb_outline_rounded,
                                color: t.lamp.gold
                                    ? p.gold
                                    : t.lamp.lit
                                    ? p.primary
                                    : p.textMuted,
                              ),
                              title: Text(t.name),
                              subtitle: t.hasLesson
                                  ? null
                                  : const Text('Lesson being written'),
                              trailing: t.hasLesson
                                  ? const Icon(Icons.chevron_right_rounded)
                                  : null,
                              onTap: t.hasLesson && onOpenTopic != null
                                  ? () => onOpenTopic!(t)
                                  : null,
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Change my main exam and up to 2 more, from the whole catalogue.
class ChangeExamsScreen extends ConsumerStatefulWidget {
  const ChangeExamsScreen({super.key});

  @override
  ConsumerState<ChangeExamsScreen> createState() => _ChangeExamsScreenState();
}

class _ChangeExamsScreenState extends ConsumerState<ChangeExamsScreen> {
  String? _main;
  List<String> _others = const [];
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        final mine = await ref.read(hmApiProvider).getMyExams();
        if (!mounted) return;
        setState(() {
          _main = mine.mainCode;
          _others = mine.otherCodes;
          _loaded = true;
        });
      } on Object {
        if (mounted) setState(() => _loaded = true);
      }
    });
  }

  Future<void> _save() async {
    final main = _main;
    if (main == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(hmApiProvider).putMyExams(main, _others);
      ref
        ..invalidate(mainExamCodeProvider)
        ..invalidate(tracksProvider);
      if (mounted) Navigator.of(context).pop(true);
    } on HmApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'LIMIT_REACHED') {
        // The free plan follows one exam; say so at the point of adding a second one.
        await showProLimitSheetOnce(
          context,
          ref,
          FeatureLimitView.fromError(e.details),
          force: true,
        );
      } else {
        HmToast.of(context).failure(e);
      }
    } on Object catch (e) {
      if (mounted) {
        HmToast.of(context).failure(e);
      }
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => HmScreen(
    title: 'My exams',
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: HmSpace.md),
        child: FilledButton(
          key: const Key('exams-save'),
          onPressed: _main == null || _saving ? null : _save,
          child: Text(_saving ? 'Saving' : 'Save'),
        ),
      ),
    ],
    body: !_loaded
        ? const Center(child: HmSpinner())
        : ListView(
            padding: const EdgeInsets.all(HmSpace.lg),
            children: [
              if (ref.watch(pausedExamNoticeProvider) case final notice?) ...[
                HmCard(
                  key: const Key('exams-paused-notice'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Text(notice.message),
                    ],
                  ),
                ),
                const SizedBox(height: HmSpace.lg),
              ],
              TrackPicker(
                main: _main,
                others: _others,
                onMain: (c) => setState(() {
                  _main = c;
                  _others = _others.where((o) => o != c).toList();
                }),
                onClearMain: () => setState(() => _main = null),
                onToggleOther: (c) => setState(() {
                  _others = _others.contains(c)
                      ? _others.where((o) => o != c).toList()
                      : (_others.length < 2 ? [..._others, c] : _others);
                }),
              ),
            ],
          ),
  );
}
