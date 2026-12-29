import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../engage/application/engage_providers.dart';
import '../../study_map/application/study_providers.dart';
import '../application/tracks_provider.dart';

/// The route of the exam picker (ChangeExamsScreen).
const myExamsRoute = '/my-exams';

/// Opens the exam picker. The picker refreshes everything that hangs on the main exam when it saves.
void openExamPicker(BuildContext context, WidgetRef ref) =>
    ref.read(routeOpenerProvider)(context, myExamsRoute);

/// What to tell a learner whose exam is not offered right now: why, what they can study today, and what comes next.
typedef PausedExamNotice = ({String title, String message});

PausedExamNotice? pausedExamNotice(List<String> paused, List<String> ready) {
  if (paused.isEmpty) return null;
  final one = paused.length == 1;
  final now = switch (ready.length) {
    0 => '',
    <= 4 => ' You can study ${_and(ready)} now.',
    final n =>
      ' You can choose from $n exams now, such as ${_and(ready.sublist(0, 3))}.',
  };
  return (
    title: '${_and(paused)} ${one ? 'is' : 'are'} not available right now',
    message:
        'We are finishing a smaller set of exams first.$now '
        'We will add more exams later. Your progress is saved.',
  );
}

String _and(List<String> n) => n.length < 2
    ? n.join()
    : '${n.sublist(0, n.length - 1).join(', ')} and ${n.last}';

/// Null unless one of the learner's exams is not offered right now.
final pausedExamNoticeProvider = Provider<PausedExamNotice?>((ref) {
  final paused = ref.watch(pausedExamNamesProvider).value ?? const [];
  if (paused.isEmpty) return null;
  final ready = ref.watch(tracksProvider).value ?? const [];
  return pausedExamNotice(paused, [for (final t in ready) t.name]);
});

/// Shown wherever a screen needs the learner's main exam and none is saved yet (a sign-in that skipped onboarding,
/// or an app closed before the exams were saved). Never a dead end: one tap opens the exam picker.
class ChooseExamPrompt extends ConsumerWidget {
  const ChooseExamPrompt({
    super.key,
    this.message =
        'Your Study Map, lessons, plan and mocks are built around your main exam. Pick it to begin.',
  });

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(pausedExamNoticeProvider);
    return HmEmptyView(
      key: const Key('choose-exam'),
      title: notice?.title ?? 'Choose your exam',
      message: notice?.message ?? message,
      mood: HmMood.think,
      actionLabel: notice == null ? 'Choose your exam' : 'Choose another exam',
      onAction: () => openExamPicker(context, ref),
    );
  }
}
