import 'package:flutter/foundation.dart';
import 'package:hm_core/hm_core.dart';

import '../../eligibility/domain/eligibility_view.dart';
import '../domain/profile_draft.dart';

/// What a sign-in returned: a brand-new account, and whether it still needs a password.
typedef SignInResult = ({bool isNewUser, bool needsPassword});

/// Which sign-in options the server has set up.
typedef SignInMethodsInfo = ({bool google, bool passkey});

/// Everything onboarding needs from the server (§17.1, §38).
abstract interface class OnboardingRepository {
  /// `POST /v1/eligibility/check`: a pure computation, nothing stored.
  /// [examCodes]: the learner's picked exams; only these are checked.
  Future<EligibilityView> checkEligibility(
    ProfileDraft draft, {
    List<String> examCodes = const [],
  });

  /// Sends the 6-digit sign-up code; returns seconds until resend unlocks. No email is sent when the address
  /// already has a password (the answer is the same).
  Future<int> requestCode(String email);

  /// Signs in with the sign-up code (tokens stored).
  Future<SignInResult> verifyCode(String email, String code);

  Future<SignInMethodsInfo> signInMethods();

  /// Email + password (tokens stored).
  Future<SignInResult> loginWithPassword(String email, String password);

  /// The first password, right after the first email code.
  Future<void> setPassword(String password);

  /// Forgot password: emails a reset code; returns seconds until resend unlocks.
  Future<int> requestPasswordReset(String email);

  /// The reset code and the new password; signs in here and out everywhere else.
  Future<SignInResult> resetPassword(
    String email,
    String code,
    String password,
  );

  /// Continue with Google with an ID token from the platform sheet.
  Future<SignInResult> signInWithGoogle(String idToken);

  /// Passkey sign-in: [sign] turns the server's request options into the platform's assertion (null = cancelled).
  /// Returns null when the learner cancelled.
  Future<SignInResult?> signInWithPasskey(
    Future<Map<String, dynamic>?> Function(Map<String, dynamic> options) sign,
  );

  /// "Try it now": starts a guest session (no email; tokens stored). Only after the 18+ check.
  Future<void> startGuest();

  Future<ConsentNoticeInfo> consentNotice();

  /// [choices]: purpose wire value → granted.
  Future<void> recordConsents(String noticeVersion, Map<String, bool> choices);

  Future<void> saveProfile(ProfileDraft draft);

  Future<void> saveExams(String mainExamCode, List<String> otherExamCodes);

  /// `PATCH /v1/me` with only the avatar key chosen in onboarding.
  Future<void> saveAvatar(String avatarKey);
}

class ApiOnboardingRepository implements OnboardingRepository {
  ApiOnboardingRepository(this._api, this._deviceIds);

  final HmApi _api;
  final DeviceIdStore _deviceIds;

  @override
  Future<EligibilityView> checkEligibility(
    ProfileDraft draft, {
    List<String> examCodes = const [],
  }) async => eligibilityFromJson(
    await _api.checkEligibility(draft.toInput(), examCodes: examCodes),
  );

  @override
  Future<int> requestCode(String email) =>
      _api.requestOtp(email, client: ClientKind.app);

  static ClientPlatform get _platform => kIsWeb
      ? ClientPlatform.web
      : defaultTargetPlatform == TargetPlatform.iOS
      ? ClientPlatform.ios
      : ClientPlatform.android;

  static SignInResult _result(OtpSessionOutcome o) =>
      (isNewUser: o.isNewUser, needsPassword: o.needsPassword);

  @override
  Future<SignInMethodsInfo> signInMethods() async {
    final m = await _api.signInMethods();
    return (google: m.google, passkey: m.passkey);
  }

  @override
  Future<SignInResult> loginWithPassword(String email, String password) async =>
      _result(
        await _api.loginWithPassword(
          email: email,
          password: password,
          deviceId: await _deviceIds.deviceId(),
          platform: _platform,
        ),
      );

  @override
  Future<void> setPassword(String password) => _api.setPassword(password);

  @override
  Future<int> requestPasswordReset(String email) =>
      _api.requestOtp(email, purpose: OtpPurpose.passwordReset);

  @override
  Future<SignInResult> resetPassword(
    String email,
    String code,
    String password,
  ) async => _result(
    await _api.resetPassword(
      email: email,
      code: code,
      password: password,
      deviceId: await _deviceIds.deviceId(),
      platform: _platform,
    ),
  );

