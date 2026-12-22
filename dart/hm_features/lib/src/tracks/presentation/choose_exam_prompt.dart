import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../engage/application/engage_providers.dart';

/// The route of the exam picker (ChangeExamsScreen).
const myExamsRoute = '/my-exams';

/// Opens the exam picker. The picker refreshes everything that hangs on the main exam when it saves.
void openExamPicker(BuildContext context, WidgetRef ref) =>
    ref.read(routeOpenerProvider)(context, myExamsRoute);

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
  Widget build(BuildContext context, WidgetRef ref) => HmEmptyView(
    key: const Key('choose-exam'),
    title: 'Choose your exam',
    message: message,
    mood: HmMood.think,
    actionLabel: 'Choose your exam',
    onAction: () => openExamPicker(context, ref),
  );
}
