import 'package:material_ui/material_ui.dart';

import '../../tracks/presentation/track_picker.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../../eligibility/presentation/eligibility_result_view.dart';
import '../../invite/presentation/invite_screen.dart';
import '../../study_map/application/study_providers.dart';
import '../../study_map/presentation/study_map_body.dart';
import '../application/onboarding_controller.dart';
import 'onboarding_page.dart';
import 'sign_in_steps.dart';
import 'story.dart';

/// Step 3: the eligibility result with share + official links.
class ResultStep extends ConsumerWidget {
  const ResultStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    final result = state.result!;
    return SafeArea(
      child: EligibilityResultView(
        result: result,
        onOpenLink: (exam) =>
            ref.read(linkOpenerProvider).open(exam.officialUrl),
        onShare: () =>
            ref.read(shareServiceProvider).shareText(result.shareText()),
        onContinue: c.continueToPickExams,
        onChangeAnswers: c.back,
      ),
    );
  }
}

/// Step 4: main exam + up to 2 more.
/// The exam picture in the picker (design/ui/03, BOLT-0117): book for Group 4, office for Group 2/2A,
/// tower for Group 1, book again for anything else.
HmPic examPic(String code) => code.contains('group-1') || code.endsWith('g1')
    ? HmPic.icGroup1
    : code.contains('group-2') || code.contains('g2')
    ? HmPic.icGroup2
    : HmPic.icGroup4;

/// Plan v2: step 2 is choosing the exams, from every exam HeyMey covers (search, quick groups, filters).
class PickExamsStep extends ConsumerWidget {
  const PickExamsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    return OnboardingPage(
      title: 'What are you preparing for?',
      scene: StoryScene.chooseExam,
      subtitle:
          'Tap up to 3 exams. The first one is your main exam. You can change them later.',
      children: [
        TrackPicker(
          main: state.mainExam,
          others: state.otherExams,
          onMain: c.chooseMainExam,
          onToggleOther: c.toggleOtherExam,
          onClearMain: c.clearMainExam,
          maxOthers: OnboardingState.maxOtherExams,
          // An approved minor sees only exams written for minors; the server refuses the rest.
          onlyForMinors: state.isMinor,
        ),
        const SizedBox(height: 16),
        HmPrimaryButton(
          key: const Key('exams-continue'),
          label: 'Continue',
          onPressed: state.mainExam == null ? null : c.continueToAnswers,
        ),
        const SizedBox(height: 8),
        HmSecondaryButton(label: 'Back', onPressed: c.back),
      ],
    );
  }
}

