import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/next_action.dart';

/// Today's one hero (engagement step 1): the next step in a compact card, with one Start button where the
/// thumb rests and a small two-minute option for low-energy days. One tap starts the activity itself.
class NextActionHero extends StatelessWidget {
  const NextActionHero({
    super.key,
    required this.next,
    required this.onOpen,
    this.note,
  });

  /// A short line above the buttons, such as "Done. Well done." once today's plan step is finished.
  final String? note;

  final NextActions next;
  final ValueChanged<NextAction> onOpen;

  @override
  Widget build(BuildContext context) {
    final a = next.primary;
    final quick = next.quick;
    final m = a.minutesLabel;
    final resume = a.kind == NextActionKind.resume;
    return HmCompactHero(
      key: const Key('today-next'),
      eyebrow: resume ? 'Pick up where you stopped' : 'Your next step',
      title: resume ? 'Continue: ${a.title}' : a.title,
      message: a.reason,
      pic: switch (a.kind) {
        NextActionKind.relight => HmPic.lampLit,
        NextActionKind.setUpPlan => HmPic.meyThink,
        NextActionKind.map => HmPic.meyHoldLamp,
        _ => HmPic.meyReading,
      },
      banner: note == null
          ? null
          : Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: context.hm.success),
                  const SizedBox(width: HmSpace.sm),
                  Expanded(child: Text(note!)),
                ],
              ),
            ),
      primaryKey: const Key('today-next-start'),
      primaryLabel: m == null ? a.verb : '${a.verb} · $m',
      primarySemanticLabel: '${a.verb} ${a.title}${m == null ? '' : ', $m'}',
      primaryIcon: Icons.play_arrow_rounded,
      onPrimary: () => onOpen(a),
      actions: [
        if (quick != null)
          HmGhostButton(
            key: const Key('today-next-quick'),
            label: '2-minute session',
            semanticLabel: '2-minute session: ${quick.title}. ${quick.reason}',
            icon: Icons.bolt_rounded,
            onPressed: () => onOpen(quick),
          ),
      ],
    );
  }
}
