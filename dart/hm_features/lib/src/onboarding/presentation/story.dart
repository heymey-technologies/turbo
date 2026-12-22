import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

/// "The Lamplighter" (BOLT-0111): five short story scenes woven into onboarding. Each scene sits at the
/// top of an existing step and changes nothing about the step itself.
enum StoryScene {
  darkHall(
    'The quiet hall',
    'A quiet study hall is waiting for its first light. You are the new Lamplighter.',
  ),
  chooseExam(
    'Choose your exam',
    'Each exam has its own hall. Pick the one you are aiming for.',
  ),
  yourPlan(
    'Your plan',
    'Every topic is a lamp. Your plan tells you which lamp to light next.',
  ),
  firstLesson(
    'Your first lesson',
    'A lesson is how you light a lamp. Read it, then answer a short check.',
  ),
  firstLamp(
    'Your first lamp',
    'Light one lamp and the hall starts to glow. A lamp softens when a topic needs another look, and relighting it helps you remember.',
  );

  const StoryScene(this.title, this.line);

  final String title;
  final String line;

  /// The lamp warms a little with each scene: soft in the first, bright in the last.
  double get glow => index / (StoryScene.values.length - 1);

  /// Mey's pose for this scene (BOLT-0117).
  HmPic get pose => switch (this) {
    darkHall => HmPic.meySleepy,
    chooseExam => HmPic.meyThink,
    yourPlan => HmPic.meyCalendar,
    firstLesson => HmPic.meyReading,
    firstLamp => HmPic.meyCheer,
  };
}

/// True while story scenes show in onboarding. "Skip story" turns it off.
class StoryToggle extends Notifier<bool> {
  @override
  bool build() => true;

  void skip() => state = false;

  void show() => state = true;
}

final storyOnProvider = NotifierProvider<StoryToggle, bool>(StoryToggle.new);

/// One scene as a compact panel above an onboarding step, with "Skip story". Fades in over
/// 300 ms; still under reduce motion, Calm Mode and Lite Mode.
class StorySceneCard extends ConsumerWidget {
  const StorySceneCard({super.key, required this.scene});

  final StoryScene scene;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(storyOnProvider)) return const SizedBox.shrink();
    // Mey tells the scene in a speech bubble (BOLT-0121).
    final panel = HmMeySays(
      key: Key('story-${scene.name}'),
      pose: scene.pose,
      eyebrow: 'The Lamplighter · ${scene.title}',
      text: scene.line,
      size: 104,
      trailing: Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          key: const Key('story-skip'),
          onPressed: () => ref.read(storyOnProvider.notifier).skip(),
          child: const Text('Skip story'),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.lg),
      child: StoryEntrance(key: ValueKey(scene), child: panel),
    );
  }
}

/// Fades and lifts [child] in once (300 ms). No motion under reduce motion, Calm Mode or Lite Mode.
class StoryEntrance extends StatelessWidget {
  const StoryEntrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (HmModes.reduceMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: c),
      ),
    );
  }
}

class _ScenePanel extends StatelessWidget {
  const _ScenePanel({super.key, required this.scene, this.large = false});

  final StoryScene scene;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final narrow = MediaQuery.textScalerOf(context).scale(16) / 16 > 1.4;
    final pic = HmMey(scene.pose, size: large ? 150 : 84);
    // Warm light (BOLT-0117): an amber-tinted card with Mey in the scene's pose.
    return Semantics(
      container: true,
      label: 'Story, ${scene.title}',
      child: HmCard(
        key: Key('story-${scene.name}'),
        color: context.tint(HmTint.amber),
        padding: EdgeInsets.all(large ? HmSpace.xl : HmSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (!narrow) ...[pic, const SizedBox(width: HmSpace.md)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'The Lamplighter · ${scene.index + 1} of ${StoryScene.values.length}',
                        style: text.labelLarge?.copyWith(color: p.goldText),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Text(
                        scene.title,
                        style: (large ? text.headlineSmall : text.titleLarge)
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Text(
                        scene.line,
                        style: (large ? text.titleMedium : text.bodyLarge)
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Replays all five scenes from Profile. "Skip story" or the last "Done" closes it.
class StoryReplayScreen extends StatefulWidget {
  const StoryReplayScreen({super.key});

  @override
  State<StoryReplayScreen> createState() => _StoryReplayScreenState();
}

class _StoryReplayScreenState extends State<StoryReplayScreen> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final scene = StoryScene.values[_i];
    final last = _i == StoryScene.values.length - 1;
    return HmScreen(
      title: 'The Lamplighter',
      actions: [
        TextButton(
          key: const Key('story-replay-skip'),
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Skip story'),
        ),
      ],
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            AnimatedSwitcher(
              duration: HmModes.reduceMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              child: _ScenePanel(
                key: ValueKey(scene),
                scene: scene,
                large: true,
              ),
            ),
            const SizedBox(height: HmSpace.xl),
            HmPrimaryButton(
              key: const Key('story-replay-next'),
              label: last ? 'Done' : 'Next scene',
              onPressed: last
                  ? () => Navigator.of(context).maybePop()
                  : () => setState(() => _i++),
            ),
          ],
        ),
      ),
    );
  }
}
