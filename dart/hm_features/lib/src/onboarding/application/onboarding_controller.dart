import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../eligibility/domain/eligibility_view.dart';
import '../../guardian/data/guardian_repository.dart';
import '../data/onboarding_repository.dart';
import '../data/sign_in_platform.dart';
import '../domain/age_gate.dart';
import '../domain/avatar_choice.dart';
import '../domain/profile_draft.dart';

/// §17.1 steps in Phase 1. Steps 6 (first lamp), 9–11 (plan, squad, alerts) arrive in Phase 2/3
/// (D-2026-10-20-14) and are skipped.
enum OnboardingStep {
  dob,
  under18,
  guardianEmail,
  guardianWait,
  answers,
  result,
  pickExams,
  mapPreview,
  email,
  code,

  /// r24: email + password, with Google, passkey and "Forgot password".
  signIn,

  /// r24: the first password, right after the first email code.
  createPassword,

  /// r24: the reset code and a new password.
  resetPassword,
  consent,
  done,
}

@immutable
class OnboardingState {
  const OnboardingState({
    this.step = OnboardingStep.dob,
    this.draft = const ProfileDraft(),
    this.result,
    this.mainExam,
    this.otherExams = const [],
    this.email = '',
    this.resendAfterSeconds = 60,
    this.notice,
    this.consents = const {},
    this.signInOnly = false,
    this.busy = false,
    this.error,
    this.isMinor = false,
    this.guardianEmail = '',
    this.guardianPairing,
    this.methods,
    this.emailQuotaExhausted = false,
    this.avatarChoice,
    this.avatarKey,
  });

  static const maxOtherExams = 2;

  /// Which passwordless options the server offers; null until loaded (the buttons stay hidden).
  final SignInMethodsInfo? methods;

  /// Every email provider is at its daily limit: the email steps point to Google and passkeys instead.
  final bool emailQuotaExhausted;

  /// The optional picture question. Kept in memory only and never sent: only the avatar key it picks is saved.
  final AvatarChoice? avatarChoice;

  /// The catalogue key picked for [avatarChoice]; null for "Prefer not to say" (the letter avatar).
  final String? avatarKey;

  final OnboardingStep step;
  final ProfileDraft draft;
  final EligibilityView? result;
  final String? mainExam;
  final List<String> otherExams;
  final String email;
  final int resendAfterSeconds;
  final ConsentNoticeInfo? notice;

  /// Purpose wire value → ticked. Starts EMPTY: nothing is pre-ticked (§17.1 step 8).
  final Map<String, bool> consents;

  /// "I already have an account": email + code only.
  final bool signInOnly;
  final bool busy;

  /// Aged 13 to 17: a guardian must approve before an account exists (plan v2 Phase 7).
  final bool isMinor;
  final String guardianEmail;

  /// Kept in memory only, while the guardian decides.
  final GuardianPairing? guardianPairing;

  /// Simple-English message to show on the current step.
  final String? error;

  bool get requiredConsentsGiven =>
      notice != null &&
      notice!.purposes
          .where((p) => p.required)
          .every((p) => consents[p.purpose] == true);

