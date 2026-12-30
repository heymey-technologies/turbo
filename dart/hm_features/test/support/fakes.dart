import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

/// 20 Oct 2026, 10:00 IST.
final fixedNow = DateTime.utc(2026, 10, 20, 4, 30);

ExamFit exam(int rank, {String? code}) => ExamFit(
  code: code ?? 'exam-$rank',
  name: 'Exam number $rank',
  conductingBody: rank.isEven ? 'TNPSC' : 'SSC',
  fitRank: rank,
  officialUrl: 'https://example.gov.in/exam-$rank',
  reasons: rank == 1 ? const ['Age relaxation applied for BC.'] : const [],
);

EligibilityView eligibility({int count = 7}) => EligibilityView(
  eligibleCount: count,
  eligible: [for (var i = 1; i <= count; i++) exam(i)],
  disclaimer: officialConfirmLine,
);

/// The exam catalogue the picker shows (plan v2 Phase 3). Codes starting with `tnpsc` are Tamil Nadu exams.
const sampleTracks = [
  TrackView(
    code: 'tnpsc-group-4',
    name: 'TNPSC Group 4',
    conductingBody: 'TNPSC',
    category: TrackCategory.government,
    live: true,
    forMinors: false,
    level: 'state',
    minQualification: 'sslc',
  ),
  TrackView(
    code: 'tnpsc-group-2',
    name: 'TNPSC Group 2',
    conductingBody: 'TNPSC',
    category: TrackCategory.government,
    live: false,
    forMinors: false,
    level: 'state',
    minQualification: 'degree',
  ),
  TrackView(
    code: 'ssc-cgl',
    name: 'SSC CGL',
    conductingBody: 'SSC',
    category: TrackCategory.government,
    live: false,
    forMinors: false,
    level: 'central',
    minQualification: 'degree',
  ),
  TrackView(
    code: 'ibps-po',
    name: 'IBPS PO',
    conductingBody: 'IBPS',
    category: TrackCategory.government,
    live: false,
    forMinors: false,
    level: 'central',
    minQualification: 'degree',
  ),
  TrackView(
    code: 'neet-ug',
    name: 'NEET UG',
    conductingBody: 'NTA',
    category: TrackCategory.entrance,
    live: false,
    forMinors: true,
    level: 'central',
    minQualification: 'hsc',
  ),
  TrackView(
    code: 'ca-foundation',
    name: 'CA Foundation',
    conductingBody: 'ICAI',
    category: TrackCategory.professional,
    live: false,
    forMinors: false,
    level: 'central',
    minQualification: 'hsc',
  ),
];

