import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// The unlock moment (r22). The first trophy gets the celebration; if celebrations are off (Calm Mode, Lite Mode,
/// reduce motion, or the Exam Hall) it gets a plain message instead. Any others are named in one message so a burst of
/// unlocks never stacks up pop-ups. [titles] come from the server, in the order they were earned.
Future<void> celebrateTrophies(
  BuildContext context,
  List<String> titles,
) async {
  if (titles.isEmpty || !context.mounted) return;
  final toast = HmToast.of(context);
  final shown = await HmCelebration.show(
    context,
    kind: HmCelebrationKind.trophy,
    title: 'Trophy unlocked',
    subtitle: titles.first,
  );
  if (!shown) {
    toast.show('Trophy unlocked: ${titles.first}', kind: HmToastKind.success);
  }
  if (titles.length > 1) {
    toast.show(
      titles.length == 2
          ? 'Also unlocked: ${titles[1]}'
          : 'Also unlocked: ${titles.skip(1).join(', ')}',
      kind: HmToastKind.success,
    );
  }
}