  OnboardingState copyWith({
    OnboardingStep? step,
    ProfileDraft? draft,
    EligibilityView? result,
    String? mainExam,
    List<String>? otherExams,
    String? email,
    int? resendAfterSeconds,
    ConsentNoticeInfo? notice,
    Map<String, bool>? consents,
    bool? signInOnly,
    bool? busy,
    String? error,
    bool clearError = false,
    bool clearMainExam = false,
    bool? isMinor,
    String? guardianEmail,
    GuardianPairing? guardianPairing,
    bool clearPairing = false,
    SignInMethodsInfo? methods,
    bool? emailQuotaExhausted,
    AvatarChoice? avatarChoice,
    String? avatarKey,
    bool clearAvatarKey = false,
  }) => OnboardingState(
    avatarChoice: avatarChoice ?? this.avatarChoice,
    avatarKey: clearAvatarKey ? null : (avatarKey ?? this.avatarKey),
    methods: methods ?? this.methods,
    emailQuotaExhausted: emailQuotaExhausted ?? this.emailQuotaExhausted,
    step: step ?? this.step,
    draft: draft ?? this.draft,
    result: result ?? this.result,
    mainExam: clearMainExam ? null : (mainExam ?? this.mainExam),
    otherExams: otherExams ?? this.otherExams,
    email: email ?? this.email,
    resendAfterSeconds: resendAfterSeconds ?? this.resendAfterSeconds,
    notice: notice ?? this.notice,
    consents: consents ?? this.consents,
    signInOnly: signInOnly ?? this.signInOnly,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
    isMinor: isMinor ?? this.isMinor,
    guardianEmail: guardianEmail ?? this.guardianEmail,
    guardianPairing: clearPairing
        ? null
        : (guardianPairing ?? this.guardianPairing),
  );
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => ApiOnboardingRepository(
    ref.watch(hmApiProvider),
    ref.watch(deviceIdStoreProvider),
  ),
);

/// Drives onboarding. Holds every answer in memory only; nothing is stored or sent before the age check
/// passes, and the profile is saved only after sign-in and consent.
class OnboardingController extends Notifier<OnboardingState> {
  OnboardingRepository get _repo => ref.read(onboardingRepositoryProvider);
  SignInPlatform get _platform => ref.read(signInPlatformProvider);
  GuardianRepository get _guardian => ref.read(guardianRepositoryProvider);

  @override
  OnboardingState build() => const OnboardingState();

  /// Step 1. Under 18: the draft is wiped and the 18+ screen is shown.
  void submitDateOfBirth(DateTime dateOfBirth) {
    _generation++;
    final now = ref.read(clockProvider)();
    if (!AgeGate.isAdult(dateOfBirth, now)) {
      if (AgeGate.isMinor(dateOfBirth, now)) {
        // 13 to 17: nothing is sent yet. The next step asks for a guardian's email.
        state = OnboardingState(
          step: OnboardingStep.guardianEmail,
          isMinor: true,
          draft: state.draft.copyWith(dateOfBirth: dateOfBirth),
        );
        return;
      }
      state = const OnboardingState(step: OnboardingStep.under18);
      return;
    }
    // Plan v2: choose the exam first (any exam), then only the questions that exam needs.
    state = state.copyWith(
      step: OnboardingStep.pickExams,
      draft: state.draft.copyWith(dateOfBirth: dateOfBirth),
      clearError: true,
    );
  }

  /// Bumped on Back, restart and any jump to another step. A network call remembers the number it started with and
  /// drops its result when the number changed, so a late answer cannot overwrite the step the learner is on now.
  int _generation = 0;

  bool _isStale(int started) => started != _generation;

  void restart() {
    _generation++;
    state = const OnboardingState();
  }

  /// Every network step gives up after this long, so a stalled request ends in a message, never a frozen spinner.
  /// Longer than hm_core's own 25 s per request, so a slow network surfaces as the network error first.
  static const requestTimeout = Duration(seconds: 40);

  /// One sign-in action can chain several requests (verify the code, then fetch the consent notice).
  static const attemptTimeout = Duration(seconds: 90);

  Future<T> _limit<T>(Future<T> call) => call.timeout(requestTimeout);

