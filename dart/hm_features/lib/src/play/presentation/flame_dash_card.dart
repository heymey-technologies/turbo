import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import 'flame_dash_screen.dart';

/// The Flame Dash entry card for the Play hub and Today. It makes no network call: it only opens the game, where the
/// rules, today's state and the board are shown. Nothing here nags or counts down.
class FlameDashCard extends StatelessWidget {
  const FlameDashCard({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HmCard(
      key: const Key('play-flame-dash'),
      color: context.tint(HmTint.sky),
      semanticLabel: 'Open Flame Dash, a 60-second daily run with Mey',
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const FlameDashScreen())),
      child: Row(
        children: [
          const HmPicture(HmPic.meyPeek, width: 64, height: 64),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flame Dash',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '60 seconds with Mey. A new course every day.',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