class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({EligibilityView? result, this.eligibilityError})
    : result = result ?? eligibility();

  EligibilityView result;
  HmApiException? eligibilityError;
  HmApiException? verifyError;
  final calls = <String>[];
  ProfileDraft? checkedDraft;
  ProfileDraft? savedDraft;
  String? verifiedCode;
  Map<String, bool>? recordedConsents;
  String? recordedVersion;
  (String, List<String>)? savedExams;

  ConsentNoticeInfo notice = const ConsentNoticeInfo(
    version: 'v1',
    purposes: [
      ConsentPurposeInfo(
        purpose: 'core_service',
        required: true,
        title: 'Run my HeyMey account',
        description: 'Store my answers and progress so the app works.',
      ),
      ConsentPurposeInfo(
        purpose: 'offers_email',
        required: false,
        title: 'Email me about offers',
        description: 'At most one email a week.',
      ),
      ConsentPurposeInfo(
        purpose: 'product_research',
        required: false,
        title: 'Help improve HeyMey',
        description: 'Use my usage data, without my name, to improve the app.',
      ),
    ],
  );

  List<String> checkedExams = const [];

  @override
  Future<EligibilityView> checkEligibility(
    ProfileDraft draft, {
    List<String> examCodes = const [],
  }) async {
    calls.add('checkEligibility');
    checkedDraft = draft;
    checkedExams = examCodes;
    final e = eligibilityError;
    if (e != null) throw e;
    return result;
  }

  @override
  Future<int> requestCode(String email) async {
    calls.add('requestCode:$email');
    await requestCodeGate?.future;
    final e = requestCodeError;
    if (e != null) throw e;
    return 60;
  }

  @override
  Future<SignInResult> verifyCode(String email, String code) async {
    calls.add('verifyCode');
    verifiedCode = code;
    final e = verifyError;
    if (e != null) throw e;
    return (isNewUser: codeIsNewUser, needsPassword: codeNeedsPassword);
  }

  // r24 sign-in
  /// What the email-code sign-in answers for `needsPassword` (the server says true for a new account).
  bool codeNeedsPassword = false;
  bool codeIsNewUser = true;
  SignInResult passwordResult = (isNewUser: false, needsPassword: false);
  SignInResult googleResult = (isNewUser: false, needsPassword: false);
  HmApiException? signInError;
  HmApiException? requestCodeError;

  /// When set, requestCode waits for this to complete, so a test can hold a request in flight.
  Completer<void>? requestCodeGate;
  SignInMethodsInfo methods = (google: true, passkey: true);
  String? savedPassword;
  (String, String, String)? resetWith;

  void _fail() {
    final e = signInError;
    if (e != null) throw e;
  }

  @override
  Future<SignInMethodsInfo> signInMethods() async => methods;

  @override
  Future<SignInResult> loginWithPassword(String email, String password) async {
    calls.add('loginWithPassword:$email');
    _fail();
    return passwordResult;
  }

  @override
  Future<void> setPassword(String password) async {
    calls.add('setPassword');
    _fail();
    savedPassword = password;
  }

  @override
  Future<int> requestPasswordReset(String email) async {
    calls.add('requestPasswordReset:$email');
    return 60;
  }

  @override
  Future<SignInResult> resetPassword(
    String email,
    String code,
    String password,
  ) async {
    calls.add('resetPassword');
    _fail();
    resetWith = (email, code, password);
    return (isNewUser: false, needsPassword: false);
  }

  @override
  Future<SignInResult> signInWithGoogle(String idToken) async {
    calls.add('google:$idToken');
    _fail();
    return googleResult;
  }

  @override
  Future<SignInResult?> signInWithPasskey(
    Future<Map<String, dynamic>?> Function(Map<String, dynamic> options) sign,
  ) async {
    final credential = await sign({'challenge': 'c1'});
    if (credential == null) return null;
    calls.add('passkey:${credential['id']}');
    _fail();
    return (isNewUser: false, needsPassword: false);
  }

  @override
  Future<void> startGuest() async => calls.add('startGuest');

  @override
  Future<ConsentNoticeInfo> consentNotice() async {
    calls.add('consentNotice');
    return notice;
  }

  @override
  Future<void> recordConsents(
    String noticeVersion,
    Map<String, bool> choices,
  ) async {
    calls.add('recordConsents');
    recordedVersion = noticeVersion;
    recordedConsents = choices;
  }

  @override
  Future<void> saveProfile(ProfileDraft draft) async {
    calls.add('saveProfile');
    savedDraft = draft;
  }

  @override
  Future<void> saveExams(
    String mainExamCode,
    List<String> otherExamCodes,
  ) async {
    calls.add('saveExams');
    if (otherExamCodes.isNotEmpty && saveExamsLimitReached) {
      throw const HmApiException('LIMIT_REACHED', 'Free plan limit.');
    }
    savedExams = (mainExamCode, otherExamCodes);
  }

  /// Makes saveExams fail with LIMIT_REACHED when more than the main exam is sent (free plan).
  bool saveExamsLimitReached = false;

  String? savedAvatar;
  Object? saveAvatarError;

  @override
  Future<void> saveAvatar(String avatarKey) async {
    calls.add('saveAvatar');
    if (saveAvatarError case final e?) throw e;
    savedAvatar = avatarKey;
  }
}