  static final _guardianEmailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// A minor asks a guardian to approve. The server emails them a one-time code and stores no account.
  Future<void> submitGuardianEmail(String email) async {
    final trimmed = email.trim();
    final dob = state.draft.dateOfBirth;
    if (dob == null || state.busy) return;
    if (!_guardianEmailPattern.hasMatch(trimmed)) {
      state = state.copyWith(error: 'Please enter a valid email address.');
      return;
    }
    final started = ++_generation;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final r = await _limit(_guardian.createRequest(dob, trimmed));
      if (_isStale(started)) return;
      state = state.copyWith(
        step: OnboardingStep.guardianWait,
        guardianEmail: trimmed,
        guardianPairing: r.pairing,
        busy: false,
      );
    } on HmApiException catch (e) {
      if (_isStale(started)) return;
      if (e.code == 'UNDER_13') {
        state = const OnboardingState(step: OnboardingStep.under18);
        return;
      }
      state = state.copyWith(busy: false, error: e.message);
    } on Object catch (e, st) {
      if (_isStale(started)) return;
      state = state.copyWith(busy: false, error: _messageFor(e, st));
    }
  }

  /// Polled while waiting. Approved: pick exams, then sign in with your own email.
  Future<void> checkGuardianApproval() async {
    final pairing = state.guardianPairing;
    if (pairing == null || state.step != OnboardingStep.guardianWait) return;
    final started = _generation;
    try {
      final status = await _limit(_guardian.requestStatus(pairing));
      if (_isStale(started) || state.step != OnboardingStep.guardianWait) {
        return;
      }
      if (status == 'approved') {
        state = state.copyWith(
          step: OnboardingStep.pickExams,
          clearError: true,
        );
      } else if (status == 'expired') {
        state = state.copyWith(
          step: OnboardingStep.guardianEmail,
          clearPairing: true,
          error: 'That request expired. Please send a new email.',
        );
      }
    } on Object {
      // Try again on the next check; a missed poll changes nothing.
    }
  }

  void startSignIn() {
    _generation++;
    state = OnboardingState(
      step: OnboardingStep.signIn,
      signInOnly: true,
      methods: state.methods,
    );
    loadSignInMethods();
  }

  /// "Sign in with an email code instead": accounts made before passwords existed.
  void useEmailCode() {
    _generation++;
    state = state.copyWith(step: OnboardingStep.email, clearError: true);
  }

  void back() {
    final s = state.step;
    if (s == OnboardingStep.under18) {
      restart();
      return;
    }
    final previous = switch (s) {
      OnboardingStep.guardianEmail => OnboardingStep.dob,
      OnboardingStep.guardianWait => OnboardingStep.guardianEmail,
      // After a guardian approves there is no way back: the approval is already used up by this device.
      OnboardingStep.pickExams when state.isMinor => OnboardingStep.pickExams,
      OnboardingStep.pickExams => OnboardingStep.dob,
      OnboardingStep.answers => OnboardingStep.pickExams,
      OnboardingStep.result => OnboardingStep.answers,
      OnboardingStep.mapPreview => OnboardingStep.result,
      OnboardingStep.email =>
        state.signInOnly ? OnboardingStep.signIn : OnboardingStep.mapPreview,
      OnboardingStep.code => OnboardingStep.email,
      OnboardingStep.signIn => OnboardingStep.dob,
      OnboardingStep.resetPassword => OnboardingStep.signIn,
      _ => s,
    };
    if (previous == OnboardingStep.dob && state.signInOnly) {
      restart();
      return;
    }
    // Anything still in flight belongs to the step being left: forget it and free the buttons.
    _generation++;
    state = state.copyWith(step: previous, busy: false, clearError: true);
  }

  // ---------------------------------------------------------------- step 2

  void setQualification(QualificationChoice q) =>
      state = state.copyWith(draft: state.draft.copyWith(qualification: q));

  void setDegreeSubject(String subject) => state = state.copyWith(
    draft: state.draft.copyWith(degreeSubject: subject),
  );

  void setCommunity(CommunityChoice c) => state = state.copyWith(
    draft: state.draft.copyWith(community: c, communitySkipped: false),
  );

  /// "Prefer not to say": the general age limits are used.
  void skipCommunity() => state = state.copyWith(
    draft: state.draft.copyWith(clearCommunity: true, communitySkipped: true),
  );

  void setPstm(bool pstm) =>
      state = state.copyWith(draft: state.draft.copyWith(pstm: pstm));

  /// The picture is a nice-to-have: a failure here never blocks sign-up, and Profile can change it later.
  Future<void> _saveAvatar() async {
    final key = state.avatarKey;
    if (key == null) return;
    try {
      await _limit(_repo.saveAvatar(key));
    } on Object {
      // Ignored on purpose; see above.
    }
  }

  /// The optional picture question: picks a default avatar from the chosen group, or none.
  void setAvatarChoice(AvatarChoice choice) {
    final key = choice.defaultAvatarKey(_avatarSeed);
    state = key == null
        ? state.copyWith(avatarChoice: choice, clearAvatarKey: true)
        : state.copyWith(avatarChoice: choice, avatarKey: key);
  }

  final String _avatarSeed = DateTime.now().microsecondsSinceEpoch.toString();

  void toggleSpecialCategory(SpecialCategoryChoice c) {
    final next = {...state.draft.specialCategories};
    next.contains(c) ? next.remove(c) : next.add(c);
    state = state.copyWith(
      draft: state.draft.copyWith(specialCategories: next),
    );
  }

  /// Step 3: ask the server. `UNDER_18` from the server shows the same 18+ screen.
  Future<void> checkEligibility() async {
    if (!state.draft.isComplete || state.busy) return;
    final started = ++_generation;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final result = await _limit(
        _repo.checkEligibility(
          state.draft,
          examCodes: [?state.mainExam, ...state.otherExams],
        ),
      );
      if (_isStale(started)) return;
      // Plan v2: the exams are already chosen; the result only informs (age limits, relaxations) about them.
      state = state.copyWith(
        step: OnboardingStep.result,
        result: result,
        busy: false,
      );
    } on HmApiException catch (e) {
      if (_isStale(started)) return;
      if (e.code == 'UNDER_18') {
        state = const OnboardingState(step: OnboardingStep.under18);
        return;
      }
      // Offline or a server fault: the result never blocks studying. The empty result says the check could not
      // run, offers Change answers, and Continue goes on.
      state = state.copyWith(
        step: OnboardingStep.result,
        result: const EligibilityView(
          eligibleCount: 0,
          eligible: [],
          disclaimer: officialConfirmLine,
        ),
        busy: false,
      );
    } on Object catch (e, st) {
      if (_isStale(started)) return;
      if (e is! TimeoutException) {
        ErrorReporting.report(e, st, source: 'onboarding');
      }
      // Timeout or any other fault: the result never blocks studying, so the spinner always ends.
      state = state.copyWith(
        step: OnboardingStep.result,
        result: const EligibilityView(
          eligibleCount: 0,
          eligible: [],
          disclaimer: officialConfirmLine,
        ),
        busy: false,
      );
    }
  }

  // ---------------------------------------------------------------- step 4

  /// From the eligibility result: on to the map preview.
  void continueToPickExams() => continueToMapPreview();

  /// After the exam picker: the answers step asks only what these exams need.
  void continueToAnswers() {
    if (state.mainExam == null) return;
    final codes = [state.mainExam!, ...state.otherExams];
    final tn = codes.any(isTamilNaduExam);
    final d = state.draft;
    // A Tamil Nadu-only community (BCM, MBC/DNC, SCA) has no button on the central list: ask again.
    final keep = tn || CommunityChoice.central.any((c) => c.$1 == d.community);
    state = state.copyWith(
      step: OnboardingStep.answers,
      draft: d.copyWith(askTn: tn, clearCommunity: !keep),
      clearError: true,
    );
  }

  /// Last answers screen: check the picked exams (age limits, qualification), then the result.
  Future<void> finishAnswers() async {
    if (!state.draft.isComplete) return;
    return checkEligibility();
  }

  void chooseMainExam(String code) => state = state.copyWith(
    mainExam: code,
    otherExams: state.otherExams.where((c) => c != code).toList(),
  );

  /// Removes the only chosen exam.
  void clearMainExam() =>
      state = state.copyWith(clearMainExam: true, otherExams: const []);

  /// Up to 2 more exams besides the main one.
  void toggleOtherExam(String code) {
    if (code == state.mainExam) return;
    final others = [...state.otherExams];
    if (others.contains(code)) {
      others.remove(code);
    } else if (others.length < OnboardingState.maxOtherExams) {
      others.add(code);
    }
    state = state.copyWith(otherExams: others);
  }

  // ---------------------------------------------------------------- step 5

  void continueToMapPreview() {
    if (state.mainExam == null) return;
    state = state.copyWith(step: OnboardingStep.mapPreview);
  }

  void continueToSave() {
    _generation++;
    state = state.copyWith(step: OnboardingStep.email, clearError: true);
    loadSignInMethods();
  }

  /// Asks the server which passwordless options it offers. A failure keeps them hidden; email still works.
  Future<void> loadSignInMethods() async {
    if (state.methods != null) return;
    try {
      final m = await _limit(_repo.signInMethods());
      state = state.copyWith(methods: m);
    } on Object {
      // Offline or an older server: email and password still work.
    }
  }

  static const _offline =
      'Could not reach HeyMey. Check your internet and try again.';
  static const _unexpected =
      'Something went wrong on our side. Please try again in a moment.';

  /// Only a real network problem (hm_core already turns those into [HmApiException.network]) or a timeout says
  /// "offline". Anything else is a bug on our side: say so, and send it to [ErrorReporting] so it is not silent.
  static String _messageFor(Object error, StackTrace stack) {
    if (error is TimeoutException) return _offline;
    ErrorReporting.report(error, stack, source: 'onboarding');
    return _unexpected;
  }

  /// Runs one sign-in action: busy while it runs, the server's plain message if it fails.
  Future<void> _attempt(Future<void> Function() body) async {
    if (state.busy) return;
    final started = _generation;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await body().timeout(attemptTimeout);
    } on HmApiException catch (e) {
      if (_isStale(started)) return;
      state = state.copyWith(
        busy: false,
        error: e.message,
        emailQuotaExhausted: e.code == 'EMAIL_QUOTA_EXHAUSTED' ? true : null,
      );
    } on SignInPlatformException catch (e) {
      if (_isStale(started)) return;
      state = state.copyWith(busy: false, error: e.message);
    } on Object catch (e, st) {
      if (_isStale(started)) return;
      state = state.copyWith(busy: false, error: _messageFor(e, st));
    }
  }

  /// After any sign-in: a password first if the account has none, then consent for a new account.
  Future<void> _afterSignIn(SignInResult r) async {
    final started = _generation;
    if (r.needsPassword) {
      state = state.copyWith(step: OnboardingStep.createPassword, busy: false);
    } else if (!state.signInOnly || r.isNewUser) {
      await _toConsent(started);
    } else {
      state = state.copyWith(step: OnboardingStep.done, busy: false);
    }
  }

  bool _validEmail(String email) {
    if (_email.hasMatch(email)) return true;
    state = state.copyWith(error: 'Please enter a valid email address.');
    return false;
  }

  static const minPasswordLength = 8;

  bool _validNewPassword(String password, String confirm) {
    final error = password.length < minPasswordLength
        ? 'Use at least $minPasswordLength characters. A short sentence works well.'
        : password != confirm
        ? 'The two passwords do not match.'
        : null;
    if (error != null) state = state.copyWith(error: error);
    return error == null;
  }

  Future<void> signInWithPassword(String email, String password) async {
    final trimmed = email.trim();
    if (!_validEmail(trimmed)) return;
    if (password.isEmpty) {
      state = state.copyWith(error: 'Please enter your password.');
      return;
    }
    state = state.copyWith(email: trimmed);
    final started = _generation;
    await _attempt(() async {
      final result = await _repo.loginWithPassword(trimmed, password);
      if (_isStale(started)) return;
      await _afterSignIn(result);
    });
  }

  /// The first password. Then consent (sign-up) or straight in (sign-in).
  Future<void> createPassword(String password, String confirm) async {
    if (!_validNewPassword(password, confirm)) return;
    final started = _generation;
    await _attempt(() async {
      try {
        await _repo.setPassword(password);
      } on HmApiException catch (e) {
        // Set from another device a moment ago: nothing to do here.
        if (e.code != 'PASSWORD_ALREADY_SET') rethrow;
      }
      if (_isStale(started)) return;
      await _afterSignIn((isNewUser: !state.signInOnly, needsPassword: false));
    });
  }

  /// Forgot password: emails a reset code (only if the account exists; the answer is the same).
  Future<void> forgotPassword(String email) async {
    final trimmed = email.trim();
    if (!_validEmail(trimmed)) return;
    state = state.copyWith(email: trimmed);
    final started = _generation;
    await _attempt(() async {
      final seconds = await _repo.requestPasswordReset(trimmed);
      if (_isStale(started)) return;
      state = state.copyWith(
        step: OnboardingStep.resetPassword,
        resendAfterSeconds: seconds,
        busy: false,
      );
    });
  }

  Future<void> resendResetCode() {
    final started = _generation;
    return _attempt(() async {
      await _repo.requestPasswordReset(state.email);
      if (_isStale(started)) return;
      state = state.copyWith(busy: false);
    });
  }

  Future<void> resetPassword(
    String code,
    String password,
    String confirm,
  ) async {
    final digits = code.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 6) {
      state = state.copyWith(error: 'Enter the 6-digit code from the email.');
      return;
    }
    if (!_validNewPassword(password, confirm)) return;
    final started = _generation;
    await _attempt(() async {
      final result = await _repo.resetPassword(state.email, digits, password);
      if (_isStale(started)) return;
      await _afterSignIn(result);
    });
  }

  Future<void> signInWithGoogle() {
    final started = _generation;
    return _attempt(() async {
      final token = await _platform.googleIdToken();
      if (_isStale(started)) return;
      if (token == null) {
        state = state.copyWith(busy: false); // the learner closed the sheet
        return;
      }
      final result = await _repo.signInWithGoogle(token);
      if (_isStale(started)) return;
      await _afterSignIn(result);
    });
  }

  Future<void> signInWithPasskey() {
    final started = _generation;
    return _attempt(() async {
      final result = await _repo.signInWithPasskey(_platform.getPasskey);
      if (_isStale(started)) return;
      if (result == null) {
        state = state.copyWith(busy: false);
        return;
      }
      await _afterSignIn(result);
    });
  }

  // ---------------------------------------------------------------- step 7

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  Future<void> requestCode(String email) async {
    if (state.busy) return;
    final trimmed = email.trim();
    if (!_email.hasMatch(trimmed)) {
      state = state.copyWith(error: 'Please enter a valid email address.');
      return;
    }
    final started = _generation;
    state = state.copyWith(email: trimmed, busy: true, clearError: true);
    try {
      final seconds = await _limit(_repo.requestCode(trimmed));
      if (_isStale(started)) return;
      state = state.copyWith(
        step: OnboardingStep.code,
        resendAfterSeconds: seconds,
        busy: false,
      );
    } on HmApiException catch (e) {
      if (_isStale(started)) return;
      state = state.copyWith(
        busy: false,
        error: e.message,
        emailQuotaExhausted: e.code == 'EMAIL_QUOTA_EXHAUSTED' ? true : null,
      );
    } on Object catch (e, st) {
      if (_isStale(started)) return;
      state = state.copyWith(busy: false, error: _messageFor(e, st));
    }
  }

  var _resending = false;

  Future<void> resendCode() async {
    if (_resending || state.busy) return;
    _resending = true;
    final started = _generation;
    try {
      await _limit(_repo.requestCode(state.email));
      if (_isStale(started)) return;
      state = state.copyWith(clearError: true);
    } on HmApiException catch (e) {
      if (_isStale(started)) return;
      state = state.copyWith(error: e.message);
    } on Object catch (e, st) {
      if (_isStale(started)) return;
      state = state.copyWith(error: _messageFor(e, st));
    } finally {
      _resending = false;
    }
  }

  Future<void> verifyCode(String code) async {
    if (state.busy) return;
    final started = _generation;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final pairing = state.guardianPairing;
      if (pairing != null && !state.signInOnly) {
        await _limit(_guardian.verifyChildCode(state.email, code, pairing));
        if (_isStale(started)) return;
        // An approved under-18's account is always new, so it has no password yet.
        await _afterSignIn((isNewUser: true, needsPassword: true));
        return;
      }
      final result = await _limit(_repo.verifyCode(state.email, code));
      if (_isStale(started)) return;
      await _afterSignIn(result);
    } on HmApiException catch (e) {
      if (_isStale(started)) return;
      state = state.copyWith(busy: false, error: e.message);
    } on Object catch (e, st) {
      if (_isStale(started)) return;
      state = state.copyWith(busy: false, error: _messageFor(e, st));
    }
  }

  /// "Try it now" (guest mode): only reachable after the 18+ check passed. No email; the answers are
  /// saved to the guest account after consent, and "Save your progress" in Profile keeps them.
  Future<void> tryAsGuest() async {
    // Guests are 18+ only: a minor needs a guardian's approval first.
    if (state.busy ||
        state.signInOnly ||
        state.isMinor ||
        state.draft.dateOfBirth == null) {
      return;
    }
    final started = _generation;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await _limit(_repo.startGuest());
      if (_isStale(started)) return;
      isGuest = true;
      await _toConsent(started);
    } on HmApiException catch (e) {
      if (_isStale(started)) return;
      state = state.copyWith(busy: false, error: e.message);
    } on Object catch (e, st) {
      if (_isStale(started)) return;
      state = state.copyWith(busy: false, error: _messageFor(e, st));
    }
  }

  Future<void> _toConsent(int started) async {
    final notice = await _limit(_repo.consentNotice());
    if (_isStale(started)) return;
    state = state.copyWith(
      step: OnboardingStep.consent,
      notice: notice,
      consents: const {},
      busy: false,
    );
  }

  // ---------------------------------------------------------------- step 8

  void setConsent(String purpose, bool granted) =>
      state = state.copyWith(consents: {...state.consents, purpose: granted});

  /// Records consent (every purpose: ticked = true, untouched = false), then saves answers and exams.
  /// True only after this phone created the account (consent was just recorded). Signing in to an existing
  /// account never sets it, so those learners are not sent to plan setup again.
  bool newAccount = false;

  /// True when this run went through "Try it now" (no email), so an invite code cannot be claimed yet.
  bool isGuest = false;

  /// The free plan follows one exam, so a new learner who picked more than one would be stopped at the last step
  /// with LIMIT_REACHED. Keep the main exam and let sign-up finish; the others can be added with Pro.
  Future<void> _saveExamsWithinPlan(String main) async {
    try {
      await _repo.saveExams(main, state.otherExams);
    } on HmApiException catch (e) {
      if (e.code != 'LIMIT_REACHED' || state.otherExams.isEmpty) rethrow;
      await _repo.saveExams(main, const []);
    }
  }

  Future<void> acceptConsents() async {
    final notice = state.notice;
    if (notice == null || !state.requiredConsentsGiven || state.busy) return;
    state = state.copyWith(busy: true, clearError: true);
    try {
      await _limit(
        _repo.recordConsents(notice.version, {
          for (final p in notice.purposes)
            p.purpose: state.consents[p.purpose] == true,
        }),
      );
      // Signing in (not up) with a new Google or passkey account has no answers yet: the app asks for the date
      // of birth later (PROFILE_REQUIRED) and the exam in the shell.
      // The exam goes first: if the app closes or the profile save fails, the learner still has their exam.
      final main = state.mainExam;
      if (main != null) await _limit(_saveExamsWithinPlan(main));
      if (state.draft.dateOfBirth != null) {
        await _limit(_repo.saveProfile(state.draft));
      }
      await _saveAvatar();
      newAccount = true;
      state = state.copyWith(step: OnboardingStep.done, busy: false);
    } on HmApiException catch (e) {
      state = state.copyWith(busy: false, error: e.message);
    } on Object catch (e, st) {
      state = state.copyWith(busy: false, error: _messageFor(e, st));
    }
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

/// Tamil Nadu exams use Tamil Nadu community names and ask about Tamil medium (PSTM).
bool isTamilNaduExam(String code) =>
    code.startsWith('tnpsc') || code.startsWith('tn-');
