import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import 'story.dart';

/// Layout shared by onboarding steps: a scrollable column (200% text never overflows) with a
/// readable maximum width.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.illustration,
    this.scene,
    this.pose,
  });

  /// When set and there is no story scene, Mey says [subtitle] in a speech bubble (BOLT-0121).
  final HmPic? pose;

  final String title;
  final String? subtitle;

  /// A friendly drawn picture above the title (BOLT-0022).
  final HmIllustrationKind? illustration;

  /// A Lamplighter story scene shown above the step (BOLT-0111). Hidden after "Skip story".
  final StoryScene? scene;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            // The Scaffold above already shrinks the body for the keyboard (viewInsets is then zero here);
            // this covers a host that does not, so the main button can always be scrolled into view.
            padding: EdgeInsets.fromLTRB(
              HmSpace.xl,
              HmSpace.sm,
              HmSpace.xl,
              HmSpace.xxl + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (scene != null) StorySceneCard(scene: scene!),
                if (illustration != null) ...[
                  Center(child: HmIllustration(kind: illustration!, size: 104)),
                  const SizedBox(height: HmSpace.lg),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: text.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (subtitle != null && pose != null && scene == null) ...[
                  const SizedBox(height: HmSpace.md),
                  HmMeySays(pose: pose!, text: subtitle!),
                ] else if (subtitle != null) ...[
                  const SizedBox(height: HmSpace.sm),
                  Text(
                    subtitle!,
                    style: text.bodyLarge?.copyWith(
                      color: context.hm.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: HmSpace.xl),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A red message under a form, read out by screen readers.
class StepError extends StatelessWidget {
  const StepError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.md),
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(HmSpace.md),
          decoration: BoxDecoration(
            color: context.hm.errorTint,
            borderRadius: BorderRadius.circular(HmRadius.md),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: context.hm.onErrorTint,
              ),
              const SizedBox(width: HmSpace.sm),
              Expanded(
                child: Text(
                  message!,
                  style: TextStyle(color: context.hm.onErrorTint),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded, outlined box around one list choice (exam, consent item). The border turns
/// primary when [selected], so the choice reads by colour and by its tick/radio icon (§10.9).
class ChoiceBox extends StatelessWidget {
  const ChoiceBox({super.key, required this.child, this.selected = false});

  final Widget child;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.md),
      child: AnimatedContainer(
        duration: HmMotion.fast,
        decoration: BoxDecoration(
          color: selected ? context.tint(HmTint.amber) : p.surface,
          borderRadius: BorderRadius.circular(HmRadius.lg),
          border: Border.all(
            color: selected ? p.primary : Colors.transparent,
            width: 2,
          ),
          boxShadow: HmBauhaus.hardShadow(p, offset: const Offset(0, 3)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(HmRadius.lg),
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}