const sampleMap = StudyMapView(
  examCode: 'tnpsc-group-4',
  totalTopics: 3,
  subjects: [
    SubjectView(
      code: 'polity',
      name: 'Indian Polity',
      order: 1,
      topics: [
        TopicView(id: 't-1', name: 'Constitution', order: 1, hasLesson: true),
        TopicView(id: 't-2', name: 'Parliament', order: 2, hasLesson: false),
      ],
    ),
    SubjectView(
      code: 'history',
      name: 'History of Tamil Nadu',
      order: 2,
      topics: [
        TopicView(id: 't-3', name: 'Sangam Age', order: 1, hasLesson: true),
      ],
    ),
  ],
);

final sampleLesson = LessonView(
  id: 'l-1',
  topicId: 't-1',
  title: 'The Constitution',
  blocks: parseMarkdown(
    '# What it is\nThe **Constitution** is the main law of India.\n\n- It came into force in 1950.\n- It has a Preamble.',
  ),
  readingMinutes: 4,
  textbookRefs: const [
    TextbookRefView(
      book: 'Social Science',
      classLevel: 10,
      chapter: '3',
      pages: '41-45',
    ),
  ],
  citation: 'Tamil Nadu State Board, Class 10 Social Science (2024).',
);

class FakeStudyRepository implements StudyRepository {
  String? main = 'tnpsc-group-4';

  @override
  List<String> pausedExamNames = const [];

  @override
  Future<String?> mainExamCode() async => main;

  @override
  Future<StudyMapView> studyMap(String examCode) async => sampleMap;

  @override
  Future<LessonView> lesson(String topicId) async => sampleLesson;
}

class FakeTts implements TtsPort {
  final spoken = <String>[];
  var stops = 0;
  void Function()? _done;

  @override
  set onDone(void Function()? callback) => _done = callback;

  void finish() => _done?.call();

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async => stops++;

  double speed = 1;

  @override
  Future<void> setSpeed(double factor) async => speed = factor;
}

class FakeLinks implements LinkOpener {
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

class FakeShare implements ShareService {
  final shared = <String>[];
  final files = <ShareFile>[];

  @override
  Future<void> shareText(String text) async => shared.add(text);

  @override
  Future<void> shareFiles(List<ShareFile> f, {String? subject}) async =>
      files.addAll(f);
}

class FakeProfileRepository implements ProfileRepository {
  MeInfo user = const MeInfo(
    id: 'u-1',
    email: 'priya@example.com',
    calmMode: false,
    roles: ['ASPIRANT'],
  );
  final calls = <String>[];

  @override
  Future<MeInfo> me() async => user;

  MeInfo _copy({
    String? avatarKey,
    bool? hideFromLeaderboards,
    bool? liteMode,
    bool clearLite = false,
  }) => MeInfo(
    id: user.id,
    email: user.email,
    isGuest: user.isGuest,
    calmMode: user.calmMode,
    roles: user.roles,
    nickname: user.nickname,
    avatarKey: avatarKey ?? user.avatarKey,
    hideFromLeaderboards: hideFromLeaderboards ?? user.hideFromLeaderboards,
    liteMode: clearLite ? null : (liteMode ?? user.liteMode),
    isMinor: user.isMinor,
    createdAt: user.createdAt,
  );

  @override
  Future<MeInfo> setAvatarKey(String key) async {
    calls.add('avatarKey:$key');
    return user = _copy(avatarKey: key);
  }

  @override
  Future<MeInfo> setHideFromLeaderboards(bool hide) async {
    calls.add('hideBoards:$hide');
    return user = _copy(hideFromLeaderboards: hide);
  }

  @override
  Future<MeInfo> setLiteMode(bool? on) async {
    calls.add('lite:$on');
    return user = _copy(liteMode: on, clearLite: on == null);
  }

  /// Set to make the next Calm Mode save fail.
  Object? failCalm;

  @override
  Future<MeInfo> setCalmMode(bool on) async {
    if (failCalm case final e?) throw e;
    calls.add('calm:$on');
    return user = MeInfo(
      id: user.id,
      email: user.email,
      calmMode: on,
      roles: user.roles,
    );
  }

