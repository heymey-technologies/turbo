import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../../onboarding/application/onboarding_controller.dart';
import '../../onboarding/presentation/onboarding_page.dart';
import '../../onboarding/presentation/story.dart';

/// Ages 13 to 17, step 1b: ask a parent or guardian to approve. Only their email is sent, and the server keeps
/// just a hash of it until they approve (plan v2 Phase 7).
class GuardianEmailStep extends ConsumerStatefulWidget {
  const GuardianEmailStep({super.key});

  @override
  ConsumerState<GuardianEmailStep> createState() => _GuardianEmailStepState();
}

class _GuardianEmailStepState extends ConsumerState<GuardianEmailStep> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    return OnboardingPage(
      title: 'Ask a parent or guardian',
      scene: StoryScene.darkHall,
      pose: HmPic.meyWave,
      subtitle:
          'At your age, a parent or legal guardian must say yes before you can use HeyMey. We will email them a code.',
      children: [
        TextField(
          key: const Key('guardian-email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: "Your parent or guardian's email",
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: HmSpace.md),
        Text(
          'We do not create your account until they approve. We keep only a scrambled copy of their email and your date of birth, for 7 days at most.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        StepError(state.error),
        const SizedBox(height: HmSpace.xl),
        HmPrimaryButton(
          key: const Key('guardian-email-send'),
          label: 'Send the email',
          busy: state.busy,
          onPressed: _email.text.trim().isEmpty
              ? null
              : () => c.submitGuardianEmail(_email.text),
        ),
        const SizedBox(height: 8),
        HmSecondaryButton(label: 'Back', onPressed: c.back),
      ],
    );
  }
}

/// Waits for the guardian. Checks every few seconds; when they approve, the young person picks exams and signs
/// in with their own email.
class GuardianWaitStep extends ConsumerStatefulWidget {
  const GuardianWaitStep({super.key});

  @override
  ConsumerState<GuardianWaitStep> createState() => _GuardianWaitStepState();
}

class _GuardianWaitStepState extends ConsumerState<GuardianWaitStep> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => ref
          .read(onboardingControllerProvider.notifier)
          .checkGuardianApproval(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    return OnboardingPage(
      title: 'Waiting for your parent or guardian',
      scene: StoryScene.darkHall,
      pose: HmPic.meyWave,
      subtitle:
          'We emailed ${state.guardianEmail}. Ask them to open HeyMey, choose "I am a parent or guardian", and enter the code. The code works for 7 days.',
      children: [
        const Center(child: HmSpinner()),
        StepError(state.error),
        const SizedBox(height: HmSpace.xl),
        HmPrimaryButton(
          key: const Key('guardian-check-now'),
          label: 'Check now',
          onPressed: c.checkGuardianApproval,
        ),
        const SizedBox(height: 8),
        HmSecondaryButton(label: 'Use a different email', onPressed: c.back),
      ],
    );
  }
}
