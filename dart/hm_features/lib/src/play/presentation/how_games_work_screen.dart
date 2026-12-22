import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// "How the games work": plain-English steps and the exact score formulas for each game. The numbers mirror the server
/// rules in `packages/domain/src/modules/games/domain` (flame-dash.ts, confidence-duel.ts). The server does all the
/// scoring; this screen only explains it. Spin chances are never repeated here: Rules & odds shows the live table.
class HowGamesWorkScreen extends StatelessWidget {
  const HowGamesWorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HmScreen(
      title: 'How the games work',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(HmSpace.lg),
            children: const [
              HmEnter(
                child: HmBentoHero(
                  key: Key('how-hero'),
                  eyebrow: 'Play',
                  title: 'Simple rules, nothing hidden',
                  message:
                      'Every game is free. You never stake anything, and prizes are Points only. '
                      'Here is exactly how each score is worked out.',
                  pic: HmPic.meyThumbs,
                  picSize: 112,
                ),
              ),
              _GameGuide(
                key: Key('how-flame-dash'),
                title: 'Flame Dash',
                icon: Icons.local_fire_department_rounded,
                steps: [
                  'You get 60 seconds with Mey the lamp.',
                  'Quick-recall gates come along, each with two or three answers. Tap the right one.',
                  'Questions are facts and definitions from your exam, never sums.',
                  'A wrong tap or a missed gate only resets your combo. Nothing is taken away.',
                ],
                formulaTitle: 'Each right answer scores',
                formula: [
                  '100 points for the right answer',
                  '+10 for each step of your combo, up to 5 steps (up to +50)',
                  '+0 to 40 for speed: the sooner you tap in the gate, the more you get',
                ],
                footer:
                    'Finishing a counted run earns Points; the game screen shows the current amount. '
                    'You get one scored run a day, then practice as much as you like for no Points.',
              ),
              _GameGuide(
                key: Key('how-duel'),
                title: 'Confidence Duel',
                icon: Icons.bolt_rounded,
                steps: [
                  'Answer 5 questions in 150 seconds.',
                  'With each answer, say how sure you are: Not sure, Fairly sure or Certain.',
                  'Being sure and right earns the most. Being sure and wrong earns nothing.',
                ],
                formulaTitle: 'Points for each answer (right / wrong)',
                formula: [
                  'Not sure: 2 / 1',
                  'Fairly sure: 3 / 0',
                  'Certain: 5 / 0',
                ],
                footer:
                    'Your duel score is the sum of the five answers. Duels earn up to 50 Points a day. '
                    'You can never lose Points.',
              ),
              _GameGuide(
                key: Key('how-spin'),
                title: 'Daily Spin',
                icon: Icons.casino_rounded,
                steps: [
                  'One free spin a day. There is no score to work out.',
                  'The prize is drawn on our server, never on your phone.',
                ],
                formulaTitle: 'Your chances',
                formula: [
                  'Every prize and its exact chance is listed in Rules & odds',
                ],
                footer:
                    'Spin again on the same day and you see the same prize.',
              ),
              _GameGuide(
                key: Key('how-more'),
                title: 'Fair for everyone',
                icon: Icons.verified_user_rounded,
                steps: [
                  'The server keeps the clock and the answers. Your phone only sends what you tapped.',
                  'A run sent faster than a person could play still shows your answers, but it is not counted.',
                  'Games sleep from 12 AM to 5 AM India time. Study stays open.',
                ],
                formulaTitle: null,
                formula: [],
                footer: null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameGuide extends StatelessWidget {
  const _GameGuide({
    super.key,
    required this.title,
    required this.icon,
    required this.steps,
    required this.formulaTitle,
    required this.formula,
    required this.footer,
  });

  final String title;
  final IconData icon;
  final List<String> steps;
  final String? formulaTitle;
  final List<String> formula;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HmSectionTitle(title, icon: icon),
        HmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.xs),
                  child: Text('${i + 1}. ${steps[i]}', style: text.bodyMedium),
                ),
              if (formulaTitle != null) ...[
                const SizedBox(height: HmSpace.sm),
                Text(
                  formulaTitle!,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: HmSpace.xs),
                for (final f in formula)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(f, style: text.bodyMedium),
                  ),
              ],
              if (footer != null) ...[
                const SizedBox(height: HmSpace.sm),
                Text(
                  footer!,
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