  @override
  Future<MeInfo> setNickname(String name) async {
    calls.add('nick:$name');
    return user = MeInfo(
      id: user.id,
      email: user.email,
      calmMode: user.calmMode,
      roles: user.roles,
      isGuest: user.isGuest,
      nickname: name,
    );
  }

  @override
  Future<void> logout() async => calls.add('logout');

  @override
  Future<void> logoutAll() async => calls.add('logoutAll');

  ConsentNoticeInfo notice = FakeOnboardingRepository().notice;
  Map<String, bool> consents = {
    'core_service': true,
    'offers_email': false,
    'product_research': true,
  };
  (String, Map<String, bool>)? savedConsents;

  @override
  Future<ConsentNoticeInfo> consentNotice() async => notice;

  @override
  Future<Map<String, bool>> myConsents() async => consents;

  @override
  Future<void> saveConsents(
    String noticeVersion,
    Map<String, bool> choices,
  ) async {
    calls.add('saveConsents');
    savedConsents = (noticeVersion, choices);
    consents = choices;
  }

  @override
  Future<int> requestDeleteCode(String email) async {
    calls.add('deleteCode:$email');
    return 60;
  }

  @override
  Future<DateTime> deleteAccount(String code) async {
    calls.add('delete:$code');
    return DateTime.utc(2026, 10, 27, 4, 30);
  }

  /// What the server answers when the guest signs in: `kept` or `not_merged`.
  String? guestProgress = 'kept';

  @override
  Future<int> requestSaveProgressCode(String email) async {
    calls.add('saveCode:$email');
    return 60;
  }

  @override
  Future<String?> saveGuestProgress(String email, String code) async {
    calls.add('saveProgress:$email:$code');
    return guestProgress;
  }
}

/// A ProviderScope + MaterialApp with fakes for every port. Returns the container for assertions.
/// Guardian flows (plan v2 Phase 7) with a scripted server.
class FakeGuardianRepository implements GuardianRepository {
  FakeGuardianRepository({this.createError, this.approveError});

  HmApiException? createError;
  HmApiException? approveError;
  String status = 'pending';
  final calls = <String>[];
  String? approvedCode;
  String? deletedCode;
  bool paused = false;
  String? verifiedWith;
  GuardianPairing? verifiedPairing;

  static const pairing = GuardianPairing(
    requestId: '11111111-1111-4111-8111-111111111111',
    secret: 'secret-secret-secret-1234',
  );

  @override
  Future<GuardianRequestResult> createRequest(
    DateTime dateOfBirth,
    String guardianEmail,
  ) async {
    calls.add('createRequest:$guardianEmail');
    if (createError != null) throw createError!;
    return const GuardianRequestResult(
      pairing: pairing,
      resendAfterSeconds: 60,
    );
  }

  @override
  Future<String> requestStatus(GuardianPairing p) async => status;

  @override
  Future<bool> verifyChildCode(
    String email,
    String code,
    GuardianPairing p,
  ) async {
    calls.add('verifyChildCode:$email');
    verifiedWith = code;
    verifiedPairing = p;
    return true;
  }

  @override
  Future<GuardianNoticeInfo> notice() async => const GuardianNoticeInfo(
    version: 'g-test',
    title: 'Approve your child\'s HeyMey account',
    sections: [(heading: 'What we collect', body: 'Email and progress.')],
    neverDoes: ['Show ads'],
  );

  @override
  Future<void> approve(String code, String noticeVersion) async {
    if (approveError != null) throw approveError!;
    approvedCode = code;
    calls.add('approve:$noticeVersion');
  }

  @override
  Future<void> decline(String code) async => calls.add('decline');

  GuardianChildInfo get child => GuardianChildInfo(
    childId: 'c1',
    displayName: 'Ravi',
    status: paused ? 'paused' : 'active',
    adultOn: '2029-03-10',
  );

  @override
  Future<List<GuardianChildInfo>> children() async => [child];

  @override
  Future<GuardianSummary> summary(String childId) async => GuardianSummary(
    child: child,
    minutesByDay: const [
      (day: '2026-10-19', minutes: 90),
      (day: '2026-10-20', minutes: 45),
    ],
    lampsLit: 4,
    lampsTotal: 12,
    lastActiveAt: null,
  );

