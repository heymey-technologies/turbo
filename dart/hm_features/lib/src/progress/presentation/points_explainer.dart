import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// Short, honest copy on Points, Trophies and Sparks. Points are earned by studying and games, never bought.
/// Sparks are a separate thing that can only be bought, and no game gives them out.
const pointsExplainerLines = <(String, String)>[
  (
    'Points',
    'You earn Points by studying: lighting lamps, finishing checks and playing the games in Play. Points can never be bought.',
  ),
  (
    'What Points are for',
    'Points unlock cosmetics such as avatar frames and themes. They are not money and cannot be cashed out.',
  ),
  (
    'Trophies',
    'A trophy is earned when you reach its goal, for example your first lit lamp. Each locked trophy shows its goal and your real progress.',
  ),
  (
    'Sparks are different',
    'Sparks are bought, and only spent on cosmetics. No game or trophy gives Sparks, and Points never turn into Sparks.',
  ),
];

/// Opens the Points and Trophies explainer as a sheet.
Future<void> showPointsExplainer(BuildContext context) => showHmSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const PointsExplainerSheet(),
);

class PointsExplainerSheet extends StatelessWidget {
  const PointsExplainerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('points-explainer'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text('Points and trophies', style: text.titleLarge),
            ),
            const SizedBox(height: HmSpace.md),
            for (final (title, body) in pointsExplainerLines) ...[
              Text(title, style: text.titleSmall),
              const SizedBox(height: 2),
              Text(body, style: text.bodyMedium),
              const SizedBox(height: HmSpace.md),
            ],
          ],
        ),
      ),
    );
  }
}
