import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

/// The request id and secret a minor's device keeps while the guardian decides (plan v2 Phase 7).
/// Held in memory only; if the app closes, the young person asks again.
@immutable
class GuardianPairing {
  const GuardianPairing({required this.requestId, required this.secret});
  final String requestId;
  final String secret;
}

@immutable
class GuardianRequestResult {
  const GuardianRequestResult({
    required this.pairing,
    required this.resendAfterSeconds,
  });
  final GuardianPairing pairing;
  final int resendAfterSeconds;
}

/// Contract `GuardianNotice`.
@immutable
class GuardianNoticeInfo {
  const GuardianNoticeInfo({
    required this.version,
    required this.title,
    required this.sections,
    required this.neverDoes,
  });

  final String version;
  final String title;
  final List<({String heading, String body})> sections;
  final List<String> neverDoes;

  factory GuardianNoticeInfo.fromJson(Map<String, dynamic> j) =>
      GuardianNoticeInfo(
        version: '${j['version']}',
        title: '${j['title']}',
        sections: [
          for (final s in asJsonList(j['sections']))
            (heading: '${s['heading']}', body: '${s['body']}'),
        ],
        neverDoes: [for (final s in (j['neverDoes'] as List? ?? [])) '$s'],
      );
}

/// Contract `GuardianChild`. [status]: active, paused, adult or ended.
@immutable
class GuardianChildInfo {
  const GuardianChildInfo({
    required this.childId,
    required this.displayName,
    required this.status,
    required this.adultOn,
  });

  final String childId;
  final String displayName;
  final String status;
  final String? adultOn;

  bool get paused => status == 'paused';

  /// A guardian can pause, resume or delete only while the child is under 18 and the link is live.
  bool get controllable => status == 'active' || status == 'paused';

  factory GuardianChildInfo.fromJson(Map<String, dynamic> j) =>
      GuardianChildInfo(
        childId: '${j['childId']}',
        displayName: '${j['displayName']}',
        status: '${j['status']}',
        adultOn: j['adultOn'] as String?,
      );
}

/// Contract `GuardianChildSummary`: progress only, never messages, posts or answers.
@immutable
class GuardianSummary {
  const GuardianSummary({
    required this.child,
    required this.minutesByDay,
    required this.lampsLit,
    required this.lampsTotal,
    required this.lastActiveAt,
  });

  final GuardianChildInfo child;
  final List<({String day, int minutes})> minutesByDay;
  final int lampsLit;
  final int lampsTotal;
  final DateTime? lastActiveAt;

  int get totalMinutes => minutesByDay.fold(0, (a, b) => a + b.minutes);

  factory GuardianSummary.fromJson(Map<String, dynamic> j) => GuardianSummary(
    child: GuardianChildInfo.fromJson(asJsonMap(j['child'])),
    minutesByDay: [
      for (final d in asJsonList(j['studyMinutesLast7Days']))
        (day: '${d['day']}', minutes: (d['minutes'] as num?)?.toInt() ?? 0),
    ],
    lampsLit: (j['lampsLit'] as num?)?.toInt() ?? 0,
    lampsTotal: (j['lampsTotal'] as num?)?.toInt() ?? 0,
    lastActiveAt: j['lastActiveAt'] is String
        ? DateTime.tryParse(j['lastActiveAt'] as String)
        : null,
  );
}

/// Everything the guardian flows need from the server (plan v2 Phase 7).
abstract interface class GuardianRepository {
  /// A 13 to 17 year old asks a guardian to approve. Nothing but a hashed email is stored until approval.
  Future<GuardianRequestResult> createRequest(
    DateTime dateOfBirth,
    String guardianEmail,
  );

  /// `pending`, `approved` or `expired`.
  Future<String> requestStatus(GuardianPairing pairing);

  /// The young person signs in with their own email, using the approved pairing. True for a new account.
  Future<bool> verifyChildCode(
    String email,
    String code,
    GuardianPairing pairing,
  );

  Future<GuardianNoticeInfo> notice();
  Future<void> approve(String code, String noticeVersion);
  Future<void> decline(String code);
  Future<List<GuardianChildInfo>> children();
  Future<GuardianSummary> summary(String childId);
  Future<GuardianChildInfo> pause(String childId);
  Future<GuardianChildInfo> resume(String childId);