  @override
  Future<GuardianChildInfo> pause(String childId) async {
    paused = true;
    calls.add('pause');
    return child;
  }

  @override
  Future<GuardianChildInfo> resume(String childId) async {
    paused = false;
    calls.add('resume');
    return child;
  }

  @override
  Future<void> requestActionCode(String guardianEmail) async =>
      calls.add('requestActionCode:$guardianEmail');

  @override
  Future<DateTime> deleteChild(String childId, String code) async {
    deletedCode = code;
    calls.add('deleteChild');
    return DateTime(2026, 10, 27);
  }
}

class Harness {
  Harness({
    FakeOnboardingRepository? onboarding,
    FakeGuardianRepository? guardian,
    FakeStudyRepository? study,
    FakeProfileRepository? profile,
    this.lite = false,
    DateTime? now,
    this.extra = const [],
  }) : onboarding = onboarding ?? FakeOnboardingRepository(),
       guardian = guardian ?? FakeGuardianRepository(),
       study = study ?? FakeStudyRepository(),
       profile = profile ?? FakeProfileRepository(),
       now = now ?? fixedNow;

  final FakeOnboardingRepository onboarding;
  final FakeGuardianRepository guardian;
  final FakeStudyRepository study;
  final FakeProfileRepository profile;
  final tts = FakeTts();
  final links = FakeLinks();
  final signInPlatform = FakeSignInPlatform();
  final share = FakeShare();
  final tokens = MemoryTokenStore();
  final bool lite;
  final DateTime now;

  /// Feature-specific overrides (e.g. the Exam Hall fakes).
  final List<Override> extra;

  List<Override> get overrides => [
    onboardingRepositoryProvider.overrideWithValue(onboarding),
    signInPlatformProvider.overrideWithValue(signInPlatform),
    guardianRepositoryProvider.overrideWithValue(guardian),
    studyRepositoryProvider.overrideWithValue(study),
    profileRepositoryProvider.overrideWithValue(profile),
    secureKeyValueProvider.overrideWithValue(MemoryKeyValue()),
    tracksProvider.overrideWith((ref) async => sampleTracks),
    ttsProvider.overrideWithValue(tts),
    linkOpenerProvider.overrideWithValue(links),
    shareServiceProvider.overrideWithValue(share),
    tokenStoreProvider.overrideWithValue(tokens),
    clockProvider.overrideWithValue(() => now),
    liteModeProvider.overrideWithValue(lite),
    // No Pro sheet covers a screen under test; tests of the sheet override this.
    proUpsellHookProvider.overrideWithValue((_, _, _) async => false),
    ...extra,
  ];

  late final ProviderContainer container = ProviderContainer(
    overrides: overrides,
    retry: (_, _) => null,
  );

  Widget app(Widget home, {ThemeData? theme}) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(theme: theme ?? HmTheme.dark(), home: home),
  );

  OnboardingController get controller =>
      container.read(onboardingControllerProvider.notifier);

  OnboardingState get state => container.read(onboardingControllerProvider);
}

/// The Google sheet and passkeys without a device: [googleToken] null = the learner closed the sheet.
class FakeSignInPlatform implements SignInPlatform {
  String? googleToken = 'google-token';
  Map<String, dynamic>? assertion = {'id': 'cred-1'};
  SignInPlatformException? error;

  @override
  bool supportsGoogle = true;

  @override
  bool supportsPasskeys = true;

  @override
  Future<String?> googleIdToken() async {
    final e = error;
    if (e != null) throw e;
    return googleToken;
  }

  @override
  Future<Map<String, dynamic>?> createPasskey(
    Map<String, dynamic> options,
  ) async => {'id': 'new-cred'};

  @override
  Future<Map<String, dynamic>?> getPasskey(Map<String, dynamic> options) async {
    final e = error;
    if (e != null) throw e;
    return assertion;
  }

  int signOuts = 0;

  @override
  Future<void> signOut() async => signOuts++;
}
