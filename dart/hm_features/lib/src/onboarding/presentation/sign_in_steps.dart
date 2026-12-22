import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/onboarding_controller.dart';
import '../data/sign_in_platform.dart';
import 'onboarding_page.dart';

/// r24 sign-in: email + password, then the passwordless options and "Forgot password".
class SignInStep extends ConsumerStatefulWidget {
  const SignInStep({super.key});

  @override
  ConsumerState<SignInStep> createState() => _SignInStepState();
}

class _SignInStepState extends ConsumerState<SignInStep> {
  late final _email = TextEditingController(
    text: ref.read(onboardingControllerProvider).email,
  );
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    void submit() => c.signInWithPassword(_email.text, _password.text);
    return OnboardingPage(
      title: 'Sign in',
      pose: HmPic.meyWave,
      subtitle: 'Welcome back. Your lamps are where you left them.',
      children: [
        AutofillGroup(
          child: Column(
            children: [
              TextField(
                key: const Key('email-field'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const SizedBox(height: HmSpace.md),
              PasswordField(
                key: const Key('password-field'),
                controller: _password,
                label: 'Password',
                autofill: AutofillHints.password,
                onSubmitted: submit,
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: HmGhostButton(
            key: const Key('forgot-password'),
            label: 'Forgot password?',
            onPressed: state.busy ? null : () => c.forgotPassword(_email.text),
          ),
        ),
        StepError(state.error),
        const SizedBox(height: HmSpace.md),
        HmPrimaryButton(
          key: const Key('password-sign-in'),
          label: 'Sign in',
          busy: state.busy,
          onPressed: submit,
        ),
        const PasswordlessOptions(),
        const SizedBox(height: HmSpace.sm),
        HmGhostButton(
          key: const Key('use-email-code'),
          label: 'No password yet? Sign in with an email code',
          onPressed: state.busy ? null : c.useEmailCode,
        ),
        HmSecondaryButton(label: 'Back', onPressed: c.back),
      ],
    );
  }
}

/// r24: the first password, right after the first email code. Required: later sign-ins use it.
class CreatePasswordStep extends ConsumerStatefulWidget {
  const CreatePasswordStep({super.key});

  @override
  ConsumerState<CreatePasswordStep> createState() => _CreatePasswordStepState();
}

class _CreatePasswordStepState extends ConsumerState<CreatePasswordStep> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    void submit() => c.createPassword(_password.text, _confirm.text);
    return OnboardingPage(
      title: 'Choose a password',
      pose: HmPic.meyWink,
      subtitle:
          'Your email is confirmed. Next time, sign in with your email and this password.',
      children: [
        AutofillGroup(
          child: Column(
            children: [
              PasswordField(
                key: const Key('new-password-field'),
                controller: _password,
                label: 'New password',
                autofill: AutofillHints.newPassword,
                helper:
                    'At least ${OnboardingController.minPasswordLength} characters. A short sentence is easy to remember.',
              ),
              const SizedBox(height: HmSpace.md),
              PasswordField(
                key: const Key('confirm-password-field'),
                controller: _confirm,
                label: 'Type it again',
                autofill: AutofillHints.newPassword,
                onSubmitted: submit,
              ),
            ],
          ),
        ),
        StepError(state.error),
        const SizedBox(height: HmSpace.lg),
        HmPrimaryButton(
          key: const Key('save-password'),
          label: 'Save password',
          busy: state.busy,
          onPressed: submit,
        ),
      ],
    );
  }
}

/// r24: forgot password. The 6-digit reset code from the email and the new password.
class ResetPasswordStep extends ConsumerStatefulWidget {
  const ResetPasswordStep({super.key});

  @override
  ConsumerState<ResetPasswordStep> createState() => _ResetPasswordStepState();
}

class _ResetPasswordStepState extends ConsumerState<ResetPasswordStep> {
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    void submit() => c.resetPassword(_code.text, _password.text, _confirm.text);
    return OnboardingPage(
      title: 'Set a new password',
      pose: HmPic.meyWink,
      subtitle:
          'If ${state.email} has a HeyMey account, we sent it a 6-digit code. It works for 10 minutes. Check spam too.',
      children: [
        TextField(
          key: const Key('reset-code-field'),
          controller: _code,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(
            labelText: '6-digit code',
            prefixIcon: Icon(Icons.pin_outlined),
          ),
        ),
        const SizedBox(height: HmSpace.md),
        AutofillGroup(
          child: Column(
            children: [
              PasswordField(
                key: const Key('new-password-field'),
                controller: _password,
                label: 'New password',
                autofill: AutofillHints.newPassword,
                helper:
                    'At least ${OnboardingController.minPasswordLength} characters.',
              ),
              const SizedBox(height: HmSpace.md),
              PasswordField(
                key: const Key('confirm-password-field'),
                controller: _confirm,
                label: 'Type it again',
                autofill: AutofillHints.newPassword,
                onSubmitted: submit,
              ),
            ],
          ),
        ),
        StepError(state.error),
        const SizedBox(height: HmSpace.lg),
        HmPrimaryButton(
          key: const Key('reset-password'),
          label: 'Save and sign in',
          busy: state.busy,
          onPressed: submit,
        ),
        const SizedBox(height: HmSpace.sm),
        HmGhostButton(
          key: const Key('resend-reset-code'),
          label: 'Send a new code',
          onPressed: state.busy ? null : c.resendResetCode,
        ),
        Text(
          'Saving also signs you out of your other devices.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.hm.textMuted),
        ),
        const SizedBox(height: HmSpace.sm),
        HmSecondaryButton(label: 'Back', onPressed: c.back),
      ],
    );
  }
}

/// "Continue with Google" and "Use a passkey", shown only when both the server and this device support them.
/// When email codes cannot be sent today it explains why and puts these first.
class PasswordlessOptions extends ConsumerWidget {
  const PasswordlessOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    final platform = ref.watch(signInPlatformProvider);
    final methods = state.methods;
    // A guardian-approved under-18 signs up with their own email only (the approval is tied to it).
    final google =
        !state.isMinor && methods?.google == true && platform.supportsGoogle;
    final passkey =
        !state.isMinor && methods?.passkey == true && platform.supportsPasskeys;
    final quota = state.emailQuotaExhausted;
    if (!google && !passkey) {
      return quota
          ? const Padding(
              padding: EdgeInsets.only(top: HmSpace.md),
              child: _QuotaNote(alternatives: false),
            )
          : const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (quota) ...[
            const _QuotaNote(alternatives: true),
            const SizedBox(height: HmSpace.md),
          ] else
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.md),
              child: Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: HmSpace.md),
                    child: Text(
                      'or',
                      style: text.labelLarge?.copyWith(
                        color: context.hm.textMuted,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
            ),
          if (google)
            HmSecondaryButton(
              key: const Key('google-sign-in'),
              label: 'Continue with Google',
              icon: Icons.account_circle_outlined,
              onPressed: state.busy ? null : c.signInWithGoogle,
            ),
          if (google && passkey) const SizedBox(height: HmSpace.sm),
          if (passkey)
            HmSecondaryButton(
              key: const Key('passkey-sign-in'),
              label: 'Sign in with a passkey',
              icon: Icons.fingerprint_rounded,
              onPressed: state.busy ? null : c.signInWithPasskey,
            ),
        ],
      ),
    );
  }
}

class _QuotaNote extends StatelessWidget {
  const _QuotaNote({required this.alternatives});

  final bool alternatives;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('email-quota-note'),
        padding: const EdgeInsets.all(HmSpace.md),
        decoration: BoxDecoration(
          color: p.infoTint,
          borderRadius: BorderRadius.circular(HmRadius.md),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.mark_email_unread_outlined, color: p.info),
            const SizedBox(width: HmSpace.sm),
            Expanded(
              child: Text(
                alternatives
                    ? "We have reached today's email limit. You can still sign in right now:"
                    : "We have reached today's email limit. Try again tomorrow, or sign in with your password.",
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: p.onInfoTint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A password box with a show/hide toggle (48 dp target).
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.autofill,
    this.helper,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String autofill;
  final String? helper;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    obscureText: _hidden,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: [widget.autofill],
    maxLength: 128,
    textInputAction: widget.onSubmitted == null
        ? TextInputAction.next
        : TextInputAction.done,
    onSubmitted: (_) => widget.onSubmitted?.call(),
    decoration: InputDecoration(
      labelText: widget.label,
      helperText: widget.helper,
      helperMaxLines: 3,
      counterText: '',
      prefixIcon: const Icon(Icons.lock_outline_rounded),
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
  );
}
