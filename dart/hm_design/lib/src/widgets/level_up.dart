import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'buttons.dart';
import 'confetti.dart';
import 'mey.dart';
import 'screen.dart';

/// The level-up moment (plan v2 section 5, Premium feel): a full screen with Mey fired up, the new
/// level and title, and what the level unlocked. Confetti and the pop-in run only when motion is
/// allowed; under Lite Mode or the OS reduce-motion setting the same screen shows still. Calm Mode
/// and the Exam Hall ([HmPlain]) skip it: the level still shows in plain text on Today.
abstract final class HmLevelUp {
  /// Opens the screen. Returns false when it was not shown.
  static Future<bool> show(
    BuildContext context, {
    int? level,
    required String title,
    String? note,
    List<String> unlocked = const [],
  }) async {
    if (!enabled(context)) return false;
    final still = HmModes.reduceMotion(context);
    if (!still) unawaited(HapticFeedback.heavyImpact());
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        transitionDuration: still ? Duration.zero : HmMotion.screenTransition,
        reverseTransitionDuration: still ? Duration.zero : HmMotion.fast,
        pageBuilder: (_, _, _) => HmLevelUpView(
          level: level,
          title: title,
          note: note,
          unlocked: unlocked,
        ),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
    return true;
  }

  /// False in Calm Mode and inside the Exam Hall.
  static bool enabled(BuildContext context) =>
      !HmPlain.of(context) && !(HmModes.maybeOf(context)?.calm ?? false);
}

/// The level-up screen's content. [still] pins it without motion (goldens and tests).
class HmLevelUpView extends StatefulWidget {
  const HmLevelUpView({
    super.key,
    this.level,
    required this.title,
    this.note,
    this.unlocked = const [],
    this.onClose,
    this.still = false,
  });

  /// The new level number; null when the server sends only the new title.
  final int? level;
  final String title;
  final String? note;

  /// What this level opened, in plain words. Empty hides the list.
  final List<String> unlocked;
  final VoidCallback? onClose;
  final bool still;

  @override
  State<HmLevelUpView> createState() => _HmLevelUpViewState();
}

class _HmLevelUpViewState extends State<HmLevelUpView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.still || HmModes.reduceMotion(context)) {
      _pop.value = 1;
    } else if (_pop.value == 0 && !_pop.isAnimating) {
      unawaited(_pop.forward());
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  void _close() {
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      unawaited(Navigator.of(context).maybePop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final motion = !widget.still && !HmModes.reduceMotion(context);
    final light = p.brightness == Brightness.light;
    return Scaffold(
      key: const Key('level-up-screen'),
      backgroundColor: light ? HmTint.amber : p.background,
      body: Stack(
        children: [
          if (motion) const Positioned.fill(child: HmConfetti(pieces: 56)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(kHmScreenPadding),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: CurvedAnimation(
                          parent: _pop,
                          curve: HmMotion.spring,
                        ),
                        child: const HmMey(HmPic.meyFired, size: 168),
                      ),
                      const SizedBox(height: HmSpace.lg),
                      Text(
                        'LEVEL UP',
                        style: text.labelLarge?.copyWith(
                          color: light ? p.goldText : p.gold,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          widget.level == null
                              ? 'New rank'
                              : 'Level ${widget.level}',
                          key: const Key('level-up-level'),
                          textAlign: TextAlign.center,
                          style: text.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: p.text,
                          ),
                        ),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Text(
                        widget.title,
                        key: const Key('level-up-title'),
                        textAlign: TextAlign.center,
                        style: text.titleLarge?.copyWith(
                          color: p.primaryText,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (widget.note != null) ...[
                        const SizedBox(height: HmSpace.sm),
                        Text(
                          widget.note!,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge?.copyWith(color: p.textMuted),
                        ),
                      ],
                      if (widget.unlocked.isNotEmpty) ...[
                        const SizedBox(height: HmSpace.xl),
                        Container(
                          key: const Key('level-up-unlocked'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(HmSpace.lg),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(HmRadius.lg),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'New for you',
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              for (final u in widget.unlocked)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: HmSpace.sm,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.lock_open_rounded,
                                        size: 20,
                                        color: p.success,
                                      ),
                                      const SizedBox(width: HmSpace.sm),
                                      Expanded(
                                        child: Text(u, style: text.bodyLarge),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: HmSpace.xl),
                      HmPrimaryButton(
                        key: const Key('level-up-continue'),
                        label: 'Keep going',
                        onPressed: _close,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