  /// Emails the guardian a code for a sensitive action (OTP purpose guardian_action).
  Future<void> requestActionCode(String guardianEmail);

  /// Withdraws consent and deletes the child's account. Returns the day erasure is scheduled.
  Future<DateTime> deleteChild(String childId, String code);
}

class ApiGuardianRepository implements GuardianRepository {
  ApiGuardianRepository(this._api, this._deviceIds);

  final HmApi _api;
  final DeviceIdStore _deviceIds;

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  Future<GuardianRequestResult> createRequest(
    DateTime dateOfBirth,
    String guardianEmail,
  ) async {
    final j = await _api.createGuardianRequest(
      dateOfBirth: _day(dateOfBirth),
      guardianEmail: guardianEmail,
    );
    return GuardianRequestResult(
      pairing: GuardianPairing(
        requestId: '${j['requestId']}',
        secret: '${j['pairingSecret']}',
      ),
      resendAfterSeconds: (j['resendAfterSeconds'] as num?)?.toInt() ?? 60,
    );
  }

  @override
  Future<String> requestStatus(GuardianPairing p) async =>
      '${(await _api.guardianRequestStatus(requestId: p.requestId, secret: p.secret))['status']}';

  @override
  Future<bool> verifyChildCode(
    String email,
    String code,
    GuardianPairing pairing,
  ) async {
    final outcome = await _api.verifyOtp(
      email: email,
      code: code,
      deviceId: await _deviceIds.deviceId(),
      platform: kIsWeb
          ? ClientPlatform.web
          : defaultTargetPlatform == TargetPlatform.iOS
          ? ClientPlatform.ios
          : ClientPlatform.android,
      guardianPairing: (requestId: pairing.requestId, secret: pairing.secret),
    );
    return switch (outcome) {
      OtpSessionOutcome(:final isNewUser) => isNewUser,
      OtpDeskChallengeOutcome() => throw const HmApiException(
        HmApiException.unknownError,
        HmApiException.unknownMessage,
      ),
    };
  }

  @override
  Future<GuardianNoticeInfo> notice() async =>
      GuardianNoticeInfo.fromJson(await _api.guardianNotice());

  @override
  Future<void> approve(String code, String noticeVersion) =>
      _api.approveGuardianRequest(code: code, noticeVersion: noticeVersion);

  @override
  Future<void> decline(String code) => _api.declineGuardianRequest(code);

  @override
  Future<List<GuardianChildInfo>> children() async => [
    for (final c in asJsonList((await _api.guardianChildren())['items']))
      GuardianChildInfo.fromJson(c),
  ];

  @override
  Future<GuardianSummary> summary(String childId) async =>
      GuardianSummary.fromJson(await _api.guardianChildSummary(childId));

  @override
  Future<GuardianChildInfo> pause(String childId) async =>
      GuardianChildInfo.fromJson(await _api.pauseGuardianChild(childId));

  @override
  Future<GuardianChildInfo> resume(String childId) async =>
      GuardianChildInfo.fromJson(await _api.resumeGuardianChild(childId));

  @override
  Future<void> requestActionCode(String guardianEmail) async {
    await _api.requestOtp(guardianEmail, purpose: OtpPurpose.guardianAction);
  }

  @override
  Future<DateTime> deleteChild(String childId, String code) =>
      _api.deleteGuardianChild(childId, code);
}

final guardianRepositoryProvider = Provider<GuardianRepository>(
  (ref) => ApiGuardianRepository(
    ref.watch(hmApiProvider),
    ref.watch(deviceIdStoreProvider),
  ),
);

/// The children this signed-in guardian has approved.
final guardianChildrenProvider =
    FutureProvider.autoDispose<List<GuardianChildInfo>>(
      (ref) => ref.watch(guardianRepositoryProvider).children(),
    );

final guardianSummaryProvider = FutureProvider.autoDispose
    .family<GuardianSummary, String>(
      (ref, childId) => ref.watch(guardianRepositoryProvider).summary(childId),
    );