/// Step 5: the Study Map preview (public route), then "Save your progress".
class MapPreviewStep extends ConsumerWidget {
  const MapPreviewStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    final map = ref.watch(studyMapProvider(state.mainExam!));
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: map.when(
              loading: () =>
                  const HmSkeletonList(label: 'Loading your Study Map'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () =>
                    ref.invalidate(studyMapProvider(state.mainExam!)),
              ),
              data: (m) => StudyMapBody(
                map: m,
                lite: ref.watch(liteModeProvider),
                header: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StorySceneCard(scene: StoryScene.yourPlan),
                      Semantics(
                        header: true,
                        child: Text(
                          'Your Study Map',
                          style: text.headlineSmall,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Each lamp is one topic. Study a topic to light its lamp.',
                        style: text.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                HmPrimaryButton(
                  key: const Key('save-progress'),
                  label: 'Save your progress',
                  onPressed: c.continueToSave,
                ),
                const SizedBox(height: 8),
                HmSecondaryButton(label: 'Back', onPressed: c.back),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Step 7a: email.
class EmailStep extends ConsumerStatefulWidget {
  const EmailStep({super.key});

  @override
  ConsumerState<EmailStep> createState() => _EmailStepState();
}

class _EmailStepState extends ConsumerState<EmailStep> {
  late final _controller = TextEditingController(
    text: ref.read(onboardingControllerProvider).email,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    return OnboardingPage(
      title: state.signInOnly ? 'Sign in' : 'Save your progress',
      scene: state.signInOnly ? null : StoryScene.firstLesson,
      pose: HmPic.meyWave,
      subtitle: state.signInOnly
          ? 'We will send a 6-digit code to your email. After that you choose a password.'
          : 'We will send a 6-digit code to confirm your email. Then you choose a password for next time.',
      children: [
        TextField(
          key: const Key('email-field'),
          controller: _controller,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
          onSubmitted: (_) => c.requestCode(_controller.text),
        ),
        StepError(state.error),
        const SizedBox(height: 16),
        HmPrimaryButton(
          key: const Key('send-code'),
          label: 'Send code',
          busy: state.busy,
          onPressed: () => c.requestCode(_controller.text),
        ),
        const PasswordlessOptions(),
        if (!state.signInOnly) ...[
          const SizedBox(height: 8),
          HmSecondaryButton(
            key: const Key('try-as-guest'),
            label: 'Try it now without email',
            onPressed: state.busy ? null : c.tryAsGuest,
          ),
        ],
        const SizedBox(height: 8),
        HmSecondaryButton(label: 'Back', onPressed: c.back),
      ],
    );
  }
}

/// Step 7b: the 6-digit code (paste works, resend after 60 s).
class CodeStep extends ConsumerWidget {
  const CodeStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    return OnboardingPage(
      title: 'Enter your code',
      pose: HmPic.meyWink,
      subtitle:
          'We sent a 6-digit code to ${state.email}. It works for 10 minutes.',
      children: [
        HmCodeEntry(
          onSubmit: c.verifyCode,
          onResend: c.resendCode,
          resendAfter: Duration(seconds: state.resendAfterSeconds),
          errorText: state.error,
          busy: state.busy,
        ),
        const SizedBox(height: 8),
        HmSecondaryButton(label: 'Change email', onPressed: c.back),
      ],
    );
  }
}

/// Shown under the consent choices (compliance C3).
const consentFooter =
    'You can change these choices any time in Profile. Questions or complaints: grievance@heymey.app.';

/// Step 8: DPDP consent. Short, required item separate from optional choices, NOTHING pre-ticked.
class ConsentStep extends ConsumerWidget {
  const ConsentStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    final notice = state.notice!;
    final text = Theme.of(context).textTheme;
    final required = notice.purposes.where((p) => p.required).toList();
    final optional = notice.purposes.where((p) => !p.required).toList();

    Widget tile(ConsentPurposeInfo p, {required bool isRequired}) => ChoiceBox(
      selected: state.consents[p.purpose] == true,
      child: CheckboxListTile(
        key: Key('consent-${p.purpose}'),
        value: state.consents[p.purpose] == true,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          isRequired ? '${p.title} (needed)' : p.title,
          style: text.titleSmall,
        ),
        subtitle: Text(p.description),
        onChanged: (v) => c.setConsent(p.purpose, v ?? false),
      ),
    );

    return OnboardingPage(
      title: 'Your data, your choice',
      scene: StoryScene.firstLamp,
      pose: HmPic.meyWave,
      subtitle: 'Please read and choose. Nothing is ticked for you.',
      children: [
        if (required.isNotEmpty) ...[
          Semantics(
            header: true,
            child: Text('Needed to use HeyMey', style: text.titleMedium),
          ),
          for (final p in required) tile(p, isRequired: true),
        ],
        if (optional.isNotEmpty) ...[
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text('Optional choices', style: text.titleMedium),
          ),
          for (final p in optional) tile(p, isRequired: false),
        ],
        const SizedBox(height: 16),
        Text(
          consentFooter,
          key: const Key('consent-footer'),
          style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const Key('consent-privacy'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => ref.read(linkOpenerProvider).open(privacyUrl),
            child: const Text('Read our Privacy Policy'),
          ),
        ),
        if (!state.signInOnly) const InviteCodeField(),
        StepError(state.error),
        const SizedBox(height: 16),
        HmPrimaryButton(
          key: const Key('consent-continue'),
          label: 'Save my choices and continue',
          busy: state.busy,
          onPressed: state.requiredConsentsGiven ? c.acceptConsents : null,
        ),
      ],
    );
  }
}
