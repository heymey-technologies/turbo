import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

/// "How HeyMey works" (R22): a short guided flow, one idea per card, led by Mey. It shows once on the
/// first visit to Today, never blocks (Skip is always there) and opens again from Settings > Help.
class GuideStep {
  const GuideStep({
    required this.pic,
    required this.title,
    required this.body,
    this.where,
  });

  final HmPic pic;
  final String title;
  final String body;

  /// Where in the app this lives, e.g. "Map tab". Shown as a small label.
  final String? where;
}

abstract final class HowItWorksCopy {
  static const title = 'How HeyMey works';

  static const steps = [
    GuideStep(
      pic: HmPic.meyWave,
      title: 'Your exam runs everything',
      body:
          'The exam you chose sets your map, lessons, practice, mocks and alerts. '
          'You can change it later in Settings.',
      where: 'Settings',
    ),
    GuideStep(
      pic: HmPic.meyHoldLamp,
      title: 'Every topic is a lamp',
      body:
          'Read a lesson, then pass a short check. That lights the lamp on your Study Map.',
      where: 'Map tab',
    ),
    GuideStep(
      pic: HmPic.meyThink,
      title: 'Lamps dim as you forget',
      body:
          'A dim lamp needs a quick recall to relight. Pass the later checks and the lamp turns Gold.',
      where: 'Map tab',
    ),
    GuideStep(
      pic: HmPic.meyPencil,
      title: 'Practice finds weak spots',
      body:
          'Practice and past papers show what to fix. Questions you miss go to a list you can redo.',
      where: 'Map tab',
    ),
    GuideStep(
      pic: HmPic.meyCheer,
      title: 'Mocks feel like the real exam',
      body:
          'Exam Hall mocks follow your exam\'s timing, sections and marking. '
          'Free and Pro mocks differ in how many you get and how much the report shows.',
      where: 'Today, Exam Hall',
    ),
    GuideStep(
      pic: HmPic.meyProud,
      title: 'Readiness is a plain score',
      body:
          'It comes from a simple formula, not a guess about your result. Open it to see what counts.',
      where: 'Today',
    ),
    GuideStep(
      pic: HmPic.meyCalendar,
      title: 'My Plan gives one step at a time',
      body:
          'It spreads your study over the days before your exam. Missed a day? Rebalance moves the work forward.',
      where: 'Today, My Plan',
    ),
    GuideStep(
      pic: HmPic.meyFired,
      title: 'Focus when you need it',
      body:
          'Start the focus timer for a study session. On Android it can block distracting apps until you finish.',
      where: 'Today, Focus',
    ),
    GuideStep(
      pic: HmPic.meySquad,
      title: 'Learn with other learners',
      body:
          'The feed shows people preparing for your exam. Post a doubt with the + button, and answer one when you can.',
      where: 'Today, + button',
    ),
  ];
}

/// Storage keys for the one-time guide. Kept next to the story-card keys so one reset covers both.
abstract final class GuideKeys {
  static const seen = 'hm-guide-how-it-works';
}

/// The guided flow. [onDone] runs after the last card or after Skip.
class HowItWorksScreen extends StatefulWidget {
  const HowItWorksScreen({super.key, this.onDone});

  final VoidCallback? onDone;

  @override
  State<HowItWorksScreen> createState() => _HowItWorksScreenState();
}

class _HowItWorksScreenState extends State<HowItWorksScreen> {
  int _i = 0;

  static const _steps = HowItWorksCopy.steps;

  void _close() {
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_i];
    final last = _i == _steps.length - 1;
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final narrow = MediaQuery.textScalerOf(context).scale(16) / 16 > 1.4;
    final short = MediaQuery.sizeOf(context).height < 560;
    return HmScreen(
      title: HowItWorksCopy.title,
      actions: [
        TextButton(
          key: const Key('guide-skip'),
          onPressed: _close,
          child: const Text('Skip'),
        ),
      ],
      body: SafeArea(
        child: HmContentColumn(
          child: Column(
            children: [
              HmStepHeader(step: _i + 1, total: _steps.length),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    HmSpace.lg,
                    HmSpace.sm,
                    HmSpace.lg,
                    HmSpace.lg,
                  ),
                  child: AnimatedSwitcher(
                    duration: hmMotionOff(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    child: Column(
                      key: ValueKey(_i),
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ExcludeSemantics(
                          child: HmMey(
                            step.pic,
                            size: narrow || short ? 96 : 160,
                          ),
                        ),
                        const SizedBox(height: HmSpace.md),
                        if (step.where != null)
                          Text(
                            step.where!,
                            key: const Key('guide-where'),
                            style: text.labelLarge?.copyWith(
                              color: p.primaryText,
                            ),
                          ),
                        const SizedBox(height: HmSpace.xs),
                        Semantics(
                          header: true,
                          child: Text(
                            step.title,
                            key: const Key('guide-title'),
                            textAlign: TextAlign.center,
                            style: text.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: HmSpace.sm),
                        Text(
                          step.body,
                          key: const Key('guide-body'),
                          textAlign: TextAlign.center,
                          style: text.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HmSpace.lg,
                  0,
                  HmSpace.lg,
                  HmSpace.md,
                ),
                child: Row(
                  children: [
                    if (_i > 0)
                      Expanded(
                        child: HmSecondaryButton(
                          key: const Key('guide-back'),
                          label: 'Back',
                          onPressed: () => setState(() => _i--),
                        ),
                      ),
                    if (_i > 0) const SizedBox(width: HmSpace.md),
                    Expanded(
                      flex: 2,
                      child: HmPrimaryButton(
                        key: const Key('guide-next'),
                        label: last ? 'Start with Today' : 'Next',
                        onPressed: last ? _close : () => setState(() => _i++),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wraps Today. On the first visit it opens the guide once, then Today's own one-time story is
/// marked seen too, because the guide already covers it. Local only here; the server keeps the
/// same flag once the contract has a field for it.
class HowItWorksGate extends ConsumerStatefulWidget {
  const HowItWorksGate({super.key, required this.onOpen, required this.child});

  /// Opens the guide (a route push).
  final VoidCallback onOpen;
  final Widget child;

  static Future<void> reset(SecureKeyValue kv) => kv.delete(GuideKeys.seen);

  @override
  ConsumerState<HowItWorksGate> createState() => _HowItWorksGateState();
}

class _HowItWorksGateState extends ConsumerState<HowItWorksGate> {
  bool _checked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_checked) return;
    _checked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOpen());
  }

  Future<void> _maybeOpen() async {
    final kv = ref.read(secureKeyValueProvider);
    if (await kv.read(GuideKeys.seen) != null || !mounted) return;
    // Story first, guide key second: Today's own story waits for the guide key.
    await kv.write('hm-story-today', '1');
    await kv.write(GuideKeys.seen, '1');
    if (!mounted) return;
    widget.onOpen();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