  @override
  Future<SignInResult> signInWithGoogle(String idToken) async => _result(
    await _api.signInWithGoogle(
      idToken: idToken,
      deviceId: await _deviceIds.deviceId(),
      platform: _platform,
    ),
  );

  @override
  Future<SignInResult?> signInWithPasskey(
    Future<Map<String, dynamic>?> Function(Map<String, dynamic> options) sign,
  ) async {
    final ceremony = await _api.passkeyLoginOptions();
    final credential = await sign(ceremony.options);
    if (credential == null) return null;
    return _result(
      await _api.passkeyLogin(
        ceremonyId: ceremony.ceremonyId,
        credential: credential,
        deviceId: await _deviceIds.deviceId(),
        platform: _platform,
      ),
    );
  }

  @override
  Future<SignInResult> verifyCode(String email, String code) async {
    final outcome = await _api.verifyOtp(
      email: email,
      code: code,
      deviceId: await _deviceIds.deviceId(),
      platform: _platform,
    );
    return switch (outcome) {
      OtpSessionOutcome() => _result(outcome),
      // The app client never gets a Desk challenge; treat it as a failure.
      OtpDeskChallengeOutcome() => throw const HmApiException(
        HmApiException.unknownError,
        HmApiException.unknownMessage,
      ),
    };
  }

  @override
  Future<void> startGuest() async => _api.startGuestSession(
    deviceId: await _deviceIds.deviceId(),
    platform: kIsWeb
        ? ClientPlatform.web
        : defaultTargetPlatform == TargetPlatform.iOS
        ? ClientPlatform.ios
        : ClientPlatform.android,
  );

  @override
  Future<ConsentNoticeInfo> consentNotice() => _api.getConsentNotice();

  @override
  Future<void> recordConsents(
    String noticeVersion,
    Map<String, bool> choices,
  ) => _api.recordConsents(noticeVersion, choices);

  @override
  Future<void> saveProfile(ProfileDraft draft) =>
      _api.putProfile(draft.toInput());

  @override
  Future<void> saveExams(String mainExamCode, List<String> otherExamCodes) =>
      _api.putMyExams(mainExamCode, otherExamCodes);

  @override
  Future<void> saveAvatar(String avatarKey) =>
      _api.updateMe(avatarKey: avatarKey);
}

/// Maps contract `EligibilityResult` JSON; eligible exams sorted by `fitRank`. For exams the learner cannot write,
/// the reasons that stop them come first.
EligibilityView eligibilityFromJson(Map<String, dynamic> json) {
  const blocking = {
    'AGE_TOO_LOW',
    'AGE_TOO_HIGH',
    'QUALIFICATION_TOO_LOW',
    'DEGREE_SUBJECT_REQUIRED',
  };
  ExamFit fit(Map<String, dynamic> e, {required bool eligible}) {
    final reasons = [
      for (final r in asJsonList(e['reasons']))
        if (r['text'] is String) r,
    ];
    if (!eligible) {
      reasons.sort(
        (a, b) =>
            (blocking.contains(a['code']) ? 0 : 1) -
            (blocking.contains(b['code']) ? 0 : 1),
      );
    }
    return ExamFit(
      code: '${e['examCode']}',
      name: '${e['examName']}',
      conductingBody: '${e['conductingBody']}',
      fitRank: e['fitRank'] as int? ?? 999,
      officialUrl: '${e['officialNotificationUrl']}',
      reasons: [for (final r in reasons) r['text'] as String],
      eligible: eligible,
    );
  }

  final eligible = [
    for (final e in asJsonList(json['eligible']))
      if (e['eligible'] != false) fit(e, eligible: true),
  ]..sort((a, b) => a.fitRank.compareTo(b.fitRank));
  final notEligible = [
    for (final e in asJsonList(json['notEligible'])) fit(e, eligible: false),
  ]..sort((a, b) => a.fitRank.compareTo(b.fitRank));
  return EligibilityView(
    eligibleCount: json['eligibleCount'] as int? ?? eligible.length,
    eligible: eligible,
    notEligible: notEligible,
    unchecked: [
      for (final u in asJsonList(json['unchecked']))
        UncheckedExam(
          code: '${u['examCode']}',
          name: '${u['examName']}',
          conductingBody: '${u['conductingBody'] ?? ''}',
          officialUrl: '${u['officialUrl'] ?? ''}',
        ),
    ],
    disclaimer: json['disclaimer'] as String? ?? officialConfirmLine,
  );
}
