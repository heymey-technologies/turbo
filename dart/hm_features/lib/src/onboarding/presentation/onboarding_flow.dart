import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../invite/application/invite_controller.dart';
import '../../plan/application/plan_setup_controller.dart';
import '../application/onboarding_controller.dart';
import '../../engage/application/analytics.dart';
import 'answers_step.dart';
import '../../guardian/presentation/minor_steps.dart';
import 'dob_step.dart';
import 'later_steps.dart';
import 'sign_in_steps.dart';
import 'passkey_offer.dart';
import 'story_intro.dart';
import '../data/sign_in_platform.dart';

/// Onboarding (§17.1): value before login. When it finishes the session becomes signed in and the
/// app router opens the shell.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key, this.onFinished, this.showIntro = false});

  final VoidCallback? onFinished;

  /// Shows the four swipeable story cards before the first step (design/ui/02, BOLT-0117).
  final bool showIntro;

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  late bool _intro = widget.showIntro;

  @override
  Widget build(BuildContext context) {
    final onFinished = widget.onFinished;
    ref.listen(onboardingControllerProvider.select((s) => s.step), (_, step) {
      // Consent-gated: before the learner has agreed (and for anyone under 18) nothing is recorded.
      track(ref, Ev.onboardingStep, {'step': step.name});
      if (step == OnboardingStep.done) {
        // Plan setup comes next (§17.1 step 9, BOLT-0018); set before sign-in so the router sees it.
        ref
            .read(planSetupPendingProvider.notifier)
            .set(ref.read(onboardingControllerProvider.notifier).newAccount);
        // Offer a passkey once on Today, only on a phone that supports one and never for a guest or a minor.
        final nc = ref.read(onboardingControllerProvider.notifier);
        ref
            .read(passkeyOfferPendingProvider.notifier)
            .set(
              !nc.isGuest &&
                  !ref.read(onboardingControllerProvider).isMinor &&
                  ref.read(signInPlatformProvider).supportsPasskeys,
            );
        ref.read(sessionProvider.notifier).markSignedIn();
        // The invite code typed on the last step is claimed once, now that the account exists.
        unawaited(
          claimPendingInviteCode(
            pending: ref.read(pendingInviteCodeProvider),
            api: ref.read(hmApiProvider),
            isGuest: ref.read(onboardingControllerProvider.notifier).isGuest,
          ),
        );
        onFinished?.call();
      }
    });
    final step = ref.watch(onboardingControllerProvider.select((s) => s.step));
    final c = ref.read(onboardingControllerProvider.notifier);
    final canGoBack = switch (step) {
      OnboardingStep.under18 ||
      OnboardingStep.guardianEmail ||
      OnboardingStep.guardianWait ||
      OnboardingStep.answers ||
      OnboardingStep.result ||
      OnboardingStep.pickExams ||
      OnboardingStep.mapPreview ||
      OnboardingStep.email ||
      OnboardingStep.code ||
      OnboardingStep.signIn ||
      OnboardingStep.resetPassword => true,
      _ => false,
    };
    if (_intro && step == OnboardingStep.dob) {
      return Scaffold(
        body: StoryIntro(onDone: () => setState(() => _intro = false)),
      );
    }
    return PopScope(
      canPop: !canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) c.back();
      },
      child: Scaffold(
        body: Column(
          children: [
            if (_stepNumber(step) case final n?)
              SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    if (canGoBack)
                      IconButton(
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: c.back,
                      )
                    else
                      const SizedBox(width: HmSpace.sm),
                    Expanded(
                      child: HmStepHeader(step: n, total: _totalSteps),
                    ),
                  ],
                ),
              ),
            Expanded(child: _body(step)),
          ],
        ),
      ),
    );
  }

  static const _totalSteps = 8;

  /// The progress header number for each step (§17.1); none on the age stop or the hand-off.
  static int? _stepNumber(OnboardingStep step) => switch (step) {
    OnboardingStep.dob => 1,
    OnboardingStep.answers => 2,
    OnboardingStep.result => 3,
    OnboardingStep.pickExams => 4,
    OnboardingStep.mapPreview => 5,
    OnboardingStep.email => 6,
    OnboardingStep.code => 7,
    OnboardingStep.createPassword => 7,
    OnboardingStep.consent => 8,
    _ => null,
  };

  Widget _body(OnboardingStep step) => AnimatedSwitcher(
    duration: HmMotion.screenTransition,
    child: KeyedSubtree(
      key: ValueKey(step),
      child: switch (step) {
        OnboardingStep.dob => const DobStep(),
        OnboardingStep.under18 => const Under18View(),
        OnboardingStep.guardianEmail => const GuardianEmailStep(),
        OnboardingStep.guardianWait => const GuardianWaitStep(),
        OnboardingStep.answers => const AnswersStep(),
        OnboardingStep.result => const ResultStep(),
        OnboardingStep.pickExams => const PickExamsStep(),
        OnboardingStep.mapPreview => const MapPreviewStep(),
        OnboardingStep.email => const EmailStep(),
        OnboardingStep.code => const CodeStep(),
        OnboardingStep.signIn => const SignInStep(),
        OnboardingStep.createPassword => const CreatePasswordStep(),
        OnboardingStep.resetPassword => const ResetPasswordStep(),
        OnboardingStep.consent => const ConsentStep(),
        OnboardingStep.done => const HmLoadingView(label: 'Opening HeyMey'),
      },
    ),
  );
}
