import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../config/api_config.dart';
import '../session/token_store.dart';
import 'hm_api_exception.dart';
import 'hm_http_client.dart';
import 'wire.dart';

/// Outcome of `POST /v1/auth/otp/verify` (contract `OtpVerifyResponse`, a oneOf on `kind`).
sealed class OtpVerifyOutcome {
  const OtpVerifyOutcome();
}

/// Signed in (`kind: session`). Tokens are already stored.
class OtpSessionOutcome extends OtpVerifyOutcome {
  const OtpSessionOutcome({
    required this.isNewUser,
    required this.deletionCancelled,
    this.guestProgress,
    this.needsPassword = false,
  });
  final bool isNewUser;

  /// The account has no password yet: the app asks for one right after the first email code.
  final bool needsPassword;

  /// Signing in cancelled a pending account deletion (§38 step 7).
  final bool deletionCancelled;

  /// Only when a guest signed in: `kept` (the guest account became this account) or `not_merged`
  /// (the email already had an account; the guest progress was not moved into it).
  final String? guestProgress;
}

/// HeyMey Desk needs the authenticator code next (`kind: desk_2fa`).
class OtpDeskChallengeOutcome extends OtpVerifyOutcome {
  const OtpDeskChallengeOutcome({
    required this.challengeToken,
    required this.totpEnrolled,
  });
  final String challengeToken;
  final bool totpEnrolled;
}

/// Contract `OtpPurpose`.
enum OtpPurpose {
  login('login'),
  deleteAccount('delete_account'),

  /// A guardian confirms an action on a child's account (plan v2 Phase 7).
  guardianAction('guardian_action'),

  /// Forgot password: the code that sets a new password.
  passwordReset('password_reset');

  const OtpPurpose(this.wire);
  final String wire;
}

/// Contract `OtpVerifyBody.platform`.
enum ClientPlatform { android, ios, web }

/// Contract `ClientKind`.
enum ClientKind { app, desk }

/// The signed-in user (contract `Me`).
@immutable
class MeInfo {
  const MeInfo({
    required this.id,
    required this.email,
    required this.calmMode,
    required this.roles,
    this.isGuest = false,
    this.nickname,
    this.avatarKey,
    this.liteMode,
    this.hasProfile = false,
    this.deletionScheduledFor,
    this.hideFromLeaderboards = false,
    this.isMinor = false,
    this.createdAt,
  });

  final String id;

  /// null for a guest (no email yet).
  final String? email;

  /// Trying HeyMey without an email (guest mode). "Save your progress" signs in with email.
  final bool isGuest;
  final String? nickname;

  /// Catalogue key of the avatar picture saved on the account (for example `f_braids_diya`); null shows the first letter.
  final String? avatarKey;
  final bool calmMode;
  final bool hideFromLeaderboards;

  /// An approved under-18 account (leaderboards stay hidden).
  final bool isMinor;
  final DateTime? createdAt;

  /// null = automatic.
  final bool? liteMode;
  final bool hasProfile;
  final List<String> roles;
  final DateTime? deletionScheduledFor;

  static MeInfo fromJson(Map<String, dynamic> json) => MeInfo(
    id: json['id'] as String,
    email: json['email'] as String?,
    isGuest: json['isGuest'] == true,
    nickname: json['nickname'] as String?,
    avatarKey: json['avatarKey'] as String?,
    hideFromLeaderboards: json['hideFromLeaderboards'] == true,
    isMinor: json['isMinor'] == true,
    createdAt: DateTime.tryParse('${json['createdAt']}'),
    calmMode: json['calmMode'] as bool? ?? false,
    liteMode: json['liteMode'] as bool?,
    hasProfile: json['profile'] != null,
    roles: [for (final r in (json['roles'] as List? ?? const [])) '$r'],
    deletionScheduledFor: DateTime.tryParse('${json['deletionScheduledFor']}'),
  );
}

/// The user's exams (contract `UserExams`); `main` is null until onboarding saved it.
@immutable
class MyExams {
  const MyExams({this.mainCode, this.mainName, this.otherCodes = const []});
  final String? mainCode;
  final String? mainName;
  final List<String> otherCodes;
}

/// Contract `DeskTotpEnrollResponse`.
@immutable
class DeskEnrolment {
  const DeskEnrolment({required this.otpauthUri, required this.secret});
  final String otpauthUri;
  final String secret;
}

/// Contract `ConsentNotice`.
@immutable
class ConsentNoticeInfo {
  const ConsentNoticeInfo({required this.version, required this.purposes});
  final String version;
  final List<ConsentPurposeInfo> purposes;
}

@immutable
class ConsentPurposeInfo {
  const ConsentPurposeInfo({
    required this.purpose,
    required this.required,
    required this.title,
    required this.description,
  });

  /// Wire value, e.g. `core_service`.
  final String purpose;
  final bool required;
  final String title;
  final String description;
}

/// Profile answers as sent to the server (contract `ProfileAnswers` / `EligibilityCheckBody`).
/// Enum fields carry the contract's wire values (`degree`, `MBC_DNC`, `PWD`, ...).
@immutable
class ProfileAnswersInput {
  const ProfileAnswersInput({
    required this.dateOfBirth,
    required this.qualification,
    this.community,
    this.pstm,
    this.degreeSubject,
    this.specialCategories = const [],
  });

  /// A calendar date: only year, month and day are used (never converted to UTC).
  final DateTime dateOfBirth;
  final String qualification;
  final String? degreeSubject;

  /// Community (contract `Community`); null when the learner prefers not to say (general age limits apply).
  final String? community;
  final bool? pstm;
  final List<String> specialCategories;

  Map<String, Object?> toJson() {
    String two(int n) => n.toString().padLeft(2, '0');
    final d = dateOfBirth;
    final subject = degreeSubject?.trim();
    return {
      'dateOfBirth':
          '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}',
      'qualification': qualification,
      if (subject != null && subject.isNotEmpty) 'degreeSubject': subject,
      'community': ?community,
      'pstm': ?pstm,
      'specialCategories': specialCategories,
    };
  }
}

/// The one way the apps talk to the API (routes from `@heymey/contracts` routes.ts). It owns tokens,
/// idempotency, refresh and error parsing (via [HmHttpClient]) and turns every failure into
/// [HmApiException] whose `message` is safe to show.
///
/// TEMPORARY (BOLT-0004): the generated client `dart/hm_api` does not compile today
/// (`OkResponse` literal `true` → String const in a bool enum; `HealthResponse.checks` map of enums),
/// so importing it breaks every build. Until the contract/codegen is fixed (architect/devops follow-up),
/// this class calls the routes directly and returns JSON maps or the small typed results below;
/// feature repositories map the JSON to their domain models. Once `hm_api` compiles, the transport here
/// switches to `ApiClient(..)..client = HmHttpClient(..)` with no change to callers.
class HmApi {
  HmApi({
    required this.config,
    required TokenStore tokens,
    http.Client? httpClient,
    void Function()? onSignedOut,
    String Function()? newIdempotencyKey,
  }) : _tokens = tokens,
       _newKey = newIdempotencyKey ?? (() => const Uuid().v4()),
       _plain = httpClient ?? http.Client() {
    _http = HmHttpClient(
      inner: httpClient ?? http.Client(),
      tokens: tokens,
      baseUrl: config.baseUrl,
      onSignedOut: onSignedOut,
      newIdempotencyKey: _newKey,
    );
  }

  final ApiConfig config;
  final TokenStore _tokens;
  final String Function() _newKey;
  late final HmHttpClient _http;

  /// For signed storage URLs only: never carries our bearer token or app headers.
  final http.Client _plain;

  /// True once the server answers APP_UPDATE_REQUIRED (426): this build is too old for that request.
  final ValueNotifier<bool> updateRequired = ValueNotifier(false);

  /// Counts PROFILE_REQUIRED answers: the account has no saved date of birth yet. The app shell listens and asks
  /// for it (a counter, so a second refusal opens the prompt again).
  final ValueNotifier<int> profileRequired = ValueNotifier(0);

  Future<bool> hasSession() async => (await _tokens.read()) != null;

  /// Forgets the tokens on this phone (no server call).
  Future<void> clearSession() => _tokens.clear();

  // ------------------------------------------------------------------ auth (§38)

  /// Sends a 6-digit code. Returns the seconds until "Resend" unlocks.
  ///
  /// [client] `app` means: no email when the address already has a password (sign in with it instead).
  Future<int> requestOtp(
    String email, {
    OtpPurpose purpose = OtpPurpose.login,
    ClientKind? client,
  }) async {
    final json = await _write('POST', '/v1/auth/otp/request', {
      'email': email.trim(),
      'purpose': purpose.wire,
      if (client != null) 'client': client.name,
    });
    final seconds = asJsonMap(json)['resendAfterSeconds'];
    return seconds is int ? seconds : 60;
  }

  Future<OtpVerifyOutcome> verifyOtp({
    required String email,
    required String code,
    required String deviceId,
    required ClientPlatform platform,
    ClientKind client = ClientKind.app,

    /// An under-18 whom a guardian approved: the request id and pairing secret (plan v2 Phase 7).
    ({String requestId, String secret})? guardianPairing,
  }) async {
    final json = await _write('POST', '/v1/auth/otp/verify', {
      if (guardianPairing != null)
        'guardianPairing': {
          'requestId': guardianPairing.requestId,
          'secret': guardianPairing.secret,
        },
      'email': email.trim(),
      'code': code,
      'deviceId': deviceId,
      'platform': platform.name,
      'client': client.name,
    });
    final map = _map(json);
    if (map['kind'] == 'session') {
      await _storeTokens(map['tokens']);
      return _sessionOutcome(map);
    }
    if (map['kind'] == 'desk_2fa' && map['challengeToken'] is String) {
      return OtpDeskChallengeOutcome(
        challengeToken: map['challengeToken'] as String,
        totpEnrolled: map['totpEnrolled'] == true,
      );
    }
    throw _unknown;
  }

  OtpSessionOutcome _sessionOutcome(Map<String, dynamic> map) =>
      OtpSessionOutcome(
        isNewUser: map['isNewUser'] == true,
        deletionCancelled: map['deletionCancelled'] == true,
        guestProgress: map['guestProgress'] as String?,
        needsPassword: map['needsPassword'] == true,
      );

  /// Stores the tokens of a `SessionGranted` answer and returns its outcome.
  Future<OtpSessionOutcome> _session(Object? json) async {
    final map = _map(json);
    if (map['kind'] != 'session') throw _unknown;
    await _storeTokens(map['tokens']);
    return _sessionOutcome(map);
  }

  // ------------------------------------------------------------------ r24 sign-in

  /// `GET /v1/auth/methods`: which sign-in options the server has set up.
  Future<({bool google, bool passkey, bool emailCodes})> signInMethods() async {
    final map = _map(await _get('/v1/auth/methods'));
    return (
      google: map['google'] == true,
      passkey: map['passkey'] == true,
      emailCodes: map['emailCodes'] != false,
    );
  }

  /// Email + password. Wrong password and unknown email both answer INVALID_CREDENTIALS.
  Future<OtpSessionOutcome> loginWithPassword({
    required String email,
    required String password,
    required String deviceId,
    required ClientPlatform platform,
  }) async => _session(
    await _write('POST', '/v1/auth/password/login', {
      'email': email.trim(),
      'password': password,
      'deviceId': deviceId,
      'platform': platform.name,
      'client': ClientKind.app.name,
    }),
  );

  /// The first password, right after the first email code.
  Future<void> setPassword(String password) async =>
      _write('POST', '/v1/auth/password/set', {'password': password});

  /// Forgot password: the `password_reset` code and the new password. Signs out every other device.
  Future<OtpSessionOutcome> resetPassword({
    required String email,
    required String code,
    required String password,
    required String deviceId,
    required ClientPlatform platform,
  }) async => _session(
    await _write('POST', '/v1/auth/password/reset', {
      'email': email.trim(),
      'code': code,
      'password': password,
      'deviceId': deviceId,
      'platform': platform.name,
    }),
  );

  /// Continue with Google: the Google ID token from the platform sign-in sheet.
  Future<OtpSessionOutcome> signInWithGoogle({
    required String idToken,
    required String deviceId,
    required ClientPlatform platform,
  }) async => _session(
    await _write('POST', '/v1/auth/google', {
      'idToken': idToken,
      'deviceId': deviceId,
      'platform': platform.name,
    }),
  );

  /// Starts adding a passkey: WebAuthn creation options and the ceremony id to send back.
  Future<({String ceremonyId, Map<String, dynamic> options})>
  passkeyRegisterOptions() async => _ceremony(
    await _write('POST', '/v1/auth/passkey/register/options', null),
  );

  Future<void> passkeyRegister(
    String ceremonyId,
    Map<String, dynamic> credential,
  ) async => _write('POST', '/v1/auth/passkey/register', {
    'ceremonyId': ceremonyId,
    'credential': credential,
  });

  /// Starts a passkey sign-in (no email needed).
  Future<({String ceremonyId, Map<String, dynamic> options})>
  passkeyLoginOptions() async =>
      _ceremony(await _write('POST', '/v1/auth/passkey/login/options', null));

  Future<OtpSessionOutcome> passkeyLogin({
    required String ceremonyId,
    required Map<String, dynamic> credential,
    required String deviceId,
    required ClientPlatform platform,
  }) async => _session(
    await _write('POST', '/v1/auth/passkey/login', {
      'ceremonyId': ceremonyId,
      'credential': credential,
      'deviceId': deviceId,
      'platform': platform.name,
    }),
  );

  /// This account's passkeys, oldest first.
  Future<
    List<({String credentialId, DateTime createdAt, DateTime? lastUsedAt})>
  >
  listPasskeys() async => [
    for (final m in asJsonList(_map(await _get('/v1/auth/passkeys'))['items']))
      if (m['credentialId'] is String)
        (
          credentialId: m['credentialId'] as String,
          createdAt:
              DateTime.tryParse('${m['createdAt']}') ??
              DateTime.fromMillisecondsSinceEpoch(0),
          lastUsedAt: DateTime.tryParse('${m['lastUsedAt']}'),
        ),
  ];

  Future<void> deletePasskey(String credentialId) async => _write(
    'DELETE',
    '/v1/auth/passkeys/${Uri.encodeComponent(credentialId)}',
    null,
  );

  ({String ceremonyId, Map<String, dynamic> options}) _ceremony(Object? json) {
    final map = _map(json);
    final id = map['ceremonyId'];
    final options = map['options'];
    if (id is! String || options is! Map<String, dynamic>) throw _unknown;
    return (ceremonyId: id, options: options);
  }

  /// "Try it now" (guest mode): an 18+ visitor starts without an email. The guest tokens are stored.
  /// Only call this after the 18+ check passed; the server refuses otherwise.
  Future<void> startGuestSession({
    required String deviceId,
    required ClientPlatform platform,
  }) async {
    await _storeTokens(
      await _write('POST', '/v1/auth/guest', {
        'deviceId': deviceId,
        'platform': platform.name,
        'ageConfirmed18': true,
      }),
    );
  }

  Future<DeskEnrolment> enrollDeskTotp(String challengeToken) async {
    final map = _map(
      await _write('POST', '/v1/auth/desk/totp/enroll', {
        'challengeToken': challengeToken,
      }),
    );
    final uri = map['otpauthUri'];
    final secret = map['secret'];
    if (uri is! String || secret is! String) throw _unknown;
    return DeskEnrolment(otpauthUri: uri, secret: secret);
  }

  /// Completes Desk sign-in; the Desk session tokens are stored.
  Future<void> verifyDeskTotp(String challengeToken, String code) async {
    final map = _map(
      await _write('POST', '/v1/auth/desk/totp/verify', {
        'challengeToken': challengeToken,
        'code': code,
      }),
    );
    await _storeTokens(map['tokens']);
  }

  /// Ends this session. Tokens are forgotten even if the server cannot be reached.
  Future<void> logout() async {
    try {
      await _write('POST', '/v1/auth/logout', null);
    } finally {
      await _tokens.clear();
    }
  }

  /// "Log out of all devices" (§38 step 6).
  Future<void> logoutAll() async {
    try {
      await _write('POST', '/v1/auth/logout-all', null);
    } finally {
      await _tokens.clear();
    }
  }

  /// Confirms deletion with a `delete_account` code. Returns when personal data will be erased;
  /// signing in before then cancels it (§38 step 7). This phone is signed out.
  Future<DateTime> deleteAccount(String code) async {
    final map = _map(
      await _write('POST', '/v1/auth/delete-account', {'code': code}),
    );
    final when = DateTime.tryParse('${map['deletionScheduledFor']}');
    await _tokens.clear();
    if (when == null) throw _unknown;
    return when;
  }

  // ------------------------------------------------------------------ billing (plan v2 Phase 1, Razorpay)

  /// `GET /v1/billing/products` (contract `ProductList`).
  Future<Map<String, dynamic>> listProducts() async =>
      _map(await _get('/v1/billing/products'));

  /// `POST /v1/billing/orders` (contract `CheckoutOrder`). The amount comes from the server.
  Future<Map<String, dynamic>> createOrder(String productId) async => _map(
    await _write('POST', '/v1/billing/orders', {'productId': productId}),
  );

  /// `POST /v1/billing/orders/{orderId}/verify` (contract `VerifyResult`).
  Future<Map<String, dynamic>> verifyPayment(
    String orderId, {
    required String paymentId,
    required String signature,
  }) async => _map(
    await _write(
      'POST',
      '/v1/billing/orders/${Uri.encodeComponent(orderId)}/verify',
      {'paymentId': paymentId, 'signature': signature},
    ),
  );

  /// `POST /v1/billing/play/verify` (contract `PlayVerifyResult`). Play Store build only: the server asks Google
  /// what the token bought and grants it once.
  Future<Map<String, dynamic>> verifyPlayPurchase({
    required String productId,
    required String purchaseToken,
  }) async => _map(
    await _write('POST', '/v1/billing/play/verify', {
      'productId': productId,
      'purchaseToken': purchaseToken,
    }),
  );

  /// `POST /v1/billing/subscriptions` (contract `SubscriptionCheckout`): an auto-renewing plan. The amount and the
  /// mandate terms come from the server.
  Future<Map<String, dynamic>> createSubscription(String productId) async =>
      _map(
        await _write('POST', '/v1/billing/subscriptions', {
          'productId': productId,
        }),
      );

  /// `POST /v1/billing/subscriptions/{id}/verify` (contract `SubscriptionVerifyResult`).
  Future<Map<String, dynamic>> verifySubscription(
    String id, {
    required String paymentId,
    required String signature,
  }) async => _map(
    await _write(
      'POST',
      '/v1/billing/subscriptions/${Uri.encodeComponent(id)}/verify',
      {'paymentId': paymentId, 'signature': signature},
    ),
  );

  /// `POST /v1/billing/subscriptions/{id}/cancel` (contract `MySubscription`): stop auto-renew in one tap.
  Future<Map<String, dynamic>> cancelSubscription(String id) async => _map(
    await _write(
      'POST',
      '/v1/billing/subscriptions/${Uri.encodeComponent(id)}/cancel',
      null,
    ),
  );

  /// `GET /v1/me/subscription` (contract `MySubscription`).
  Future<Map<String, dynamic>> mySubscription() async =>
      _map(await _get('/v1/me/subscription'));

  /// `POST /v1/me/purchases/{id}/refund` (contract `SelfRefundResult`): the
  /// learner's own full refund under the 7-day rule. The server decides.
  Future<Map<String, dynamic>> selfRefund(String purchaseId) async => _map(
    await _write(
      'POST',
      '/v1/me/purchases/${Uri.encodeComponent(purchaseId)}/refund',
      <String, dynamic>{},
    ),
  );

  /// `GET /v1/me/invoices` (contract `InvoiceList`).
  Future<Map<String, dynamic>> myInvoices() async =>
      _map(await _get('/v1/me/invoices'));

  /// `POST /v1/me/invoices/{id}/link` (contract `InvoiceLink`), returned as a
  /// full URL that opens the printable receipt in a browser for 10 minutes.
  Future<String> invoiceUrl(String invoiceId) async {
    final json = _map(
      await _write(
        'POST',
        '/v1/me/invoices/${Uri.encodeComponent(invoiceId)}/link',
        <String, dynamic>{},
      ),
    );
    return '${config.baseUrl}${json['path']}';
  }

  /// `GET /v1/desk/payments` (contract `DeskPaymentList`). Role FINANCE or ADMIN.
  Future<Map<String, dynamic>> deskPayments({String? status}) async => _map(
    await _get('/v1/desk/payments${status == null ? '' : '?status=$status'}'),
  );

  /// `GET /v1/desk/billing/products` (contract `DeskProductList`). FINANCE or ADMIN.
  Future<Map<String, dynamic>> deskProducts() async =>
      _map(await _get('/v1/desk/billing/products'));

  /// `POST /v1/desk/billing/products/{productId}` (ADMIN). Send only the
  /// fields that change; a price change needs [confirm] = the product code.
  Future<Map<String, dynamic>> updateDeskProduct(
    String productId, {
    String? title,
    String? description,
    int? pricePaise,
    bool? active,
    String? confirm,
  }) async => _map(
    await _write('POST', '/v1/desk/billing/products/$productId', {
      'title': ?title,
      'description': ?description,
      'pricePaise': ?pricePaise,
      'active': ?active,
      'confirm': ?confirm,
    }),
  );

  /// `POST /v1/desk/billing/products/{productId}/promo` (ADMIN, contract `SetPromoBody`). A real promo: the original
  /// price, the current price, an optional label and an optional end time. [confirm] must equal the product code.
  Future<Map<String, dynamic>> setDeskProductPromo(
    String productId, {
    required int listPricePaise,
    required int pricePaise,
    required String confirm,
    String? label,
    DateTime? endsAt,
  }) async => _map(
    await _write('POST', '/v1/desk/billing/products/$productId/promo', {
      'listPricePaise': listPricePaise,
      'pricePaise': pricePaise,
      'label': label,
      'endsAt': endsAt?.toUtc().toIso8601String(),
      'confirm': confirm,
    }),
  );

  /// `POST /v1/desk/billing/products/{productId}/promo/end` (ADMIN): ends the promo now, back to the list price.
  Future<Map<String, dynamic>> endDeskProductPromo(String productId) async =>
      _map(
        await _write(
          'POST',
          '/v1/desk/billing/products/$productId/promo/end',
          <String, dynamic>{},
        ),
      );

  // ------------------------------------------------------------------ exam catalogue (plan v2 Phase 3)

  /// `GET /v1/exams` (public, contract `ExamList`): every published exam with its category.
  Future<List<Map<String, dynamic>>> listExams() async =>
      _items(await _get('/v1/exams'));

  /// `GET /v1/desk/tracks` (contract `DeskTrackList`). OPS or ADMIN.
  Future<Map<String, dynamic>> deskTracks() async =>
      _map(await _get('/v1/desk/tracks'));

  /// `GET /v1/desk/syllabus/{examCode}` (contract `DeskSyllabus`).
  Future<Map<String, dynamic>> deskSyllabus(String examCode) async =>
      _map(await _get('/v1/desk/syllabus/${Uri.encodeComponent(examCode)}'));

  /// `POST /v1/desk/syllabus/subjects` (contract `DeskSubject`).
  Future<Map<String, dynamic>> createDeskSubject(
    Map<String, Object?> body,
  ) async => _map(await _write('POST', '/v1/desk/syllabus/subjects', body));

  /// `POST /v1/desk/syllabus/topics` (contract `DeskSyllabusTopic`).
  Future<Map<String, dynamic>> createDeskTopic(
    Map<String, Object?> body,
  ) async => _map(await _write('POST', '/v1/desk/syllabus/topics', body));

  /// `PATCH /v1/desk/syllabus/topics/{topicId}` (contract `DeskSyllabusTopic`).
  Future<Map<String, dynamic>> updateDeskTopic(
    String topicId,
    Map<String, Object?> patch,
  ) async => _map(
    await _write(
      'PATCH',
      '/v1/desk/syllabus/topics/${Uri.encodeComponent(topicId)}',
      patch,
    ),
  );

  /// `PATCH /v1/desk/syllabus/subjects/{code}` (contract `DeskSubject`).
  Future<Map<String, dynamic>> updateDeskSubject(
    String code,
    Map<String, Object?> patch,
  ) async => _map(
    await _write(
      'PATCH',
      '/v1/desk/syllabus/subjects/${Uri.encodeComponent(code)}',
      patch,
    ),
  );

  /// `PATCH /v1/desk/tracks/{code}` (contract `DeskTrack`).
  Future<Map<String, dynamic>> updateDeskTrack(
    String code,
    Map<String, Object?> patch,
  ) async => _map(
    await _write(
      'PATCH',
      '/v1/desk/tracks/${Uri.encodeComponent(code)}',
      patch,
    ),
  );

  // ------------------------------------------------------------------ feed (plan v2 Phase 2)

  /// `GET /v1/feed?tab=for_you|mates` (contract `FeedPage`).
  Future<Map<String, dynamic>> feed(String tab, {String? cursor}) async => _map(
    await _get(
      '/v1/feed?${Uri(queryParameters: {'tab': tab, 'cursor': ?cursor}).query}',
    ),
  );

  /// `POST /v1/posts` (contract `FeedPost`). kind: text | doubt | question. [imageIds] come from
  /// [createPostUpload], in display order (max 4); the caption may be empty only when there are images.
  Future<Map<String, dynamic>> createPost(
    String kind,
    String body, {
    List<String> imageIds = const [],
  }) async => _map(
    await _write('POST', '/v1/posts', {
      'kind': kind,
      'body': body,
      if (imageIds.isNotEmpty) 'imageIds': imageIds,
    }),
  );

  /// `POST /v1/posts/uploads` (contract `PostUploadTicket`): a short-lived signed URL for one image.
  /// Throws `IMAGE_UPLOADS_DISABLED` when the server has no storage set up.
  Future<Map<String, dynamic>> createPostUpload({
    required String contentType,
    required int bytes,
    required int width,
    required int height,
  }) async => _map(
    await _write('POST', '/v1/posts/uploads', {
      'contentType': contentType,
      'bytes': bytes,
      'width': width,
      'height': height,
    }),
  );

  /// PUTs image bytes to a signed upload URL from [createPostUpload]. Uses a plain client: the signed URL is
  /// the only credential, and our session token never goes to the storage host.
  Future<void> putSignedUpload(
    String uploadUrl,
    Uint8List bytes,
    String contentType,
  ) async {
    final http.Response res;
    try {
      res = await _plain
          .put(
            Uri.parse(uploadUrl),
            headers: {'content-type': contentType, 'x-upsert': 'false'},
            body: bytes,
          )
          .timeout(const Duration(seconds: 60));
    } on Exception {
      throw HmApiException.network();
    }
    if (res.statusCode >= 400) {
      throw HmApiException(
        'IMAGE_UPLOAD_INVALID',
        res.statusCode == 413
            ? 'This photo is too large. Pick a smaller one.'
            : 'The photo did not upload. Please try again.',
        statusCode: res.statusCode,
      );
    }
  }

  /// `POST /v1/posts/{id}/react`: set, change, or (null) remove my reaction.
  Future<Map<String, dynamic>> reactToPost(String id, String? type) async =>
      _map(
        await _write('POST', '/v1/posts/${Uri.encodeComponent(id)}/react', {
          'type': type,
        }),
      );

  /// `POST /v1/posts/views`: posts that stayed on screen for a second (max 30 per call).
  Future<void> recordPostViews(List<String> postIds) async =>
      _write('POST', '/v1/posts/views', {'postIds': postIds});

  /// `GET /v1/me/badges` (contract `MeBadges`): unread alerts, chats and notifications.
  Future<Map<String, dynamic>> myBadges() async =>
      _map(await _get('/v1/me/badges'));

  /// `POST /v1/me/badges/seen`: I opened [kind] (alerts); returns fresh counts.
  Future<Map<String, dynamic>> markBadgesSeen(String kind) async =>
      _map(await _write('POST', '/v1/me/badges/seen', {'kind': kind}));

  /// `POST /v1/posts/share`: a real study moment the learner chose to share.
  Future<Map<String, dynamic>> sharePost(String kind, String body) async =>
      _map(
        await _write('POST', '/v1/posts/share', {'kind': kind, 'body': body}),
      );

  // ------------------------------------------------------------------ guardians (plan v2 Phase 7)

  /// `GET /v1/guardian/notice` (contract `GuardianNotice`): the text a guardian reads before approving.
  Future<Map<String, dynamic>> guardianNotice() async =>
      _map(await _get('/v1/guardian/notice'));

  /// `POST /v1/guardian/requests` (contract `GuardianRequestCreated`): a 13 to 17 year old asks a guardian to approve.
  /// Errors: UNDER_13 (waitlist), NOT_A_MINOR, EMAIL_NOT_ALLOWED, RATE_LIMITED.
  Future<Map<String, dynamic>> createGuardianRequest({
    required String dateOfBirth,
    required String guardianEmail,
  }) async => _map(
    await _write('POST', '/v1/guardian/requests', {
      'dateOfBirth': dateOfBirth,
      'guardianEmail': guardianEmail.trim(),
    }),
  );

  /// `GET /v1/guardian/requests/status` (contract `GuardianRequestStatus`): pending, approved or expired.
  Future<Map<String, dynamic>> guardianRequestStatus({
    required String requestId,
    required String secret,
  }) async => _map(
    await _call(
      'GET',
      '/v1/guardian/requests/status',
      headers: {'x-guardian-pairing': '$requestId.$secret'},
    ),
  );

  /// `POST /v1/guardian/approve`: the signed-in guardian approves with the emailed code.
  Future<void> approveGuardianRequest({
    required String code,
    required String noticeVersion,
  }) async => _write('POST', '/v1/guardian/approve', {
    'code': code,
    'noticeVersion': noticeVersion,
    'confirmAdultGuardian': true,
  });

  /// `POST /v1/guardian/decline`: the guardian says no; the pending request is erased.
  Future<void> declineGuardianRequest(String code) =>
      _write('POST', '/v1/guardian/decline', {'code': code});

  /// `GET /v1/guardian/children` (contract `GuardianChildList`).
  Future<Map<String, dynamic>> guardianChildren() async =>
      _map(await _get('/v1/guardian/children'));

  /// `GET /v1/guardian/children/{id}/summary` (contract `GuardianChildSummary`).
  Future<Map<String, dynamic>> guardianChildSummary(String childId) async =>
      _map(
        await _get(
          '/v1/guardian/children/${Uri.encodeComponent(childId)}/summary',
        ),
      );

  Future<Map<String, dynamic>> pauseGuardianChild(String childId) async => _map(
    await _write(
      'POST',
      '/v1/guardian/children/${Uri.encodeComponent(childId)}/pause',
      null,
    ),
  );

  Future<Map<String, dynamic>> resumeGuardianChild(String childId) async =>
      _map(
        await _write(
          'POST',
          '/v1/guardian/children/${Uri.encodeComponent(childId)}/resume',
          null,
        ),
      );

  /// `POST /v1/guardian/children/{id}/delete`: withdraw consent and delete. [code] comes by email
  /// (request it with `requestOtp(email, purpose: OtpPurpose.guardianAction)`).
  Future<DateTime> deleteGuardianChild(String childId, String code) async {
    final map = _map(
      await _write(
        'POST',
        '/v1/guardian/children/${Uri.encodeComponent(childId)}/delete',
        {'code': code},
      ),
    );
    final when = DateTime.tryParse('${map['deletionScheduledFor']}');
    if (when == null) throw _unknown;
    return when;
  }

  /// `GET /v1/me/guardian` (contract `MyGuardian`): for an under-18 account.
  Future<Map<String, dynamic>> myGuardian() async =>
      _map(await _get('/v1/me/guardian'));

  /// `GET /v1/desk/guardian/{childId}` (contract `DeskGuardianLink`): Support sees the link state.
  Future<Map<String, dynamic>> deskGuardianLink(String childId) async =>
      _map(await _get('/v1/desk/guardian/${Uri.encodeComponent(childId)}'));

  /// `POST /v1/desk/guardian/{childId}/revoke`: audited with [reason].
  Future<Map<String, dynamic>> deskGuardianRevoke(
    String childId,
    String reason,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/guardian/${Uri.encodeComponent(childId)}/revoke',
      {'reason': reason},
    ),
  );

  // ------------------------------------------------------------------ referrals (plan v2 Phase 4)

  /// `GET /v1/me/referral` (contract `MyReferral`): my invite code, link and how my invites are going.
  Future<Map<String, dynamic>> myReferral() async =>
      _map(await _get('/v1/me/referral'));

  /// `POST /v1/referrals/claim` (contract `ClaimReferralResult`): use a friend's invite code once.
  Future<Map<String, dynamic>> claimReferral(String code) async =>
      _map(await _write('POST', '/v1/referrals/claim', {'code': code}));

  // ------------------------------------------------------------------ cam study rooms (ADR 0016)

  /// `GET /v1/rooms` (contract `RoomList`): open rooms of my squads and rooms I started or am in.
  Future<List<Map<String, dynamic>>> listRooms() async =>
      _items(await _get('/v1/rooms'));

  /// `POST /v1/rooms` (contract `Room`): start a room. [squadId] null = an invite-code room.
  Future<Map<String, dynamic>> createRoom({
    required String title,
    required int minutes,
    String? squadId,
    int? maxPeople,
  }) async => _map(
    await _write('POST', '/v1/rooms', {
      'title': title,
      'minutes': minutes,
      'squadId': ?squadId,
      'maxPeople': ?maxPeople,
    }),
  );

  /// `POST /v1/rooms/join` (contract `Room`): by squad room id, or by invite code.
  Future<Map<String, dynamic>> joinRoom({
    String? roomId,
    String? inviteCode,
  }) async => _map(
    await _write('POST', '/v1/rooms/join', {
      'roomId': ?roomId,
      'inviteCode': ?inviteCode,
    }),
  );

  /// `GET /v1/rooms/{roomId}` (contract `RoomState`): people connected now, the timer and ICE servers.
  Future<Map<String, dynamic>> roomState(String roomId) async =>
      _map(await _get('/v1/rooms/${Uri.encodeComponent(roomId)}'));

  /// `GET /v1/rooms/{roomId}/signals` (contract `RoomSignalList`): my unread signalling messages.
  Future<Map<String, dynamic>> roomSignals(String roomId) async =>
      _map(await _get('/v1/rooms/${Uri.encodeComponent(roomId)}/signals'));

  /// `POST /v1/rooms/{roomId}/signals`: an offer, answer, ICE candidate or bye to one person.
  Future<void> sendRoomSignal(
    String roomId, {
    required String toUserId,
    required String kind,
    required String payload,
  }) async => _write(
    'POST',
    '/v1/rooms/${Uri.encodeComponent(roomId)}/signals',
    {'toUserId': toUserId, 'kind': kind, 'payload': payload},
  );

  /// `POST /v1/rooms/{roomId}/leave`.
  Future<void> leaveRoom(String roomId) async => _write(
    'POST',
    '/v1/rooms/${Uri.encodeComponent(roomId)}/leave',
    <String, dynamic>{},
  );

  /// `POST /v1/rooms/{roomId}/close`: the person who started the room ends it for everyone.
  Future<void> closeRoom(String roomId) async => _write(
    'POST',
    '/v1/rooms/${Uri.encodeComponent(roomId)}/close',
    <String, dynamic>{},
  );

  /// `POST /v1/rooms/{roomId}/remove`: the person who started the room removes someone.
  Future<void> removeRoomPeer(String roomId, String userId) async => _write(
    'POST',
    '/v1/rooms/${Uri.encodeComponent(roomId)}/remove',
    {'userId': userId},
  );

  /// `POST /v1/rooms/{roomId}/report`: report the room to moderators and leave it.
  Future<void> reportRoom(String roomId, String reason, {String? note}) async =>
      _write('POST', '/v1/rooms/${Uri.encodeComponent(roomId)}/report', {
        'reason': reason,
        'note': ?note,
      });

  // ------------------------------------------------------------------ calendar subscription feed (ADR 0016)

  /// `GET /v1/me/calendar-feed` (contract `CalendarFeedStatus`).
  Future<Map<String, dynamic>> calendarFeedStatus() async =>
      _map(await _get('/v1/me/calendar-feed'));

  /// `POST /v1/me/calendar-feed`: a new private link (replaces the old one). Returns the full https URL.
  Future<String> createCalendarFeed() async {
    final json = _map(
      await _write('POST', '/v1/me/calendar-feed', <String, dynamic>{}),
    );
    return '${config.baseUrl}${json['path']}';
  }

  /// `POST /v1/me/calendar-feed/revoke`: turn the link off.
  Future<void> revokeCalendarFeed() async =>
      _write('POST', '/v1/me/calendar-feed/revoke', <String, dynamic>{});

  // ------------------------------------------------------------------ institutions (plan v2 Phase 8)

  /// `POST /v1/institutes/preview` (contract `InstitutePreview`): which institute a code is for and what would be shared.
  Future<Map<String, dynamic>> previewInstituteCode(String code) async =>
      _map(await _write('POST', '/v1/institutes/preview', {'code': code}));

  /// `POST /v1/institutes/join` (contract `MyInstituteResponse`): join with consent to the notice [noticeVersion].
  Future<Map<String, dynamic>> joinInstitute({
    required String code,
    required bool consent,
    required String noticeVersion,
  }) async => _map(
    await _write('POST', '/v1/institutes/join', {
      'code': code,
      'consent': consent,
      'noticeVersion': noticeVersion,
    }),
  );

  /// `GET /v1/me/institute` (contract `MyInstituteResponse`): my batch and what it can see, or `institute: null`.
  Future<Map<String, dynamic>> myInstitute() async =>
      _map(await _get('/v1/me/institute'));

  /// `POST /v1/me/institute/leave` (contract `LeaveInstituteResult`): sharing stops at once.
  Future<Map<String, dynamic>> leaveInstitute() async =>
      _map(await _write('POST', '/v1/me/institute/leave', null));

  /// Desk: `GET /v1/desk/institutions` (contract `InstitutionList`).
  Future<Map<String, dynamic>> deskInstitutions() async =>
      _map(await _get('/v1/desk/institutions'));

  /// Desk: `GET /v1/desk/institutions/{id}` (contract `InstitutionDetail`).
  Future<Map<String, dynamic>> deskInstitution(String id) async =>
      _map(await _get('/v1/desk/institutions/${Uri.encodeComponent(id)}'));

  /// Desk: `POST /v1/desk/institutions` (contract `CreateInstitutionBody`), ADMIN only.
  Future<Map<String, dynamic>> createDeskInstitution(
    Map<String, dynamic> body,
  ) async => _map(await _write('POST', '/v1/desk/institutions', body));

  /// Desk: `POST /v1/desk/institutions/{id}` (contract `UpdateInstitutionBody`), ADMIN only.
  Future<Map<String, dynamic>> updateDeskInstitution(
    String id,
    Map<String, dynamic> body,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}',
      body,
    ),
  );

  /// Desk: `POST /v1/desk/institutions/{id}/batches` (contract `CreateBatchBody`).
  Future<Map<String, dynamic>> createDeskBatch(
    String id,
    Map<String, dynamic> body,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/batches',
      body,
    ),
  );

  /// Desk: `POST .../batches/{batchId}` (contract `UpdateBatchBody`).
  Future<Map<String, dynamic>> updateDeskBatch(
    String id,
    String batchId,
    Map<String, dynamic> body,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/batches/${Uri.encodeComponent(batchId)}',
      body,
    ),
  );

  /// Desk: `POST .../batches/{batchId}/invite`: a new invite code; the old one stops working.
  Future<Map<String, dynamic>> rotateDeskBatchInvite(
    String id,
    String batchId,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/batches/${Uri.encodeComponent(batchId)}/invite',
      <String, dynamic>{},
    ),
  );

  /// Desk: `POST .../seat-plans` (contract `CreateSeatPlanBody`), ADMIN only.
  Future<Map<String, dynamic>> createDeskSeatPlan(
    String id,
    Map<String, dynamic> body,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/seat-plans',
      body,
    ),
  );

  /// Desk: `POST .../seat-plans/{planId}/cancel`, ADMIN only.
  Future<Map<String, dynamic>> cancelDeskSeatPlan(
    String id,
    String planId,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/seat-plans/${Uri.encodeComponent(planId)}/cancel',
      null,
    ),
  );

  /// Desk: `POST .../admins` (contract `AddInstitutionAdminBody`), ADMIN only.
  Future<Map<String, dynamic>> addDeskInstitutionAdmin(
    String id,
    String email,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/admins',
      {'email': email},
    ),
  );

  /// Desk: `POST .../admins/{userId}/remove`, ADMIN only.
  Future<Map<String, dynamic>> removeDeskInstitutionAdmin(
    String id,
    String userId,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/admins/${Uri.encodeComponent(userId)}/remove',
      null,
    ),
  );

  /// Desk: `POST .../seats/{seatId}/remove`.
  Future<Map<String, dynamic>> removeDeskSeat(
    String id,
    String seatId,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/seats/${Uri.encodeComponent(seatId)}/remove',
      null,
    ),
  );

  /// Desk: `GET .../batches/{batchId}/progress` (contract `BatchProgress`): consented learners only.
  Future<Map<String, dynamic>> deskBatchProgress(
    String id,
    String batchId,
  ) async => _map(
    await _get(
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/batches/${Uri.encodeComponent(batchId)}/progress',
    ),
  );

  /// Desk: `GET .../batches/{batchId}/export` (contract `BatchProgressExport`): plain-text CSV.
  Future<Map<String, dynamic>> exportDeskBatchProgress(
    String id,
    String batchId,
  ) async => _map(
    await _get(
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/batches/${Uri.encodeComponent(batchId)}/export',
    ),
  );

  Future<Map<String, dynamic>> getPost(String id) async =>
      _map(await _get('/v1/posts/${Uri.encodeComponent(id)}'));

  Future<void> deletePost(String id) async =>
      _write('DELETE', '/v1/posts/${Uri.encodeComponent(id)}', null);

  Future<Map<String, dynamic>> likePost(String id, bool on) async => _map(
    await _write('POST', '/v1/posts/${Uri.encodeComponent(id)}/like', {
      'on': on,
    }),
  );

  Future<Map<String, dynamic>> savePost(String id, bool on) async => _map(
    await _write('POST', '/v1/posts/${Uri.encodeComponent(id)}/save', {
      'on': on,
    }),
  );

  Future<Map<String, dynamic>> repost(String id) async => _map(
    await _write('POST', '/v1/posts/${Uri.encodeComponent(id)}/repost', null),
  );

  /// `PATCH /v1/posts/{id}`: the author changes the text; the post comes back marked edited.
  Future<Map<String, dynamic>> editPost(String id, String body) async => _map(
    await _write('PATCH', '/v1/posts/${Uri.encodeComponent(id)}', {
      'body': body,
    }),
  );

  /// `GET /v1/boost/offer`: whether Boost is on, what it costs, and my Sparks.
  Future<Map<String, dynamic>> boostOffer() async =>
      _map(await _get('/v1/boost/offer'));

  /// `POST /v1/posts/{id}/boost`: spend Sparks to boost my own post.
  Future<Map<String, dynamic>> boostPost(String id) async => _map(
    await _write('POST', '/v1/posts/${Uri.encodeComponent(id)}/boost', null),
  );

  Future<Map<String, dynamic>> unrepost(String id) async => _map(
    await _write('DELETE', '/v1/posts/${Uri.encodeComponent(id)}/repost', null),
  );

  Future<Map<String, dynamic>> savedPosts({String? cursor}) async => _map(
    await _get(
      '/v1/me/saved-posts${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  Future<Map<String, dynamic>> comments(
    String postId, {
    String? cursor,
  }) async => _map(
    await _get(
      '/v1/posts/${Uri.encodeComponent(postId)}/comments${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  Future<Map<String, dynamic>> addComment(String postId, String body) async =>
      _map(
        await _write(
          'POST',
          '/v1/posts/${Uri.encodeComponent(postId)}/comments',
          {'body': body},
        ),
      );

  /// Replies under one top-level comment, oldest first. Asking with a reply's id returns its thread.
  Future<Map<String, dynamic>> replies(
    String commentId, {
    String? cursor,
  }) async => _map(
    await _get(
      '/v1/comments/${Uri.encodeComponent(commentId)}/replies${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  /// Reply to a comment or to a reply. It attaches to the top-level comment.
  Future<Map<String, dynamic>> addReply(String commentId, String body) async =>
      _map(
        await _write(
          'POST',
          '/v1/comments/${Uri.encodeComponent(commentId)}/replies',
          {'body': body},
        ),
      );

  /// Like or unlike a comment or reply. Answers with the server's count.
  Future<Map<String, dynamic>> likeComment(String id, bool on) async => _map(
    await _write('POST', '/v1/comments/${Uri.encodeComponent(id)}/like', {
      'on': on,
    }),
  );

  Future<void> deleteComment(String id) async =>
      _write('DELETE', '/v1/comments/${Uri.encodeComponent(id)}', null);

  Future<void> reportPost({
    required String targetKind,
    required String targetId,
    required String reason,
    String? note,
  }) async => _write('POST', '/v1/posts/report', {
    'targetKind': targetKind,
    'targetId': targetId,
    'reason': reason,
    'note': ?note,
  });

  Future<Map<String, dynamic>> follow(String userId, bool on) async => _map(
    await _write('POST', '/v1/people/${Uri.encodeComponent(userId)}/follow', {
      'on': on,
    }),
  );

  Future<Map<String, dynamic>> publicProfile(String userId) async =>
      _map(await _get('/v1/people/${Uri.encodeComponent(userId)}'));

  /// `GET /v1/people/{userId}/followers` (contract `PersonPage`): newest first, 20 at a time.
  Future<Map<String, dynamic>> listFollowers(
    String userId, {
    String? cursor,
  }) async => _map(
    await _get(
      '/v1/people/${Uri.encodeComponent(userId)}/followers${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  /// `GET /v1/people/{userId}/following` (contract `PersonPage`).
  Future<Map<String, dynamic>> listFollowing(
    String userId, {
    String? cursor,
  }) async => _map(
    await _get(
      '/v1/people/${Uri.encodeComponent(userId)}/following${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  /// `GET /v1/search` (contract `SearchResult`). [type]: all | people | posts.
  Future<Map<String, dynamic>> search(
    String q, {
    String type = 'all',
  }) async => _map(
    await _get(
      '/v1/search?q=${Uri.encodeQueryComponent(q)}&type=${Uri.encodeQueryComponent(type)}',
    ),
  );

  // ------------------------------------------------------------------ users

  /// `GET /v1/app/version` (public): latest release, minimum version, notes and the download link.
  /// The update check: newest build, required build and notes for this install [channel] (`sideload` or `play`).
  Future<Map<String, dynamic>> appVersion({
    String platform = 'android',
    String channel = 'sideload',
  }) async => _map(
    await _get(
      '/v1/app/version?platform=${Uri.encodeQueryComponent(platform)}'
      '&channel=${Uri.encodeQueryComponent(channel)}',
    ),
  );

  Future<MeInfo> getMe() async => MeInfo.fromJson(_map(await _get('/v1/me')));

  Future<MeInfo> updateMe({
    bool? calmMode,
    bool? hideFromLeaderboards,
    String? nickname,
    String? avatarKey,
    bool? liteMode,
    bool clearLiteMode = false,
  }) async {
    final json = await _write('PATCH', '/v1/me', {
      'nickname': ?nickname,
      'avatarKey': ?avatarKey,
      'liteMode': ?liteMode,
      if (clearLiteMode) 'liteMode': null,
      'calmMode': ?calmMode,
      'hideFromLeaderboards': ?hideFromLeaderboards,
    });
    return MeInfo.fromJson(_map(json));
  }

  /// My Tamil Nadu district from `GET /v1/me` (null until chosen). Used for squads near you.
  Future<String?> myDistrict() async =>
      _map(await _get('/v1/me'))['district'] as String?;

  /// `PATCH /v1/me` with only the district.
  Future<void> setMyDistrict(String district) =>
      _write('PATCH', '/v1/me', {'district': district});

  Future<void> putProfile(ProfileAnswersInput answers) =>
      _write('PUT', '/v1/me/profile', answers.toJson());

  Future<ConsentNoticeInfo> getConsentNotice() async {
    final map = _map(await _get('/v1/consents/notice'));
    return ConsentNoticeInfo(
      version: '${map['version']}',
      purposes: [
        for (final p in asJsonList(map['purposes']))
          ConsentPurposeInfo(
            purpose: '${p['purpose']}',
            required: p['required'] == true,
            title: '${p['title']}',
            description: '${p['description']}',
          ),
      ],
    );
  }

  /// `GET /v1/me/consents`: the latest choice per purpose (wire value → granted).
  Future<Map<String, bool>> getMyConsents() async {
    final map = _map(await _get('/v1/me/consents'));
    return {
      for (final c in asJsonList(map['choices']))
        '${c['purpose']}': c['granted'] == true,
    };
  }

  /// [choices] maps purpose wire values (`core_service`, ...) to granted.
  Future<void> recordConsents(
    String noticeVersion,
    Map<String, bool> choices,
  ) => _write('POST', '/v1/me/consents', {
    'noticeVersion': noticeVersion,
    'choices': [
      for (final e in choices.entries) {'purpose': e.key, 'granted': e.value},
    ],
  });

  // ------------------------------------------------------------------ exams (§19.1)

  /// Pure computation: no Idempotency-Key, nothing stored. Under 18 → `UNDER_18`.
  /// [examCodes]: check only these exams (the learner's picks); empty = every published exam.
  /// Returns the contract `EligibilityResult` JSON.
  Future<Map<String, dynamic>> checkEligibility(
    ProfileAnswersInput answers, {
    List<String> examCodes = const [],
  }) async => _map(
    await _call(
      'POST',
      '/v1/eligibility/check',
      body: {
        ...answers.toJson(),
        if (examCodes.isNotEmpty) 'examCodes': examCodes,
      },
      idempotent: false,
    ),
  );

  Future<MyExams> getMyExams() async {
    final json = _map(await _get('/v1/me/exams'));
    final main = json['main'];
    return MyExams(
      mainCode: main is Map ? main['code'] as String? : null,
      mainName: main is Map ? main['name'] as String? : null,
      otherCodes: [
        for (final o in asJsonList(json['others']))
          if (o['code'] is String) o['code'] as String,
      ],
    );
  }

  Future<void> putMyExams(String mainExamCode, List<String> otherExamCodes) =>
      _write('PUT', '/v1/me/exams', {
        'mainExamCode': mainExamCode,
        'otherExamCodes': otherExamCodes,
      });

  // ------------------------------------------------------------------ study (§5.1, §10.6)

  /// Contract `StudyMap` JSON.
  Future<Map<String, dynamic>> getStudyMap(String examCode) async =>
      _map(await _get('/v1/exams/${Uri.encodeComponent(examCode)}/study-map'));

  /// Contract `Lesson` JSON.
  Future<Map<String, dynamic>> getLesson(String topicId) async =>
      _map(await _get('/v1/topics/${Uri.encodeComponent(topicId)}/lesson'));

  // ------------------------------------------------------------------ offline sync (§39)

  /// `POST /v1/sync/study-actions` (contract `SyncBatchBody` → `SyncBatchResult` JSON). The caller owns the
  /// [idempotencyKey] so a retried batch reuses it (§34.3).
  Future<Map<String, dynamic>> syncStudyActions(
    Map<String, Object> body, {
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/sync/study-actions',
      body: body,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `GET /v1/content/packs?examCode=` (contract `ContentPackList` JSON).
  Future<Map<String, dynamic>> listContentPacks(String examCode) async => _map(
    await _get(
      '/v1/content/packs?examCode=${Uri.encodeQueryComponent(examCode)}',
    ),
  );

  // ------------------------------------------------------------------ exam hall (§10.6, INT-002-S10/S11)

  /// `GET /v1/exams/{code}/structure` (contract `ExamStructure` JSON): papers carry the answer mode.
  Future<Map<String, dynamic>> getExamStructure(String examCode) async =>
      _map(await _get('/v1/exams/${Uri.encodeComponent(examCode)}/structure'));

  /// `GET /v1/mocks?examCode=` (contract `MockList` JSON).
  Future<Map<String, dynamic>> listMocks(String examCode) async => _map(
    await _get('/v1/mocks?examCode=${Uri.encodeQueryComponent(examCode)}'),
  );

  /// `GET /v1/state-mock-sunday?examCode=` (contract `StateMockInfo` JSON).
  Future<Map<String, dynamic>> getStateMockSunday(
    String examCode,
  ) async => _map(
    await _get(
      '/v1/state-mock-sunday?examCode=${Uri.encodeQueryComponent(examCode)}',
    ),
  );

  /// `POST /v1/mocks/{id}/attempts` (contract `StartMockBody` → `MockAttemptState`). The caller owns the key
  /// so a retried start resumes the same attempt (§34.3).
  Future<Map<String, dynamic>> startMockAttempt(
    String mockId, {
    String? mode,
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/mocks/${Uri.encodeComponent(mockId)}/attempts',
      body: {'mode': ?mode},
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `GET /v1/mocks/{id}/brief` (contract `MockBrief`): rules and timing before Start. No questions, no attempt.
  Future<Map<String, dynamic>> getMockBrief(String mockId) async =>
      _map(await _get('/v1/mocks/${Uri.encodeComponent(mockId)}/brief'));

  /// `GET /v1/mock-attempts/{id}` (contract `MockAttemptState`).
  Future<Map<String, dynamic>> getMockAttempt(String attemptId) async =>
      _map(await _get('/v1/mock-attempts/${Uri.encodeComponent(attemptId)}'));

  /// `PUT /v1/mock-attempts/{id}/answers` (contract `SaveMockAnswersBody` → `MockAnswersSaved`).
  Future<Map<String, dynamic>> saveMockAnswers(
    String attemptId,
    Map<String, Object> body, {
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'PUT',
      '/v1/mock-attempts/${Uri.encodeComponent(attemptId)}/answers',
      body: body,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `POST /v1/mock-attempts/{id}/submit` (contract `MockReport`).
  Future<Map<String, dynamic>> submitMockAttempt(
    String attemptId, {
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/mock-attempts/${Uri.encodeComponent(attemptId)}/submit',
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `GET /v1/mock-attempts/{id}/report` (contract `MockReport`).
  Future<Map<String, dynamic>> getMockReport(String attemptId) async => _map(
    await _get('/v1/mock-attempts/${Uri.encodeComponent(attemptId)}/report'),
  );

  // ------------------------------------------------------------------ mastery (§5.1, INT-002-S01..S04, BOLT-0017)

  /// `GET /v1/me/topic-states?examCode=` (contract `TopicStatePage` JSON): `nextCheck` per lamp.
  Future<Map<String, dynamic>> listMyTopicStates(String examCode) async => _map(
    await _get(
      '/v1/me/topic-states?examCode=${Uri.encodeQueryComponent(examCode)}&limit=500',
    ),
  );

  /// `GET /v1/me/learning-path?examCode=` (contract `LearningPath` JSON): topics in order with lock state.
  Future<Map<String, dynamic>> getMyLearningPath(String examCode) async => _map(
    await _get(
      '/v1/me/learning-path?examCode=${Uri.encodeQueryComponent(examCode)}',
    ),
  );

  /// `POST /v1/topics/{topicId}/lesson-complete` (contract `LessonCompleteBody` → `TopicState` JSON). The caller owns the key.
  Future<Map<String, dynamic>> completeLesson(
    String topicId, {
    required String via,
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/topics/${Uri.encodeComponent(topicId)}/lesson-complete',
      body: {'via': via},
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `GET /v1/me/relight-queue` (contract `RelightQueue` JSON).
  Future<Map<String, dynamic>> getRelightQueue() async =>
      _map(await _get('/v1/me/relight-queue'));

  /// `POST /v1/topics/{topicId}/checks` (contract `StartCheckBody` → `TopicCheck` JSON). The caller owns the key.
  Future<Map<String, dynamic>> startTopicCheck(
    String topicId, {
    required String kind,
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/topics/${Uri.encodeComponent(topicId)}/checks',
      body: {'kind': kind},
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `POST /v1/checks/{checkId}/submit` (contract `SubmitCheckBody` → `CheckResult` JSON).
  Future<Map<String, dynamic>> submitTopicCheck(
    String checkId,
    List<Map<String, Object>> answers, {
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/checks/${Uri.encodeComponent(checkId)}/submit',
      body: {'answers': answers},
      idempotencyKey: idempotencyKey,
    ),
  );

  // ------------------------------------------------------------------ practice (§10.6, §11, INT-002-S06..S09, BOLT-0017)

  /// `POST /v1/practice/sessions` (contract `StartPracticeBody` → `PracticeSession` JSON).
  Future<Map<String, dynamic>> startPracticeSession(
    Map<String, Object> body, {
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/practice/sessions',
      body: body,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `POST /v1/practice/sessions/{id}/answers` (contract `PracticeAnswerBody` → `PracticeAnswerResult` JSON).
  /// The key is the answer's `clientActionId`, the same id the outbox uses (§39).
  Future<Map<String, dynamic>> answerPracticeQuestion(
    String sessionId,
    Map<String, Object> body, {
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/practice/sessions/${Uri.encodeComponent(sessionId)}/answers',
      body: body,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `GET /v1/me/practice/usage` (contract `PracticeUsage` JSON).
  Future<Map<String, dynamic>> getPracticeUsage() async =>
      _map(await _get('/v1/me/practice/usage'));

  /// `GET /v1/me/limits` (contract `MyLimits` JSON): the free plan caps and my usage.
  Future<Map<String, dynamic>> getMyLimits() async =>
      _map(await _get('/v1/me/limits'));

  /// `GET /v1/me/practice/trend` (contract `PracticeTrend` JSON): 8 IST weeks, oldest first.
  Future<Map<String, dynamic>> getPracticeTrend() async =>
      _map(await _get('/v1/me/practice/trend'));

  /// `GET /v1/me/mock-attempts` (contract `MockAttemptPage` JSON), newest first.
  Future<Map<String, dynamic>> listMyMockAttempts({String? cursor}) async =>
      _map(await _get('/v1/me/mock-attempts${_query({'cursor': cursor})}'));

  /// `GET /v1/me/mistakes` (contract `MistakePage` JSON).
  Future<Map<String, dynamic>> listMyMistakes({String? cursor}) async => _map(
    await _get(
      '/v1/me/mistakes${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  /// `GET /v1/me/drills` (contract `ConceptDrillList` JSON).
  Future<Map<String, dynamic>> listMyDrills() async =>
      _map(await _get('/v1/me/drills'));

  /// `GET /v1/pyq/facets?examCode=` (contract `PyqFacets` JSON).
  Future<Map<String, dynamic>> getPyqFacets(String examCode) async => _map(
    await _get('/v1/pyq/facets?examCode=${Uri.encodeQueryComponent(examCode)}'),
  );

  /// `GET /v1/pyq` (contract `PyqPage` JSON), cursor-paginated (§37).
  Future<Map<String, dynamic>> searchPyqs(
    String examCode, {
    int? year,
    String? subjectCode,
    int? difficulty,
    String? cursor,
    int limit = 20,
  }) async {
    final q = <String, String>{
      'examCode': examCode,
      'year': ?year?.toString(),
      'subjectCode': ?subjectCode,
      'difficulty': ?difficulty?.toString(),
      'cursor': ?cursor,
      'limit': '$limit',
    };
    return _map(await _get('/v1/pyq?${Uri(queryParameters: q).query}'));
  }

  /// `POST /v1/questions/{id}/reports` (contract `QuestionReportBody` → `QuestionReportAck`, §19.4 Q34).
  Future<void> reportQuestion(
    String questionId, {
    required int questionVersion,
    required String reason,
  }) => _write(
    'POST',
    '/v1/questions/${Uri.encodeComponent(questionId)}/reports',
    {'questionVersion': questionVersion, 'reason': reason},
  );

  // ------------------------------------------------------------------ plan (§10.6 Today, INT-002-S12/S13)

  /// `GET /v1/me/today` (contract `TodayScreen` JSON).
  Future<Map<String, dynamic>> getToday() async =>
      _map(await _get('/v1/me/today'));

  /// `GET /v1/me/plan/days?from=&to=` (contract `PlanDays` JSON). Dates are IST `YYYY-MM-DD`.
  Future<Map<String, dynamic>> getPlanDays(
    String from,
    String to,
  ) async => _map(
    await _get(
      '/v1/me/plan/days?${Uri(queryParameters: {'from': from, 'to': to}).query}',
    ),
  );

  /// `POST /v1/me/plan/rebalance` (contract `Plan` JSON). The caller owns the key (§34.3).
  Future<Map<String, dynamic>> rebalancePlan({
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/me/plan/rebalance',
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `PUT /v1/me/plan` (contract `PutPlanBody` → `Plan` JSON). The caller owns the key (§34.3).
  Future<Map<String, dynamic>> putPlan(
    Map<String, Object> body, {
    required String idempotencyKey,
  }) async => _map(
    await _call(
      'PUT',
      '/v1/me/plan',
      body: body,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `PUT /v1/me/exams` with the chosen attempt cycle per exam code (contract `UserExamsBody.attemptCycles`, R2).
  Future<void> putMyExamsWithCycles(
    String mainExamCode,
    List<String> otherExamCodes,
    Map<String, String> attemptCycles,
  ) => _write('PUT', '/v1/me/exams', {
    'mainExamCode': mainExamCode,
    'otherExamCodes': otherExamCodes,
    'attemptCycles': attemptCycles,
  });

  // ------------------------------------------------------------------ readiness (INT-002-S14/S15)

  /// `GET /v1/me/readiness?examCode=` (contract `ReadinessMeter` JSON).
  Future<Map<String, dynamic>> getReadiness(String examCode) async => _map(
    await _get(
      '/v1/me/readiness?examCode=${Uri.encodeQueryComponent(examCode)}',
    ),
  );

  /// `GET /v1/me/sunday-reports` (contract `SundayReportPage` JSON).
  Future<Map<String, dynamic>> listSundayReports({
    String? cursor,
  }) async => _map(
    await _get(
      '/v1/me/sunday-reports${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  /// `GET /v1/me/sunday-reports/{id}` (contract `SundayReport` JSON).
  Future<Map<String, dynamic>> getSundayReport(String reportId) async => _map(
    await _get('/v1/me/sunday-reports/${Uri.encodeComponent(reportId)}'),
  );

  // ------------------------------------------------------------------ alerts (INT-002-S16/S17)

  /// `GET /v1/me/exam-alerts` (contract `ExamAlertPage` JSON).
  Future<Map<String, dynamic>> listMyExamAlerts({String? cursor}) async => _map(
    await _get(
      '/v1/me/exam-alerts${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  /// `GET /v1/me/notices?all=true` (contract `NoticePage` JSON): the in-app inbox, newest first, every kind
  /// (new_follower, nudge, milestone).
  Future<Map<String, dynamic>> listMyNotices({String? cursor}) async => _map(
    await _get(
      '/v1/me/notices?all=true${cursor == null ? '' : '&cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  /// `POST /v1/me/notices/read` (contract `NoticesRead` JSON).
  Future<Map<String, dynamic>> markNoticesRead() async =>
      _map(await _write('POST', '/v1/me/notices/read', null));

  /// `GET /v1/me/alert-settings` (contract `AlertSettings` JSON).
  Future<Map<String, dynamic>> getAlertSettings() async =>
      _map(await _get('/v1/me/alert-settings'));

  /// `PUT /v1/me/alert-settings` (contract `PutAlertSettingsBody` → `AlertSettings` JSON).
  Future<Map<String, dynamic>> putAlertSettings(
    Map<String, Object> body,
  ) async => _map(
    await _call('PUT', '/v1/me/alert-settings', body: body, idempotent: true),
  );

  /// `POST /v1/me/push-tokens` (contract `RegisterPushTokenBody` → `PushTokenAck`).
  Future<void> registerPushToken({
    required String deviceId,
    required String platform,
    required String token,
  }) => _write('POST', '/v1/me/push-tokens', {
    'deviceId': deviceId,
    'platform': platform,
    'token': token,
  });

  /// `DELETE /v1/me/push-tokens/{deviceId}` (logout removes this device's token).
  Future<void> deletePushToken(String deviceId) => _write(
    'DELETE',
    '/v1/me/push-tokens/${Uri.encodeComponent(deviceId)}',
    null,
  );

  // ------------------------------------------------------------------ engagement (release 2.3)

  /// `GET /v1/me/next`: the best next action, two alternatives and a two-minute option, each with a reason.
  /// Callers fall back to working it out on the phone when the route is not live yet (404).
  Future<Map<String, dynamic>> getMyNext() async =>
      _map(await _get('/v1/me/next'));

  /// `POST /v1/me/events`: a batch of consented product events. The server drops events of minors and
  /// of anyone without the product-research consent, whatever the phone sends.
  Future<void> sendAnalyticsEvents(List<Map<String, Object?>> events) async {
    await _write('POST', '/v1/me/events', {'events': events});
  }

  /// `POST /v1/me/milestones/check` (contract `MilestoneCheck` JSON): call after a finished activity. Records
  /// milestones reached (Points only, once each) and, once per IST day, the published surprise bonus.
  Future<Map<String, dynamic>> checkMilestones() async =>
      _map(await _write('POST', '/v1/me/milestones/check', null));

  /// `GET /v1/rewards/surprise-odds` (contract `SurpriseOdds` JSON): the published odds of the surprise bonus.
  Future<Map<String, dynamic>> getSurpriseOdds() async =>
      _map(await _get('/v1/rewards/surprise-odds'));

  /// `GET /v1/me/analytics-consent` (contract `AnalyticsConsent` JSON): the analytics switch and its wording.
  Future<Map<String, dynamic>> getAnalyticsConsent() async =>
      _map(await _get('/v1/me/analytics-consent'));

  /// `PUT /v1/me/analytics-consent`: turn product analytics on or off. Under-18 accounts get 403 on `true`.
  Future<Map<String, dynamic>> putAnalyticsConsent({
    required bool granted,
  }) async => _map(
    await _call(
      'PUT',
      '/v1/me/analytics-consent',
      body: {'granted': granted},
      idempotent: true,
    ),
  );

  /// `GET /v1/me/export`: a copy of the learner's own data (DPDP right to access).
  Future<Map<String, dynamic>> exportMyData() async =>
      _map(await _get('/v1/me/export'));

  // ------------------------------------------------------------------ economy: XP, Points, trophies (BOLT-0113)

  /// `GET /v1/me/progress` (contract `MyProgress` JSON).
  Future<Map<String, dynamic>> getMyProgress() async =>
      _map(await _get('/v1/me/progress'));

  /// `GET /v1/me/trophies` (contract `TrophyList` JSON): the catalogue with my real progress.
  Future<Map<String, dynamic>> listMyTrophies() async =>
      _map(await _get('/v1/me/trophies'));

  /// `POST /v1/me/trophies/seen` (contract `TrophiesSeen` JSON): the unlock celebration was shown.
  Future<Map<String, dynamic>> markTrophiesSeen() async =>
      _map(await _write('POST', '/v1/me/trophies/seen', null));

  /// `POST /v1/me/check-in` (contract `CheckInResult` JSON). Once per IST day.
  Future<Map<String, dynamic>> checkIn() async =>
      _map(await _write('POST', '/v1/me/check-in', null));

  /// `GET /v1/me/chest` (contract `ChestState` JSON): today's daily chest and its odds.
  Future<Map<String, dynamic>> getChest() async =>
      _map(await _get('/v1/me/chest'));

  /// `POST /v1/me/chest/open` (contract `ChestState` JSON). Once per IST day; Points only.
  Future<Map<String, dynamic>> openChest() async =>
      _map(await _write('POST', '/v1/me/chest/open', null));

  /// `GET /v1/leaderboard/weekly` (contract `WeeklyLeaderboard` JSON).
  Future<Map<String, dynamic>> getWeeklyLeaderboard() async =>
      _map(await _get('/v1/leaderboard/weekly'));

  /// `PUT /v1/me/leaderboard-opt-in` (contract `LeaderboardOptIn` JSON).
  Future<Map<String, dynamic>> putLeaderboardOptIn(bool optIn) async =>
      _map(await _write('PUT', '/v1/me/leaderboard-opt-in', {'optIn': optIn}));

  // ------------------------------------------------------------------ games: Daily Spin, Confidence Duel (BOLT-0115)

  /// `GET /v1/games/rules` (contract `GameRules` JSON): odds, scoring, limits.
  Future<Map<String, dynamic>> getGameRules() async =>
      _map(await _get('/v1/games/rules'));

  /// `GET /v1/games/daily-spin` (contract `DailySpinState` JSON).
  Future<Map<String, dynamic>> getDailySpin() async =>
      _map(await _get('/v1/games/daily-spin'));

  /// `POST /v1/games/daily-spin` (contract `DailySpinResult` JSON). The server draws.
  Future<Map<String, dynamic>> spinDailySpin() async =>
      _map(await _write('POST', '/v1/games/daily-spin', null));

  /// `GET /v1/games/confidence-duel?examCode=` (contract `ConfidenceDuel` JSON).
  Future<Map<String, dynamic>> startConfidenceDuel(
    String examCode,
  ) async => _map(
    await _get(
      '/v1/games/confidence-duel?examCode=${Uri.encodeQueryComponent(examCode)}',
    ),
  );

  /// `POST /v1/games/confidence-duel/{duelId}/submit` (contract `DuelResult` JSON).
  Future<Map<String, dynamic>> submitConfidenceDuel(
    String duelId,
    List<Map<String, Object>> answers,
  ) async => _map(
    await _write(
      'POST',
      '/v1/games/confidence-duel/${Uri.encodeComponent(duelId)}/submit',
      {'answers': answers},
    ),
  );

  // ------------------------------------------------------------------ games: Flame Dash (R31)

  /// `GET /v1/games/flame-dash?examCode=` (contract `FlameDashState` JSON).
  Future<Map<String, dynamic>> getFlameDash(String examCode) async => _map(
    await _get(
      '/v1/games/flame-dash?examCode=${Uri.encodeQueryComponent(examCode)}',
    ),
  );

  /// `POST /v1/games/flame-dash/start` (contract `FlameDashCourse` JSON). No answers in the course.
  Future<Map<String, dynamic>> startFlameDash(
    String examCode, {
    bool practice = false,
  }) async => _map(
    await _write('POST', '/v1/games/flame-dash/start', {
      'examCode': examCode,
      'practice': practice,
    }),
  );

  /// `POST /v1/games/flame-dash/submit` or `/practice` (contract `FlameDashResult` JSON). The server scores.
  Future<Map<String, dynamic>> submitFlameDash(
    String examCode,
    String digest,
    List<Map<String, Object>> choices, {
    bool practice = false,
  }) async => _map(
    await _write(
      'POST',
      practice
          ? '/v1/games/flame-dash/practice'
          : '/v1/games/flame-dash/submit',
      {'examCode': examCode, 'digest': digest, 'choices': choices},
    ),
  );

  /// `PUT /v1/games/flame-dash/board` (contract `FlameDashBoardOptIn` JSON).
  Future<Map<String, dynamic>> putFlameDashBoard(bool optIn) async =>
      _map(await _write('PUT', '/v1/games/flame-dash/board', {'optIn': optIn}));

  // ------------------------------------------------------------------ Desk: exam changes (§20.2, OPS / ADMIN)

  /// `GET /v1/desk/exam-changes?status=` (contract `ExamChangePage`).
  Future<Map<String, dynamic>> deskExamChanges({
    String status = 'pending',
    String? cursor,
  }) async => _map(
    await _get(
      '/v1/desk/exam-changes?${Uri(queryParameters: {'status': status, 'cursor': ?cursor}).query}',
    ),
  );

  /// `POST /v1/desk/exam-changes/{id}/approve` (contract `ApproveExamChangeBody`).
  Future<Map<String, dynamic>> deskApproveExamChange(
    String changeId,
    Map<String, Object> body,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/exam-changes/${Uri.encodeComponent(changeId)}/approve',
      body,
    ),
  );

  /// `POST /v1/desk/exam-changes/{id}/reject` (contract `RejectExamChangeBody`).
  Future<Map<String, dynamic>> deskRejectExamChange(
    String changeId,
    String reason,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/exam-changes/${Uri.encodeComponent(changeId)}/reject',
      {'reason': reason},
    ),
  );

  // ------------------------------------------------------------------ Stall: expo challenge + sticker codes (BOLT-0112)

  /// `GET /v1/expo/challenge` (contract `ExpoChallenge`). Never carries answers.
  Future<Map<String, dynamic>> startExpoChallenge() async =>
      _map(await _get('/v1/expo/challenge'));

  /// `POST /v1/expo/challenge/{id}/submit` (contract `SubmitExpoChallengeBody` -> `ExpoChallengeResult`).
  /// Each answer: `{questionId, optionId (null = no answer), ms}`.
  /// Pass the same [idempotencyKey] on a retry so the server scores the attempt once; a fresh key is
  /// used when it is null.
  Future<Map<String, dynamic>> submitExpoChallenge(
    String challengeId,
    List<Map<String, Object?>> answers, {
    String? idempotencyKey,
    int? leftApp,
    int? screenCaptures,
  }) async => _map(
    await _call(
      'POST',
      '/v1/expo/challenge/${Uri.encodeComponent(challengeId)}/submit',
      body: {
        'answers': answers,
        'leftApp': ?leftApp,
        'screenCaptures': ?screenCaptures,
      },
      idempotent: true,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// A fresh Idempotency-Key for a write the caller may retry.
  String newIdempotencyKey() => _newKey();

  /// `GET /v1/me/sticker-code` (contract `MyStickerCode`): `{code: String?, redeemed: bool}`.
  Future<Map<String, dynamic>> getMyStickerCode() async =>
      _map(await _get('/v1/me/sticker-code'));

  /// `GET /v1/expo/checklist` (contract `ExpoChecklist`, D-2026-11-30-10): both steps, the server-written
  /// share text and the sticker code once both steps are done (the server issues it here).
  Future<Map<String, dynamic>> getExpoChecklist() async =>
      _map(await _get('/v1/expo/checklist'));

  /// `POST /v1/expo/share-result` (contract `ShareExpoResultBody` -> `ExpoChecklist`): posts the passed result
  /// to my feed with an optional own [line]. Throws `EXPO_CHALLENGE_NOT_PASSED`, `VALIDATION_FAILED` or
  /// `FEED_RESTRICTED`.
  Future<Map<String, dynamic>> shareExpoResult({
    String? line,
    String? idempotencyKey,
  }) async => _map(
    await _call(
      'POST',
      '/v1/expo/share-result',
      body: {'line': ?line},
      idempotent: true,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// `GET /v1/desk/admin/staff` (contract `StaffList`): everyone with a Desk role. ADMIN only.
  Future<Map<String, dynamic>> listStaff() async =>
      _map(await _get('/v1/desk/admin/staff'));

  /// `POST /v1/desk/admin/staff/lookup` (contract `StaffLookup`): find an existing account by exact email before giving it
  /// a role. ADMIN only. No Idempotency-Key: it changes nothing. Returns `{found, userId, email, roles, canHoldStaffRole}`.
  Future<Map<String, dynamic>> lookupStaffByEmail(String email) async => _map(
    await _call('POST', '/v1/desk/admin/staff/lookup', body: {'email': email}),
  );

  /// `POST /v1/desk/admin/staff/grant`: give a Desk role to an existing account. ADMIN only. [reason] (10 to 300
  /// characters) is required for ADMIN (`REASON_REQUIRED`). Never creates an account (`USER_NOT_FOUND`).
  Future<bool> grantStaffRole(
    String email,
    String role, {
    String? reason,
  }) async =>
      _map(
        await _write('POST', '/v1/desk/admin/staff/grant', {
          'email': email,
          'role': role,
          'reason': ?reason,
        }),
      )['changed'] ==
      true;

  /// `POST /v1/desk/admin/staff/reset-authenticator`: the person sets up a new authenticator at next sign-in.
  Future<void> resetStaffAuthenticator(String userId) => _write(
    'POST',
    '/v1/desk/admin/staff/reset-authenticator',
    {'userId': userId},
  );

  /// `POST /v1/desk/admin/staff/revoke`: take a Desk role away. [reason] (10 to 300 characters) is required for ADMIN.
  /// Throws `LAST_ADMIN` for the last Admin and `SELF_LOCKOUT` for your own Admin role.
  Future<bool> revokeStaffRole(
    String userId,
    String role, {
    String? reason,
  }) async =>
      _map(
        await _write('POST', '/v1/desk/admin/staff/revoke', {
          'userId': userId,
          'role': role,
          'reason': ?reason,
        }),
      )['changed'] ==
      true;

  /// `GET /v1/desk/expo/questions` (contract `ExpoQuestionList`): the Expo Challenge bank, optionally one set.
  /// OPS, ADMIN or PUBLISHER.
  Future<Map<String, dynamic>> listExpoQuestions({String? setName}) async =>
      _map(
        await _get('/v1/desk/expo/questions${_query({'setName': setName})}'),
      );

  /// `POST /v1/desk/expo/questions` (contract `ExpoQuestionInput` -> `ExpoQuestion`): create or edit one
  /// question. Throws `VALIDATION_FAILED` with the field that needs fixing.
  Future<Map<String, dynamic>> saveExpoQuestion(
    Map<String, Object?> body,
  ) async => _map(await _write('POST', '/v1/desk/expo/questions', body));

  /// `GET /v1/desk/stall` (contract `StallStats`): stall counts and this week's board. OPS, ADMIN, SUPPORT_AGENT.
  Future<Map<String, dynamic>> getStallStats() async =>
      _map(await _get('/v1/desk/stall'));

  /// `GET /v1/desk/sticker-codes/{code}` (contract `StickerCodeLookup`): the code's checklist ticks and the
  /// post by display name, before redeeming. Throws `STICKER_CODE_NOT_FOUND`.
  Future<Map<String, dynamic>> deskLookupStickerCode(String code) async => _map(
    await _get('/v1/desk/sticker-codes/${Uri.encodeComponent(code.trim())}'),
  );

  /// `POST /v1/desk/sticker-codes/redeem` (OPS, ADMIN, SUPPORT_AGENT). Throws `STICKER_CODE_NOT_FOUND` or
  /// `STICKER_CODE_ALREADY_REDEEMED`.
  Future<Map<String, dynamic>> deskRedeemStickerCode(String code) async => _map(
    await _write('POST', '/v1/desk/sticker-codes/redeem', {'code': code}),
  );

  // ---------------------------------------------------------- Review Desk (BOLT-0126), REVIEWER or ADMIN

  String _query(Map<String, Object?> q) {
    final parts = [
      for (final e in q.entries)
        if (e.value != null && '${e.value}'.isNotEmpty)
          '${e.key}=${Uri.encodeQueryComponent('${e.value}')}',
    ];
    return parts.isEmpty ? '' : '?${parts.join('&')}';
  }

  /// `GET /v1/desk/review/summary`
  Future<Map<String, dynamic>> reviewSummary() async =>
      _map(await _get('/v1/desk/review/summary'));

  /// `GET /v1/desk/review/queue`
  Future<Map<String, dynamic>> reviewQueue({
    String? kind,
    String? status,
    String? q,
    int offset = 0,
    int limit = 20,
  }) async => _map(
    await _get(
      '/v1/desk/review/queue${_query({'kind': kind, 'status': status, 'q': q, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `GET /v1/desk/review/questions/{id}`
  Future<Map<String, dynamic>> questionForReview(String id) async =>
      _map(await _get('/v1/desk/review/questions/$id'));

  /// `GET /v1/desk/review/lessons/{id}`
  Future<Map<String, dynamic>> lessonForReview(String id) async =>
      _map(await _get('/v1/desk/review/lessons/$id'));

  /// `POST /v1/desk/review/decisions`: verify, needs_changes or reject (the last two need a note).
  Future<Map<String, dynamic>> reviewDecide({
    required String kind,
    required String id,
    required String decision,
    String? note,
  }) async => _map(
    await _write('POST', '/v1/desk/review/decisions', {
      'kind': kind,
      'id': id,
      'decision': decision,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    }),
  );

  /// `GET /v1/desk/review/reports`
  Future<Map<String, dynamic>> reviewReports({
    String? status,
    int offset = 0,
    int limit = 20,
  }) async => _map(
    await _get(
      '/v1/desk/review/reports${_query({'status': status, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `POST /v1/desk/review/reports/{id}/status`
  Future<Map<String, dynamic>> setReportStatus(
    String id,
    String status,
  ) async => _map(
    await _write('POST', '/v1/desk/review/reports/$id/status', {
      'status': status,
    }),
  );

  // ---------------------------------------------------------- Studio (BOLT-0127), CREATOR or ADMIN

  /// `GET /v1/desk/studio/summary`
  Future<Map<String, dynamic>> studioSummary() async =>
      _map(await _get('/v1/desk/studio/summary'));

  /// `GET /v1/desk/studio/items`
  Future<Map<String, dynamic>> studioItems({
    String? status,
    int offset = 0,
    int limit = 20,
  }) async => _map(
    await _get(
      '/v1/desk/studio/items${_query({'status': status, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `GET /v1/desk/studio/topics`: topics of one exam for the editor.
  Future<List<Map<String, dynamic>>> studioTopics(String examCode) async {
    final m = _map(
      await _get('/v1/desk/studio/topics${_query({'examCode': examCode})}'),
    );
    return [
      for (final t in (m['topics'] as List? ?? const []))
        if (t is Map) t.cast<String, dynamic>(),
    ];
  }

  /// `GET /v1/desk/studio/questions/{id}`
  Future<Map<String, dynamic>> studioQuestion(String id) async =>
      _map(await _get('/v1/desk/studio/questions/$id'));

  /// `GET /v1/desk/studio/lessons/{id}`
  Future<Map<String, dynamic>> studioLesson(String id) async =>
      _map(await _get('/v1/desk/studio/lessons/$id'));

  /// `POST /v1/desk/studio/questions`: create (no id) or edit a draft; submit sends it for review.
  Future<Map<String, dynamic>> studioSaveQuestion(
    Map<String, Object> draft, {
    String? id,
    bool submit = false,
  }) async => _map(
    await _write('POST', '/v1/desk/studio/questions', {
      'id': ?id,
      'draft': draft,
      'submit': submit,
    }),
  );

  /// `POST /v1/desk/studio/lessons`
  Future<Map<String, dynamic>> studioSaveLesson(
    Map<String, Object> draft, {
    String? id,
    bool submit = false,
  }) async => _map(
    await _write('POST', '/v1/desk/studio/lessons', {
      'id': ?id,
      'draft': draft,
      'submit': submit,
    }),
  );

  /// `POST /v1/desk/studio/submit`
  Future<Map<String, dynamic>> studioSubmit(String kind, String id) async =>
      _map(
        await _write('POST', '/v1/desk/studio/submit', {
          'kind': kind,
          'id': id,
        }),
      );

  /// `POST /v1/desk/studio/import`: up to 200 question drafts.
  Future<Map<String, dynamic>> studioImport(
    List<Map<String, Object>> questions,
  ) async => _map(
    await _write('POST', '/v1/desk/studio/import', {'questions': questions}),
  );

  // ---------------------------------------------------------- Support (BOLT-0128)

  /// `POST /v1/support/images` (contract `TicketImageUpload`): a signed URL for one Help photo. Upload the bytes
  /// with [putSignedUpload], then pass the returned `uploadId` in `imageIds` when sending.
  Future<Map<String, dynamic>> requestHelpImageUpload({
    required String contentType,
    required int bytes,
  }) async => _map(
    await _write('POST', '/v1/support/images', {
      'contentType': contentType,
      'bytes': bytes,
    }),
  );

  /// `POST /v1/support/tickets` (aspirant): ask for help, with up to 3 uploaded photos.
  Future<Map<String, dynamic>> openTicket({
    required String subject,
    required String category,
    required String body,
    List<String> imageIds = const [],
  }) async => _map(
    await _write('POST', '/v1/support/tickets', {
      'subject': subject,
      'category': category,
      'body': body,
      if (imageIds.isNotEmpty) 'imageIds': imageIds,
    }),
  );

  /// `GET /v1/support/tickets` (aspirant)
  Future<Map<String, dynamic>> myTickets() async =>
      _map(await _get('/v1/support/tickets'));

  /// `GET /v1/support/tickets/{id}` (aspirant)
  Future<Map<String, dynamic>> myTicket(String id) async =>
      _map(await _get('/v1/support/tickets/$id'));

  /// `POST /v1/support/tickets/{id}/replies` (aspirant)
  Future<Map<String, dynamic>> replyToMyTicket(
    String id,
    String body, {
    List<String> imageIds = const [],
  }) async => _map(
    await _write('POST', '/v1/support/tickets/$id/replies', {
      'body': body,
      if (imageIds.isNotEmpty) 'imageIds': imageIds,
    }),
  );

  /// `GET /v1/desk/support/summary`
  Future<Map<String, dynamic>> supportSummary() async =>
      _map(await _get('/v1/desk/support/summary'));

  /// `GET /v1/desk/support/tickets`
  Future<Map<String, dynamic>> supportInbox({
    String view = 'open',
    String? category,
    int offset = 0,
    int limit = 30,
  }) async => _map(
    await _get(
      '/v1/desk/support/tickets${_query({'view': view, 'category': category, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `GET /v1/desk/support/tickets/{id}`
  Future<Map<String, dynamic>> supportTicket(String id) async =>
      _map(await _get('/v1/desk/support/tickets/$id'));

  /// `POST /v1/desk/support/tickets/{id}/reveal-email` (audited)
  Future<String?> supportRevealEmail(String id) async =>
      _map(
            await _write(
              'POST',
              '/v1/desk/support/tickets/$id/reveal-email',
              null,
            ),
          )['email']
          as String?;

  /// `GET /v1/desk/users` (contract `DeskUserPage`). SUPPORT_AGENT, OPS or ADMIN. Never returns an email.
  Future<Map<String, dynamic>> deskUsers({
    String? q,
    String? track,
    String? plan,
    String? active,
    String sort = 'last_active',
    String? cursor,
    int limit = 25,
  }) async => _map(
    await _get(
      '/v1/desk/users${_query({'q': q, 'track': track, 'plan': plan, 'active': active, 'sort': sort, 'cursor': cursor, 'limit': limit})}',
    ),
  );

  /// `GET /v1/desk/users/{id}` (contract `DeskUserDetail`). Every view is audited on the server.
  Future<Map<String, dynamic>> deskUser(String id) async =>
      _map(await _get('/v1/desk/users/$id'));

  /// `POST /v1/desk/users/{id}/reveal-email` (audited, a reason is required)
  Future<String?> deskUserRevealEmail(String id, String reason) async =>
      _map(
            await _write('POST', '/v1/desk/users/$id/reveal-email', {
              'reason': reason,
            }),
          )['email']
          as String?;

  /// `POST /v1/desk/support/tickets/{id}/replies`
  Future<Map<String, dynamic>> supportReply(
    String id, {
    required String body,
    bool note = false,
    bool solve = false,
    String? savedReplyId,
  }) async => _map(
    await _write('POST', '/v1/desk/support/tickets/$id/replies', {
      'body': body,
      'note': note,
      'solve': solve,
      'savedReplyId': ?savedReplyId,
    }),
  );

  /// `POST /v1/desk/support/tickets/update`
  Future<int> supportUpdate(
    List<String> ids, {
    String? status,
    bool assignToMe = false,
    bool unassign = false,
    String? priority,
  }) async =>
      _map(
            await _write('POST', '/v1/desk/support/tickets/update', {
              'ids': ids,
              'status': ?status,
              if (assignToMe) 'assignToMe': true,
              if (unassign) 'unassign': true,
              'priority': ?priority,
            }),
          )['updated']
          as int? ??
      0;

  /// `GET /v1/desk/support/saved-replies`
  Future<List<Map<String, dynamic>>> savedReplies() async => [
    for (final r
        in (_map(await _get('/v1/desk/support/saved-replies'))['items']
                as List? ??
            const []))
      if (r is Map) r.cast<String, dynamic>(),
  ];

  /// `POST /v1/desk/support/saved-replies`
  Future<Map<String, dynamic>> saveSavedReply({
    String? id,
    required String title,
    required String category,
    required String body,
  }) async => _map(
    await _write('POST', '/v1/desk/support/saved-replies', {
      'id': ?id,
      'title': title,
      'category': category,
      'body': body,
    }),
  );

  /// `POST /v1/desk/support/saved-replies/{id}/delete`
  Future<void> deleteSavedReply(String id) =>
      _write('POST', '/v1/desk/support/saved-replies/$id/delete', null);

  // ---------------------------------------------------------- Moderation (BOLT-0129)

  /// `GET /v1/me/sanctions` (aspirant)
  Future<Map<String, dynamic>> mySanctions() async =>
      _map(await _get('/v1/me/sanctions'));

  /// `POST /v1/me/sanctions/{id}/appeal` (aspirant)
  Future<Map<String, dynamic>> appealSanction(
    String id,
    String message,
  ) async => _map(
    await _write('POST', '/v1/me/sanctions/$id/appeal', {'message': message}),
  );

  /// `GET /v1/desk/moderation/summary`
  Future<Map<String, dynamic>> moderationSummary() async =>
      _map(await _get('/v1/desk/moderation/summary'));

  /// `GET /v1/desk/moderation/cases`
  Future<Map<String, dynamic>> moderationCases({
    String tab = 'waiting',
    String scope = 'all',
    int offset = 0,
    int limit = 20,
  }) async => _map(
    await _get(
      '/v1/desk/moderation/cases${_query({'tab': tab, 'scope': scope, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `GET /v1/desk/feed` (MODERATOR, ADMIN): newest learner posts, read-only.
  Future<Map<String, dynamic>> deskFeed({
    String? cursor,
    int limit = 20,
    int? offset,
    String? from,
    String? to,
    String? kind,
    String? trackCode,
    String? status,
    String? author,
    String? q,
  }) async => _map(
    await _get(
      '/v1/desk/feed${_query({'cursor': cursor, 'limit': limit, 'offset': offset, 'from': from, 'to': to, 'kind': kind, 'trackCode': trackCode, 'status': status, 'author': author, 'q': q})}',
    ),
  );

  /// `POST /v1/desk/feed/hide`: files and decides a moderation "hide" case. Audited.
  Future<Map<String, dynamic>> deskFeedHide({
    required String targetKind,
    required String targetId,
    required String reasonShown,
    String? internalNote,
  }) async => _map(
    await _write('POST', '/v1/desk/feed/hide', {
      'targetKind': targetKind,
      'targetId': targetId,
      'reasonShown': reasonShown,
      if (internalNote != null && internalNote.trim().isNotEmpty)
        'internalNote': internalNote.trim(),
    }),
  );

  /// `GET /v1/desk/growth` (OPS, ADMIN): per-day counts for the last 30 days.
  Future<Map<String, dynamic>> deskGrowth() async =>
      _map(await _get('/v1/desk/growth'));

  /// `GET /v1/desk/moderation/cases/{id}`
  Future<Map<String, dynamic>> moderationCase(String id) async =>
      _map(await _get('/v1/desk/moderation/cases/$id'));

  /// `POST /v1/desk/moderation/cases/{id}/decide`
  Future<Map<String, dynamic>> moderationDecide(
    String id, {
    required String action,
    String? reasonShown,
    String? internalNote,
  }) async => _map(
    await _write('POST', '/v1/desk/moderation/cases/$id/decide', {
      'action': action,
      'reasonShown': ?reasonShown,
      if (internalNote != null && internalNote.trim().isNotEmpty)
        'internalNote': internalNote.trim(),
    }),
  );

  /// `GET /v1/desk/moderation/users/{id}`
  Future<Map<String, dynamic>> moderationUserRecord(String userId) async =>
      _map(await _get('/v1/desk/moderation/users/$userId'));

  /// `POST /v1/desk/moderation/lookup` (audited): user id for an email.
  Future<String> moderationLookup(String email) async =>
      '${_map(await _write('POST', '/v1/desk/moderation/lookup', {'email': email}))['userId']}';

  /// `POST /v1/desk/moderation/sanctions/{id}/lift`
  Future<void> moderationLift(String sanctionId, {String? note}) => _write(
    'POST',
    '/v1/desk/moderation/sanctions/$sanctionId/lift',
    {'note': ?note},
  );

  /// `GET /v1/desk/moderation/appeals`
  Future<Map<String, dynamic>> moderationAppeals({
    String? status,
    int offset = 0,
    int limit = 20,
  }) async => _map(
    await _get(
      '/v1/desk/moderation/appeals${_query({'status': status, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `POST /v1/desk/moderation/appeals/{id}/decide`
  Future<Map<String, dynamic>> moderationDecideAppeal(
    String id, {
    required String decision,
    String? note,
  }) async => _map(
    await _write('POST', '/v1/desk/moderation/appeals/$id/decide', {
      'decision': decision,
      'note': ?note,
    }),
  );

  // ---------------------------------------------------------- Ops and Admin (BOLT-0130)

  /// `GET /v1/desk/ops/summary`
  Future<Map<String, dynamic>> opsSummary() async =>
      _map(await _get('/v1/desk/ops/summary'));

  /// `GET /v1/desk/ops/alert-drafts`
  Future<List<Map<String, dynamic>>> alertDrafts({
    String status = 'waiting',
  }) async => [
    for (final d
        in (_map(
                  await _get(
                    '/v1/desk/ops/alert-drafts${_query({'status': status})}',
                  ),
                )['items']
                as List? ??
            const []))
      if (d is Map) d.cast<String, dynamic>(),
  ];

  /// `POST /v1/desk/ops/alert-drafts`
  Future<Map<String, dynamic>> createAlertDraft({
    required String examCode,
    required String kind,
    required String title,
    required String summary,
    required String officialUrl,
  }) async => _map(
    await _write('POST', '/v1/desk/ops/alert-drafts', {
      'examCode': examCode,
      'kind': kind,
      'title': title,
      'summary': summary,
      'officialUrl': officialUrl,
    }),
  );

  /// `POST /v1/desk/ops/alert-drafts/{id}/approve`: publishes; the author cannot.
  Future<Map<String, dynamic>> approveAlertDraft(String id) async =>
      _map(await _write('POST', '/v1/desk/ops/alert-drafts/$id/approve', null));

  /// `POST /v1/desk/ops/alert-drafts/{id}/discard`
  Future<Map<String, dynamic>> discardAlertDraft(String id) async =>
      _map(await _write('POST', '/v1/desk/ops/alert-drafts/$id/discard', null));

  /// `GET /v1/desk/ops/alerts`
  Future<List<Map<String, dynamic>>> sentAlerts() async => [
    for (final a
        in (_map(await _get('/v1/desk/ops/alerts'))['items'] as List? ??
            const []))
      if (a is Map) a.cast<String, dynamic>(),
  ];

  /// `GET /v1/desk/ops/distracting-apps`: every entry of the Focus blocking list, hidden ones too.
  Future<List<Map<String, dynamic>>> deskDistractingApps() async =>
      _items(await _get('/v1/desk/ops/distracting-apps'));

  /// `POST /v1/desk/ops/distracting-apps`: add or edit one entry (audited).
  Future<Map<String, dynamic>> saveDistractingApp({
    required String packageName,
    required String name,
    required String category,
    required bool defaultBlocked,
    bool? active,
  }) async => _map(
    await _write('POST', '/v1/desk/ops/distracting-apps', {
      'packageName': packageName,
      'name': name,
      'category': category,
      'defaultBlocked': defaultBlocked,
      'active': ?active,
    }),
  );

  /// `POST /v1/desk/ops/distracting-apps/remove` (audited).
  Future<void> removeDistractingApp(String packageName) => _write(
    'POST',
    '/v1/desk/ops/distracting-apps/remove',
    {'packageName': packageName},
  );

  /// `GET /v1/cosmetics`: the catalogue with what I own, what I have on, and my Points and Sparks.
  Future<Map<String, dynamic>> cosmetics() async =>
      _map(await _get('/v1/cosmetics'));

  /// `POST /v1/cosmetics/{key}/buy`: buy one item with the Points or Sparks its rule asks for. Safe to retry.
  Future<Map<String, dynamic>> buyCosmetic(String key) async => _map(
    await _write('POST', '/v1/cosmetics/${Uri.encodeComponent(key)}/buy', {}),
  );

  /// `POST /v1/cosmetics/equip`: put on an owned frame, skin, theme or Map skin; a null [key] takes it off.
  Future<Map<String, dynamic>> equipCosmetic(String kind, String? key) async =>
      _map(
        await _write('POST', '/v1/cosmetics/equip', {'kind': kind, 'key': key}),
      );

  /// `GET /v1/desk/cosmetics`: the whole catalogue for Desk, filtered and paged.
  Future<Map<String, dynamic>> deskCosmetics({
    String? kind,
    String? rule,
    bool? active,
    String? q,
    int page = 1,
    int pageSize = 25,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'pageSize': '$pageSize',
      'kind': ?kind,
      'rule': ?rule,
      if (active != null) 'active': '$active',
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
    };
    return _map(
      await _get('/v1/desk/cosmetics?${Uri(queryParameters: query).query}'),
    );
  }

  /// `POST /v1/desk/cosmetics`: add or edit one catalogue item (audited). [item] follows the contract's
  /// `SaveCosmeticBody`.
  Future<Map<String, dynamic>> saveCosmetic(Map<String, Object?> item) async =>
      _map(await _write('POST', '/v1/desk/cosmetics', item));

  /// `POST /v1/desk/cosmetics/artwork-ticket`: a short-lived signed Cloudinary upload for one item's artwork.
  Future<Map<String, dynamic>> cosmeticArtworkTicket(String key) async => _map(
    await _write('POST', '/v1/desk/cosmetics/artwork-ticket', {'key': key}),
  );

  /// Sends one artwork image straight to Cloudinary with the signed [ticket] from [cosmeticArtworkTicket], and returns
  /// the https link to save on the item. The signing secret never reaches the app.
  Future<String> uploadCosmeticArtwork(
    Map<String, dynamic> ticket,
    List<int> bytes,
    String filename,
  ) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ticket['uploadUrl']}'),
    );
    for (final e in ((ticket['fields'] as Map?) ?? const {}).entries) {
      request.fields['${e.key}'] = '${e.value}';
    }
    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: filename),
    );
    final http.Response response;
    try {
      response = await http.Response.fromStream(await request.send());
    } on Object {
      throw HmApiException.network();
    }
    if (response.statusCode != 200) {
      throw const HmApiException(
        'ARTWORK_UPLOAD_FAILED',
        'The image did not upload. Use a JPEG, PNG or WebP under 1.5 MB and try again.',
      );
    }
    final url = (jsonDecode(response.body) as Map)['secure_url'];
    if (url is! String) {
      throw const HmApiException(
        'ARTWORK_UPLOAD_FAILED',
        'The image did not upload. Try again.',
      );
    }
    return url;
  }

  /// `GET /v1/desk/sparks/overview`: read-only Sparks totals.
  Future<Map<String, dynamic>> deskSparksOverview() async =>
      _map(await _get('/v1/desk/sparks/overview'));

  /// `GET /v1/desk/sparks/ledger`: one learner's Sparks ledger by user id or email (audited, read-only).
  Future<Map<String, dynamic>> deskSparksLedger({
    String? userId,
    String? email,
  }) async => _map(
    await _get(
      '/v1/desk/sparks/ledger?${Uri(queryParameters: {'userId': ?userId, 'email': ?email}).query}',
    ),
  );

  /// `GET /v1/desk/ops/flags`
  Future<Map<String, dynamic>> listFlags() async =>
      _map(await _get('/v1/desk/ops/flags'));

  /// `POST /v1/desk/ops/flags` (ADMIN; money flags refused)
  Future<void> setFlag(String key, bool enabled) =>
      _write('POST', '/v1/desk/ops/flags', {'key': key, 'enabled': enabled});

  /// `POST /v1/desk/ops/switches`
  Future<void> setSwitch(String key, bool on, {String? reason}) => _write(
    'POST',
    '/v1/desk/ops/switches',
    {'key': key, 'on': on, 'reason': ?reason},
  );

  /// `GET /v1/desk/ops/settings` (contract `SettingsList`). OPS or ADMIN.
  Future<Map<String, dynamic>> listSettings() async =>
      _map(await _get('/v1/desk/ops/settings'));

  /// `POST /v1/desk/ops/settings` (ADMIN). [value] is an int or a String.
  Future<void> setSetting(String key, Object value) =>
      _write('POST', '/v1/desk/ops/settings', {'key': key, 'value': value});

  /// `GET /v1/desk/admin/audit` (ADMIN)
  Future<Map<String, dynamic>> searchAudit({
    String? action,
    String? target,
    String? actorId,
    String? entityType,
    String? severity,
    String? q,
    String? from,
    String? to,
    String? before,
    int limit = 50,
  }) async => _map(
    await _get(
      '/v1/desk/admin/audit${_query({'action': action, 'target': target, 'actorId': actorId, 'entityType': entityType, 'severity': severity, 'q': q, 'from': from, 'to': to, 'before': before, 'limit': limit})}',
    ),
  );

  // ---------------------------------------------------------- Desk operations (r22)

  /// `GET /v1/desk/growth/insights` (contract `DeskGrowthInsights`): cards for 7, 30 or 90 days. Each card has `ok`.
  Future<Map<String, dynamic>> deskGrowthInsights({int days = 30}) async =>
      _map(await _get('/v1/desk/growth/insights?days=$days'));

  /// `GET /v1/desk/growth/engagement` (contract `DeskGrowthInsights`, r23): DAU/WAU, retention, onboarding funnel,
  /// core actions, feature use and notification opens. Consenting adults only. Each card has `ok`.
  Future<Map<String, dynamic>> deskGrowthEngagement({int days = 30}) async =>
      _map(await _get('/v1/desk/growth/engagement?days=$days'));

  /// `GET /v1/desk/finance/payments` (contract `FinancePaymentPage`), newest first, cursor-paged.
  Future<Map<String, dynamic>> financePayments({
    String? status,
    String? plan,
    String? from,
    String? to,
    String? before,
    int limit = 25,
  }) async => _map(
    await _get(
      '/v1/desk/finance/payments${_query({'status': status, 'plan': plan, 'from': from, 'to': to, 'before': before, 'limit': limit})}',
    ),
  );

  /// `GET /v1/desk/finance/payments/{id}` (contract `FinanceDetail`).
  Future<Map<String, dynamic>> financePayment(String id) async =>
      _map(await _get('/v1/desk/finance/payments/${Uri.encodeComponent(id)}'));

  /// `POST /v1/desk/finance/payments/{id}/refund`: asks Razorpay from the server. Omit [amountPaise] for the whole rest.
  Future<Map<String, dynamic>> refundFinancePayment(
    String id, {
    required String reason,
    required String note,
    int? amountPaise,
  }) async => _map(
    await _write(
      'POST',
      '/v1/desk/finance/payments/${Uri.encodeComponent(id)}/refund',
      {'reason': reason, 'note': note, 'amountPaise': ?amountPaise},
    ),
  );

  /// `GET /v1/desk/finance/summary` (contract `FinanceSummary`).
  Future<Map<String, dynamic>> financeSummary({
    String? from,
    String? to,
  }) async => _map(
    await _get('/v1/desk/finance/summary${_query({'from': from, 'to': to})}'),
  );

  /// `GET /v1/desk/finance/attention` (contract `FinanceAttention`).
  Future<Map<String, dynamic>> financeAttention() async =>
      _map(await _get('/v1/desk/finance/attention'));

  /// `GET /v1/desk/finance/reconciliation` (contract `FinanceReconciliation`).
  Future<Map<String, dynamic>> financeReconciliation({
    String? from,
    String? to,
  }) async => _map(
    await _get(
      '/v1/desk/finance/reconciliation${_query({'from': from, 'to': to})}',
    ),
  );

  /// `GET /v1/desk/finance/export` (contract `FinanceExport`): `filename`, `rows`, `csv`.
  Future<Map<String, dynamic>> exportFinancePayments({
    String? from,
    String? to,
  }) async => _map(
    await _get('/v1/desk/finance/export${_query({'from': from, 'to': to})}'),
  );

  /// `POST /v1/desk/institutions/onboard` (contract `OnboardInstitutionBody`), ADMIN only.
  Future<Map<String, dynamic>> onboardDeskInstitution(
    Map<String, dynamic> body,
  ) async => _map(await _write('POST', '/v1/desk/institutions/onboard', body));

  /// `GET /v1/desk/institutions/{id}/onboarding` (contract `InstitutionOnboarding`).
  Future<Map<String, dynamic>> deskInstitutionOnboarding(String id) async =>
      _map(
        await _get(
          '/v1/desk/institutions/${Uri.encodeComponent(id)}/onboarding',
        ),
      );

  /// `POST /v1/desk/institutions/{id}/invites`: invite an administrator or a mentor by email.
  Future<Map<String, dynamic>> inviteDeskInstitutionPerson(
    String id, {
    required String email,
    required String role,
    String? contactName,
  }) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/invites',
      {'email': email, 'role': role, 'contactName': contactName},
    ),
  );

  /// `POST /v1/desk/institutions/{id}/invites/{inviteId}/resend`: a fresh link; the old one stops working.
  Future<Map<String, dynamic>> resendDeskInstitutionInvite(
    String id,
    String inviteId,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/invites/${Uri.encodeComponent(inviteId)}/resend',
      const {},
    ),
  );

  /// `POST /v1/desk/institutions/{id}/invites/{inviteId}/revoke`.
  Future<Map<String, dynamic>> revokeDeskInstitutionInvite(
    String id,
    String inviteId,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/institutions/${Uri.encodeComponent(id)}/invites/${Uri.encodeComponent(inviteId)}/revoke',
      const {},
    ),
  );

  /// `POST /v1/institution-invites/preview` (public): the token travels in the body, never the URL.
  Future<Map<String, dynamic>> previewInstitutionInvite(String token) async =>
      _map(
        await _write('POST', '/v1/institution-invites/preview', {
          'token': token,
        }),
      );

  /// `POST /v1/institution-invites/accept`: the signed-in invitee accepts. Works once.
  Future<Map<String, dynamic>> acceptInstitutionInvite(String token) async =>
      _map(
        await _write('POST', '/v1/institution-invites/accept', {
          'token': token,
        }),
      );

  /// `GET /v1/desk/admin/role-permissions` (contract `RoleMatrix`). ADMIN only.
  Future<Map<String, dynamic>> roleMatrix() async =>
      _map(await _get('/v1/desk/admin/role-permissions'));

  /// `GET /v1/desk/admin/email-usage` (contract `EmailUsage`): emails and codes sent per provider (Brevo, SMTP) today and over
  /// 7 days, quota used and left, split by purpose, the code abuse guard numbers and the last 20 failures. Counts and error
  /// codes only. ADMIN only.
  Future<Map<String, dynamic>> emailUsage() async =>
      _map(await _get('/v1/desk/admin/email-usage'));

  /// `POST /v1/desk/admin/role-permissions`: replaces what one role may do. Audited with before and after.
  Future<Map<String, dynamic>> setRolePermissions(
    String role,
    List<String> permissions,
  ) async => _map(
    await _write('POST', '/v1/desk/admin/role-permissions', {
      'role': role,
      'permissions': permissions,
    }),
  );

  /// `POST /v1/desk/admin/staff/status`: switch a staff member off or on. Never yourself, never the last Admin.
  Future<bool> setStaffEnabled(
    String userId,
    bool enabled, {
    String? reason,
  }) async =>
      _map(
        await _write('POST', '/v1/desk/admin/staff/status', {
          'userId': userId,
          'enabled': enabled,
          'reason': reason,
        }),
      )['changed'] ==
      true;

  /// `GET /v1/desk/admin/audit/export` (contract `AuditExport`): `filename`, `rows`, `truncated`, `csv`.
  Future<Map<String, dynamic>> exportAudit({
    String? action,
    String? actorId,
    String? entityType,
    String? severity,
    String? q,
    String? from,
    String? to,
  }) async => _map(
    await _get(
      '/v1/desk/admin/audit/export${_query({'action': action, 'actorId': actorId, 'entityType': entityType, 'severity': severity, 'q': q, 'from': from, 'to': to})}',
    ),
  );

  /// `GET /v1/desk/challenges` (contract `SeasonChallengeList`): seasonal challenges with live counts.
  Future<Map<String, dynamic>> deskChallenges() async =>
      _map(await _get('/v1/desk/challenges'));

  /// `POST /v1/desk/challenges` (contract `ChallengeBody`).
  Future<Map<String, dynamic>> createDeskChallenge(
    Map<String, dynamic> body,
  ) async => _map(await _write('POST', '/v1/desk/challenges', body));

  /// `POST /v1/desk/challenges/{id}` (contract `ChallengePatchBody`).
  Future<Map<String, dynamic>> updateDeskChallenge(
    String id,
    Map<String, dynamic> body,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/challenges/${Uri.encodeComponent(id)}',
      body,
    ),
  );

  /// `POST /v1/desk/challenges/{id}/publish`: needs enough active questions in its set.
  Future<Map<String, dynamic>> publishDeskChallenge(String id) async => _map(
    await _write(
      'POST',
      '/v1/desk/challenges/${Uri.encodeComponent(id)}/publish',
      const {},
    ),
  );

  /// `POST /v1/desk/challenges/{id}/archive`.
  Future<Map<String, dynamic>> archiveDeskChallenge(String id) async => _map(
    await _write(
      'POST',
      '/v1/desk/challenges/${Uri.encodeComponent(id)}/archive',
      const {},
    ),
  );

  // ---------------------------------------------------------- Squads (BOLT-0133)

  List<Map<String, dynamic>> _items(Object? v) => [
    for (final i in (_map(v)['items'] as List? ?? const []))
      if (i is Map) i.cast<String, dynamic>(),
  ];

  /// `GET /v1/squads/discover`: scope nearby | exam | all.
  Future<List<Map<String, dynamic>>> discoverSquads({
    String scope = 'nearby',
    String? q,
  }) async => _items(
    await _get('/v1/squads/discover${_query({'scope': scope, 'q': q})}'),
  );

  /// `GET /v1/squads/mine`
  Future<List<Map<String, dynamic>>> mySquads() async =>
      _items(await _get('/v1/squads/mine'));

  /// `POST /v1/squads`
  Future<Map<String, dynamic>> createSquad({
    required String name,
    required String examCode,
    String description = '',
    String? district,
    String language = 'en',
    bool isOpen = true,
  }) async => _map(
    await _write('POST', '/v1/squads', {
      'name': name,
      'description': description,
      'examCode': examCode,
      'district': ?district,
      'language': language,
      'isOpen': isOpen,
    }),
  );

  /// `POST /v1/squads/join` with a squad id or an invite code.
  Future<Map<String, dynamic>> joinSquad({
    String? squadId,
    String? inviteCode,
  }) async => _map(
    await _write('POST', '/v1/squads/join', {
      'squadId': ?squadId,
      'inviteCode': ?inviteCode,
    }),
  );

  /// `GET /v1/squads/search?q=` (contract `SquadSearchResult`): open and private groups by name or topic.
  Future<List<Map<String, dynamic>>> searchSquads(String q) async =>
      _items(await _get('/v1/squads/search${_query({'q': q})}'));

  /// `POST /v1/squads/{id}/join-requests`: ask to join a private group.
  Future<void> requestJoinSquad(String squadId) =>
      _write('POST', '/v1/squads/$squadId/join-requests', null);

  /// `GET /v1/squads/{id}/join-requests` (captain and admins): people waiting.
  Future<List<Map<String, dynamic>>> squadJoinRequests(String squadId) async =>
      _items(await _get('/v1/squads/$squadId/join-requests'));

  /// `POST /v1/squads/{id}/join-requests/{userId}`: accept or reject one request.
  Future<void> answerSquadJoinRequest(
    String squadId,
    String userId, {
    required bool accepted,
  }) => _write('POST', '/v1/squads/$squadId/join-requests/$userId', {
    'accepted': accepted,
  });

  /// `POST /v1/squads/{id}/leave`
  Future<void> leaveSquad(String id) =>
      _write('POST', '/v1/squads/$id/leave', null);

  /// `GET /v1/squads/{id}`
  Future<Map<String, dynamic>> squadDetail(String id) async =>
      _map(await _get('/v1/squads/$id'));

  /// `POST /v1/squads/{id}/privacy`
  Future<void> setSquadPrivacy(String id, bool show) =>
      _write('POST', '/v1/squads/$id/privacy', {'show': show});

  /// `GET /v1/squads/{id}/messages`: newest 50, or those after [after] (polling).
  Future<List<Map<String, dynamic>>> squadMessages(
    String id, {
    String? after,
    String? before,
  }) async => _items(
    await _get(
      '/v1/squads/$id/messages${_query({'after': after, 'before': before})}',
    ),
  );

  /// `POST /v1/squads/{id}/messages`
  Future<Map<String, dynamic>> postSquadMessage(String id, String body) async =>
      _map(await _write('POST', '/v1/squads/$id/messages', {'body': body}));

  /// `POST /v1/squads/messages/{id}/report`
  Future<void> reportSquadMessage(
    String messageId,
    String reason, {
    String? note,
  }) => _write('POST', '/v1/squads/messages/$messageId/report', {
    'reason': reason,
    'note': ?note,
  });

  /// `POST /v1/squads/{id}/nudge`
  Future<void> nudgeSquadMate(String squadId, String toUserId) =>
      _write('POST', '/v1/squads/$squadId/nudge', {'toUserId': toUserId});

  /// `GET /v1/me/nudges`
  Future<List<Map<String, dynamic>>> myNudges() async =>
      _items(await _get('/v1/me/nudges'));

  /// `POST /v1/me/nudges/seen`
  Future<void> seenNudges() => _write('POST', '/v1/me/nudges/seen', null);

  /// `GET /v1/squads/ranking`
  Future<Map<String, dynamic>> squadRanking() async =>
      _map(await _get('/v1/squads/ranking'));

  /// `GET /v1/squads/chats` (contract `ChatInbox`): my chats, last message and unread counts.
  Future<Map<String, dynamic>> squadChats() async =>
      _map(await _get('/v1/squads/chats'));

  /// `POST /v1/squads/{id}/read`: the chat was opened, so it is read up to now.
  Future<void> markSquadRead(String squadId) =>
      _write('POST', '/v1/squads/$squadId/read', null);

  // ------------------------------------------------------------------ direct messages and private accounts (r29)

  // ---------------------------------------------------------- Squad chat, WhatsApp style (r30)

  /// `GET /v1/squads/{id}/messages` (contract `ChatPage`): `items` plus the `pinned` message (or null).
  /// Fetching also marks the chat as delivered for me (the second tick for the sender).
  Future<Map<String, dynamic>> squadChat(
    String id, {
    String? after,
    String? before,
  }) async => _map(
    await _get(
      '/v1/squads/$id/messages${_query({'after': after, 'before': before})}',
    ),
  );

  /// `POST /v1/squads/{id}/messages` with a reply and/or an uploaded photo ([imageId] from [createChatImageUpload]).
  Future<Map<String, dynamic>> postSquadChat(
    String id, {
    String body = '',
    String? replyToId,
    String? imageId,
  }) async => _map(
    await _write('POST', '/v1/squads/$id/messages', {
      'body': body,
      'replyToId': ?replyToId,
      'imageId': ?imageId,
    }),
  );

  /// `POST /v1/squads/{id}/images` (contract `ChatImageUpload`): a signed URL for one private chat photo.
  /// Upload the bytes with [putSignedUpload], then send `imageId` in the message.
  /// `IMAGE_UPLOADS_DISABLED` when the server has no storage set up.
  Future<Map<String, dynamic>> createChatImageUpload(
    String squadId,
    String contentType,
  ) async => _map(
    await _write('POST', '/v1/squads/$squadId/images', {
      'contentType': contentType,
    }),
  );

  /// `POST /v1/squads/messages/{id}/react`: an emoji, or null to take my reaction back.
  Future<void> reactToSquadMessage(String messageId, String? emoji) =>
      _write('POST', '/v1/squads/messages/$messageId/react', {'emoji': emoji});

  /// `POST /v1/squads/messages/{id}/star`
  Future<void> starSquadMessage(String messageId, bool starred) => _write(
    'POST',
    '/v1/squads/messages/$messageId/star',
    {'starred': starred},
  );

  /// `POST /v1/squads/messages/{id}/delete`: [scope] is `me` or `everyone`.
  Future<void> deleteSquadMessage(String messageId, String scope) =>
      _write('POST', '/v1/squads/messages/$messageId/delete', {'scope': scope});

  /// `GET /v1/squads/messages/{id}/info` (contract `MessageInfo`): who got and saw my message.
  Future<Map<String, dynamic>> squadMessageInfo(String messageId) async =>
      _map(await _get('/v1/squads/messages/$messageId/info'));

  /// `GET /v1/chats/starred` (contract `StarredList`).
  Future<List<Map<String, dynamic>>> starredChatMessages() async =>
      _items(await _get('/v1/chats/starred'));

  /// `POST /v1/chats/forward` (contract `ForwardResult`). Each target is `{targetType, targetId}`.
  Future<Map<String, dynamic>> forwardChatMessages(
    List<String> messageIds,
    List<Map<String, String>> targets,
  ) async => _map(
    await _write('POST', '/v1/chats/forward', {
      'messageIds': messageIds,
      'targets': targets,
    }),
  );

  /// `POST /v1/chats/share` (contract `ShareToChatResult`): a preview card for any shareable object.
  /// [targetType] is `squad`, `direct` (chat id) or `person` (user id).
  Future<Map<String, dynamic>> shareToChat({
    required String targetType,
    required String targetId,
    required String objectType,
    required String objectId,
    required String title,
    String? subtitle,
    String? note,
  }) async => _map(
    await _write('POST', '/v1/chats/share', {
      'targetType': targetType,
      'targetId': targetId,
      'objectType': objectType,
      'objectId': objectId,
      'title': title,
      'subtitle': ?subtitle,
      'note': ?note,
    }),
  );

  /// `POST /v1/squads/{id}/info`: admins change the description or the group icon (one of the in-app keys).
  Future<void> updateSquadInfo(
    String squadId, {
    String? description,
    String? iconKey,
  }) => _write('POST', '/v1/squads/$squadId/info', {
    'description': ?description,
    'iconKey': ?iconKey,
  });

  /// `POST /v1/squads/{id}/members` (contract `AddSquadMembersResult`).
  Future<Map<String, dynamic>> addSquadMembers(
    String squadId,
    List<String> userIds,
  ) async => _map(
    await _write('POST', '/v1/squads/$squadId/members', {'userIds': userIds}),
  );

  /// `POST /v1/squads/{id}/members/{userId}/remove`
  Future<void> removeSquadMember(String squadId, String userId) =>
      _write('POST', '/v1/squads/$squadId/members/$userId/remove', null);

  /// `POST /v1/squads/{id}/members/{userId}/admin`
  Future<void> setSquadAdmin(String squadId, String userId, bool admin) =>
      _write('POST', '/v1/squads/$squadId/members/$userId/admin', {
        'admin': admin,
      });

  /// `POST /v1/squads/{id}/delete`: admins delete the squad for everyone.
  Future<void> deleteSquad(String squadId) =>
      _write('POST', '/v1/squads/$squadId/delete', null);

  /// `POST /v1/squads/{id}/mute`
  Future<void> muteSquad(String squadId, bool muted) =>
      _write('POST', '/v1/squads/$squadId/mute', {'muted': muted});

  /// `POST /v1/squads/{id}/pin`: admins pin a message, or null to unpin.
  Future<void> pinSquadMessage(String squadId, String? messageId) =>
      _write('POST', '/v1/squads/$squadId/pin', {'messageId': messageId});

  /// `GET /v1/chats/privacy` (contract `ChatPrivacy`).
  Future<Map<String, dynamic>> chatPrivacy() async =>
      _map(await _get('/v1/chats/privacy'));

  /// `POST /v1/chats/privacy`: `lastSeenVisibility` is everyone, contacts or nobody; `readReceipts` on or off.
  Future<Map<String, dynamic>> setChatPrivacy({
    String? lastSeenVisibility,
    bool? readReceipts,
  }) async => _map(
    await _write('POST', '/v1/chats/privacy', {
      'lastSeenVisibility': ?lastSeenVisibility,
      'readReceipts': ?readReceipts,
    }),
  );

  /// `GET /v1/chats/presence` (contract `ChatPresence`): active now and last seen, up to 50 people.
  Future<List<Map<String, dynamic>>> chatPresence(
    List<String> userIds,
  ) async => _items(
    await _get(
      '/v1/chats/presence${_query({'userIds': userIds.take(50).join(',')})}',
    ),
  );

  /// `GET /v1/chats/direct` (contract `DirectChatInbox`): my one-to-one chats, newest first.
  Future<Map<String, dynamic>> directChats() async =>
      _map(await _get('/v1/chats/direct'));

  /// `POST /v1/chats/direct` (contract `DirectChatSummary`): opens or starts my chat with [userId].
  /// `DM_NOT_ALLOWED` when they do not follow each other and the person does not take messages from anyone.
  Future<Map<String, dynamic>> openDirectChat(String userId) async =>
      _map(await _write('POST', '/v1/chats/direct', {'userId': userId}));

  /// `GET /v1/chats/direct/{id}/messages` (contract `DirectMessages`): [after] is an ISO time.
  Future<Map<String, dynamic>> directMessages(
    String chatId, {
    String? after,
  }) async => _map(
    await _get(
      '/v1/chats/direct/${Uri.encodeComponent(chatId)}/messages${_query({'after': after})}',
    ),
  );

  /// `POST /v1/chats/direct/{id}/messages` (contract `DirectMessageView`): text, a reply, a forwarded text, or a
  /// photo ([imageId] from [createDirectChatImageUpload]) with an optional caption.
  Future<Map<String, dynamic>> sendDirectMessage(
    String chatId,
    String body, {
    String? replyToId,
    String? imageId,
    bool forwarded = false,
  }) async => _map(
    await _write(
      'POST',
      '/v1/chats/direct/${Uri.encodeComponent(chatId)}/messages',
      {
        'body': body,
        'replyToId': ?replyToId,
        'imageId': ?imageId,
        if (forwarded) 'forwarded': true,
      },
    ),
  );

  /// `POST /v1/chats/direct/{id}/images` (contract `ChatImageUpload`). Upload with [putSignedUpload], then send
  /// `imageId`. `IMAGE_UPLOADS_DISABLED` when the server has no storage set up.
  Future<Map<String, dynamic>> createDirectChatImageUpload(
    String chatId,
    String contentType,
  ) async => _map(
    await _write(
      'POST',
      '/v1/chats/direct/${Uri.encodeComponent(chatId)}/images',
      {'contentType': contentType},
    ),
  );

  /// `POST /v1/chats/direct/messages/{id}/react`: an emoji, or null to take my reaction back.
  Future<void> reactToDirectMessage(String messageId, String? emoji) => _write(
    'POST',
    '/v1/chats/direct/messages/${Uri.encodeComponent(messageId)}/react',
    {'emoji': emoji},
  );

  /// `POST /v1/chats/direct/messages/{id}/star`
  Future<void> starDirectMessage(String messageId, bool starred) => _write(
    'POST',
    '/v1/chats/direct/messages/${Uri.encodeComponent(messageId)}/star',
    {'starred': starred},
  );

  /// `POST /v1/chats/direct/messages/{id}/delete`: [scope] is `me` or `everyone`.
  Future<void> deleteDirectMessage(String messageId, String scope) => _write(
    'POST',
    '/v1/chats/direct/messages/${Uri.encodeComponent(messageId)}/delete',
    {'scope': scope},
  );

  /// `POST /v1/chats/direct/{id}/pin`: pins one message, or clears the pin with null.
  Future<void> pinDirectMessage(String chatId, String? messageId) => _write(
    'POST',
    '/v1/chats/direct/${Uri.encodeComponent(chatId)}/pin',
    {'messageId': messageId},
  );

  /// `POST /v1/chats/direct/{id}/read`
  Future<void> markDirectChatRead(String chatId) => _write(
    'POST',
    '/v1/chats/direct/${Uri.encodeComponent(chatId)}/read',
    null,
  );

  /// `POST /v1/chats/direct/{id}/settings` (contract `DirectChatSettings`). [disappearSeconds]: 0, 86400 or 604800.
  Future<Map<String, dynamic>> updateDirectChat(
    String chatId, {
    bool? muted,
    int? disappearSeconds,
  }) async => _map(
    await _write(
      'POST',
      '/v1/chats/direct/${Uri.encodeComponent(chatId)}/settings',
      {'muted': ?muted, 'disappearSeconds': ?disappearSeconds},
    ),
  );

  /// `DELETE /v1/chats/direct/{id}`: clears the chat for me only.
  Future<void> deleteDirectChat(String chatId) =>
      _write('DELETE', '/v1/chats/direct/${Uri.encodeComponent(chatId)}', null);

  /// `POST /v1/chats/direct/messages/{id}/report`
  Future<void> reportDirectMessage(
    String messageId,
    String reason, {
    String? note,
  }) => _write(
    'POST',
    '/v1/chats/direct/messages/${Uri.encodeComponent(messageId)}/report',
    {'reason': reason, 'note': ?note},
  );

  /// `GET /v1/people/suggested` (contract `PersonPage`): real adult accounts, same exam first.
  Future<Map<String, dynamic>> suggestedPeople() async =>
      _map(await _get('/v1/people/suggested'));

  /// `GET /v1/me/social` (contract `SocialSettings`).
  Future<Map<String, dynamic>> mySocial() async =>
      _map(await _get('/v1/me/social'));

  /// `PUT /v1/me/social`: only the fields given change.
  Future<Map<String, dynamic>> putMySocial({
    String? bio,
    bool? isPrivate,
    bool? allowDmFromAnyone,
  }) async => _map(
    await _write('PUT', '/v1/me/social', {
      'bio': ?bio,
      'isPrivate': ?isPrivate,
      'allowDmFromAnyone': ?allowDmFromAnyone,
    }),
  );

  /// `GET /v1/me/follow-requests` (contract `PersonPage`): people waiting for my answer.
  Future<Map<String, dynamic>> followRequests({String? cursor}) async =>
      _map(await _get('/v1/me/follow-requests${_query({'cursor': cursor})}'));

  /// `GET /v1/me/follow-requests/count`
  Future<int> followRequestCount() async =>
      (_map(await _get('/v1/me/follow-requests/count'))['count'] as num?)
          ?.toInt() ??
      0;

  /// `POST /v1/me/follow-requests/{userId}`: accept (they follow me) or reject.
  Future<Map<String, dynamic>> answerFollowRequest(
    String userId, {
    required bool accept,
  }) async => _map(
    await _write(
      'POST',
      '/v1/me/follow-requests/${Uri.encodeComponent(userId)}',
      {'accept': accept},
    ),
  );

  /// `GET /v1/rankings` (contract `Rankings`). board hours | points, period week | month,
  /// scope exam | district | squad | all.
  Future<Map<String, dynamic>> rankings({
    String board = 'hours',
    String period = 'week',
    String scope = 'exam',
    String? squadId,
  }) async => _map(
    await _get(
      '/v1/rankings${_query({'board': board, 'period': period, 'scope': scope, 'squadId': squadId})}',
    ),
  );

  // ---------------------------------------------------------- Study Timer (BOLT-0134)

  /// `GET /v1/focus/current`: the running session or null.
  Future<Map<String, dynamic>?> currentFocus() async {
    final s = _map(await _get('/v1/focus/current'))['session'];
    return s is Map ? s.cast<String, dynamic>() : null;
  }

  /// `POST /v1/focus/sessions`
  Future<Map<String, dynamic>> startFocus({
    required String subject,
    required String mode,
    required int plannedMinutes,
  }) async => _map(
    await _write('POST', '/v1/focus/sessions', {
      'subject': subject,
      'mode': mode,
      'plannedMinutes': plannedMinutes,
    }),
  );

  /// `POST /v1/focus/sessions/{id}/finish`
  Future<Map<String, dynamic>> finishFocus(
    String id, {
    required int focusSeconds,
    required int breakSeconds,
    required int interruptions,
    required bool completed,
  }) async => _map(
    await _write('POST', '/v1/focus/sessions/$id/finish', {
      'focusSeconds': focusSeconds,
      'breakSeconds': breakSeconds,
      'interruptions': interruptions,
      'completed': completed,
    }),
  );

  /// `GET /v1/focus/stats` unit = day | week | month
  Future<Map<String, dynamic>> focusStats(String unit) async =>
      _map(await _get('/v1/focus/stats${_query({'unit': unit})}'));

  /// `GET /v1/focus/tasks`
  Future<List<Map<String, dynamic>>> focusTasks({String? day}) async =>
      _items(await _get('/v1/focus/tasks${_query({'day': day})}'));

  /// `POST /v1/focus/tasks`
  Future<Map<String, dynamic>> addFocusTask({
    required String title,
    String? subject,
    int? plannedMinutes,
    String? day,
  }) async => _map(
    await _write('POST', '/v1/focus/tasks', {
      'title': title,
      'subject': ?subject,
      'plannedMinutes': ?plannedMinutes,
      'day': ?day,
    }),
  );

  /// `POST /v1/focus/tasks/{id}`
  Future<Map<String, dynamic>> updateFocusTask(
    String id, {
    bool? done,
    String? title,
  }) async => _map(
    await _write('POST', '/v1/focus/tasks/$id', {
      'done': ?done,
      'title': ?title,
    }),
  );

  /// `POST /v1/focus/tasks/{id}/delete`
  Future<void> deleteFocusTask(String id) =>
      _write('POST', '/v1/focus/tasks/$id/delete', null);

  /// `GET /v1/focus/distracting-apps`: known distracting apps with category and default block.
  Future<List<Map<String, dynamic>>> distractingApps() async =>
      _items(await _get('/v1/focus/distracting-apps'));

  /// `POST /v1/focus/goal`
  Future<void> setFocusGoal(int minutes) =>
      _write('POST', '/v1/focus/goal', {'dailyGoalMinutes': minutes});

  /// `GET /v1/glossary?q=` (contract `GlossaryList`): short meanings of exam terms, written and checked by staff.
  Future<List<Map<String, dynamic>>> searchGlossary(String? q) async => [
    for (final i
        in (_map(await _get('/v1/glossary${_query({'q': q})}'))['items']
                as List? ??
            const []))
      if (i is Map) i.cast<String, dynamic>(),
  ];

  // ---------------------------------------------------------- Past papers (BOLT-0136)

  /// `GET /v1/papers`: published official papers and keys, newest year first.
  Future<List<Map<String, dynamic>>> listPapers({
    String? examCode,
    int? year,
  }) async => [
    for (final p
        in (_map(
                  await _get(
                    '/v1/papers${_query({'examCode': examCode, 'year': year})}',
                  ),
                )['items']
                as List? ??
            const []))
      if (p is Map) p.cast<String, dynamic>(),
  ];

  /// `GET /v1/desk/papers` (OPS, ADMIN): every track, filtered and paged (contract `DeskPaperList`).
  Future<Map<String, dynamic>> deskPapers({
    String? status,
    String? examCode,
    int? year,
    String? kind,
    String? q,
    int offset = 0,
    int limit = 25,
  }) async => _map(
    await _get(
      '/v1/desk/papers${_query({'status': status, 'examCode': examCode, 'year': year, 'kind': kind, 'q': q, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `POST /v1/desk/papers/bulk`: one chunk of a bulk publish or unpublish (contract `DeskPaperBulkBody`).
  Future<Map<String, dynamic>> bulkDeskPapers(
    Map<String, Object?> body,
  ) async => _map(await _write('POST', '/v1/desk/papers/bulk', body));

  /// `GET /v1/desk/questions`: the question catalogue with filters and paging (contract `DeskQuestionPage`).
  Future<Map<String, dynamic>> deskQuestions({
    Map<String, Object?> filter = const {},
    int offset = 0,
    int limit = 25,
  }) async => _map(
    await _get(
      '/v1/desk/questions${_query({...filter, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `POST /v1/desk/questions/bulk`: one chunk of a bulk verify, reject or move (contract `DeskQuestionBulkBody`).
  Future<Map<String, dynamic>> bulkDeskQuestions(
    Map<String, Object?> body,
  ) async => _map(await _write('POST', '/v1/desk/questions/bulk', body));

  /// `POST /v1/desk/media/sign`: a short-lived signed Cloudinary upload for a question or option picture.
  Future<Map<String, dynamic>> signDeskMedia(String purpose) async =>
      _map(await _write('POST', '/v1/desk/media/sign', {'purpose': purpose}));

  /// `GET /v1/desk/notifications` (contract `DeskNoticePage`).
  Future<Map<String, dynamic>> deskNotifications({
    String state = 'all',
    String? type,
    String? from,
    String? to,
    int offset = 0,
    int limit = 25,
  }) async => _map(
    await _get(
      '/v1/desk/notifications${_query({'state': state, 'type': type, 'from': from, 'to': to, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `GET /v1/desk/notifications/unread`: how many unread notices (the bell).
  Future<int> deskUnread() async {
    final n = _map(await _get('/v1/desk/notifications/unread'))['unread'];
    return n is int ? n : 0;
  }

  /// `POST /v1/desk/notifications/read`: chosen ids, or all.
  Future<Map<String, dynamic>> markDeskNoticesRead({
    List<String>? ids,
    bool all = false,
  }) async => _map(
    await _write('POST', '/v1/desk/notifications/read', {
      if (all) 'all': true else 'ids': ids ?? const <String>[],
    }),
  );

  /// `GET /v1/desk/tours`: ids of guided tours this staff member has seen.
  Future<Set<String>> deskToursSeen() async => {
    for (final t
        in (_map(await _get('/v1/desk/tours'))['seen'] as List? ?? const []))
      '$t',
  };

  /// `POST /v1/desk/tours/seen`
  Future<void> markDeskTourSeen(String tour) =>
      _write('POST', '/v1/desk/tours/seen', {'tour': tour});

  /// `GET /v1/desk/ops/changes`: who changed a flag, switch or setting, and from what to what.
  Future<List<Map<String, dynamic>>> deskChanges(
    String kind,
    String key,
  ) async => [
    for (final c
        in (_map(
                  await _get(
                    '/v1/desk/ops/changes${_query({'kind': kind, 'key': key})}',
                  ),
                )['items']
                as List? ??
            const []))
      if (c is Map) c.cast<String, dynamic>(),
  ];

  /// `POST /v1/desk/feed/bulk`: hide or restore up to 100 posts.
  Future<Map<String, dynamic>> bulkDeskFeed({
    required String action,
    required List<String> ids,
    String? reasonShown,
    String? internalNote,
  }) async => _map(
    await _write('POST', '/v1/desk/feed/bulk', {
      'action': action,
      'ids': ids,
      'reasonShown': ?reasonShown,
      if (internalNote != null && internalNote.trim().isNotEmpty)
        'internalNote': internalNote.trim(),
    }),
  );

  /// `GET /v1/desk/paper-questions` (contract `DeskPaperQuestionList`).
  Future<Map<String, dynamic>> deskPaperQuestions({
    String status = 'pending',
    String? examCode,
    String sort = 'default',
    double? maxConfidence,
    bool duplicatesOnly = false,
    String? cursor,
    String? reviewState,
  }) async => _map(
    await _get(
      '/v1/desk/paper-questions${_query({'status': status, 'examCode': examCode, 'sort': sort == 'default' ? null : sort, 'maxConfidence': maxConfidence, 'duplicatesOnly': duplicatesOnly ? 'true' : null, 'cursor': cursor, 'reviewState': reviewState})}',
    ),
  );

  /// `POST /v1/desk/paper-questions/approve-auto-checked` (contract `DeskPaperAutoApproveResult`): the reviewer's one
  /// click that approves pending drafts which passed every automatic check.
  Future<Map<String, dynamic>> approveAutoCheckedPaperQuestions({
    String? examCode,
    int limit = 100,
  }) async => _map(
    await _write('POST', '/v1/desk/paper-questions/approve-auto-checked', {
      'examCode': ?examCode,
      'limit': limit,
    }),
  );

  /// `POST /v1/desk/paper-questions/{id}/topic`: confirm, change or clear (null) a draft's topic.
  Future<Map<String, dynamic>> confirmDeskPaperTopic(
    String id,
    String? topicId,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/paper-questions/${Uri.encodeComponent(id)}/topic',
      {'topicId': topicId},
    ),
  );

  /// `GET /v1/desk/paper-sources` (contract `DeskPaperSourceList`).
  Future<Map<String, dynamic>> deskPaperSources() async =>
      _map(await _get('/v1/desk/paper-sources'));

  /// `POST /v1/desk/paper-sources/{id}/enabled`
  Future<Map<String, dynamic>> setDeskPaperSourceEnabled(
    String id,
    bool enabled,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/paper-sources/${Uri.encodeComponent(id)}/enabled',
      {'enabled': enabled},
    ),
  );

  /// `POST /v1/desk/paper-sources/{id}/run`: queue a crawl of one source now.
  Future<Map<String, dynamic>> runDeskPaperSource(String id) async => _map(
    await _write(
      'POST',
      '/v1/desk/paper-sources/${Uri.encodeComponent(id)}/run',
      null,
    ),
  );

  /// `GET /v1/desk/ops/mocks` (contract `MockCoverage`).
  Future<Map<String, dynamic>> deskMockCoverage() async =>
      _map(await _get('/v1/desk/ops/mocks'));

  /// `POST /v1/desk/ops/mocks/build`: build or top up auto mocks, for one exam or all.
  Future<Map<String, dynamic>> deskBuildMocks({String? examCode}) async => _map(
    await _write('POST', '/v1/desk/ops/mocks/build', {'examCode': ?examCode}),
  );

  /// `GET /v1/desk/ops/content-coverage` (contract `ContentCoverage`): per exam, how far content is from ready.
  Future<Map<String, dynamic>> deskContentCoverage() async =>
      _map(await _get('/v1/desk/ops/content-coverage'));

  /// `POST /v1/desk/ops/content-publish` (contract `ContentPublishResult`): one chunk of bulk publishing for one exam.
  /// [kind] is `topics`, `lessons` or `questions`. [dryRun] counts and changes nothing.
  Future<Map<String, dynamic>> deskContentPublish({
    required String kind,
    required String examCode,
    bool dryRun = false,
    bool confirmReviewed = false,
    int limit = 200,
  }) async => _map(
    await _write('POST', '/v1/desk/ops/content-publish', {
      'kind': kind,
      'examCode': examCode,
      'dryRun': dryRun,
      'confirmReviewed': confirmReviewed,
      'limit': limit,
    }),
  );

  /// `GET /v1/desk/papers/coverage` (contract `DeskPaperCoverage`).
  Future<Map<String, dynamic>> deskPaperCoverage() async =>
      _map(await _get('/v1/desk/papers/coverage'));

  /// `GET /v1/desk/papers/unplaced` (contract `DeskUnplacedList`).
  Future<Map<String, dynamic>> deskUnplacedPapers({
    String? sourceId,
    int offset = 0,
    int limit = 50,
  }) async => _map(
    await _get(
      '/v1/desk/papers/unplaced${_query({'sourceId': sourceId, 'offset': offset, 'limit': limit})}',
    ),
  );

  /// `POST /v1/desk/papers/assign`: put papers on an exam, or accept each suggestion (examCode null).
  Future<Map<String, dynamic>> assignDeskPapers(
    List<String> urls, {
    String? examCode,
  }) async => _map(
    await _write('POST', '/v1/desk/papers/assign', {
      'urls': urls,
      'examCode': ?examCode,
    }),
  );

  /// `POST /v1/desk/papers/add`: one official paper by address, or uploaded (base64 PDF up to 4 MB).
  Future<Map<String, dynamic>> addDeskPaper(Map<String, Object?> body) async =>
      _map(await _write('POST', '/v1/desk/papers/add', body));

  /// `PATCH /v1/desk/paper-questions/{id}` (contract `DeskPaperQuestion`).
  Future<Map<String, dynamic>> updateDeskPaperQuestion(
    String id,
    Map<String, Object?> patch,
  ) async => _map(
    await _write(
      'PATCH',
      '/v1/desk/paper-questions/${Uri.encodeComponent(id)}',
      patch,
    ),
  );

  /// `POST /v1/desk/paper-questions/{id}/decision` (contract `DeskPaperQuestion`).
  Future<Map<String, dynamic>> decideDeskPaperQuestion(
    String id,
    Map<String, Object?> body,
  ) async => _map(
    await _write(
      'POST',
      '/v1/desk/paper-questions/${Uri.encodeComponent(id)}/decision',
      body,
    ),
  );

  /// `GET /v1/papers/sets` (contract `PaperSet`): the official question papers of a descriptive stage (UPSC Mains:
  /// Essay, General Studies I-IV, qualifying and optional papers) for one year, read-only. There is no mock.
  Future<Map<String, dynamic>> paperSet(
    String examCode, {
    String stage = 'mains',
    int? year,
  }) async => _map(
    await _get(
      '/v1/papers/sets${_query({'examCode': examCode, 'stage': stage, 'year': year})}',
    ),
  );

  /// `POST /v1/desk/paper-questions/bulk-verify` (contract `DeskPaperBulkResult`): staff checked these
  /// auto-published questions, so the learner label goes away. Filter by exam, year or one official paper.
  Future<Map<String, dynamic>> bulkVerifyPaperQuestions({
    String? examCode,
    int? year,
    String? sourceUrl,
  }) async => _map(
    await _write('POST', '/v1/desk/paper-questions/bulk-verify', {
      'examCode': ?examCode,
      'year': ?year,
      'sourceUrl': ?sourceUrl,
    }),
  );

  /// `POST /v1/desk/paper-questions/bulk-unpublish` (contract `DeskPaperBulkResult`): auto-published questions go
  /// back to the review queue and leave learners.
  Future<Map<String, dynamic>> bulkUnpublishPaperQuestions({
    String? examCode,
    int? year,
    String? sourceUrl,
  }) async => _map(
    await _write('POST', '/v1/desk/paper-questions/bulk-unpublish', {
      'examCode': ?examCode,
      'year': ?year,
      'sourceUrl': ?sourceUrl,
    }),
  );

  /// `GET /v1/desk/automation-log` (contract `DeskAutomationList`).
  Future<Map<String, dynamic>> automationLog({
    String? kind,
    bool? undone,
    int limit = 50,
    int offset = 0,
  }) async => _map(
    await _get(
      '/v1/desk/automation-log${_query({'kind': kind, 'undone': undone?.toString(), 'limit': limit, 'offset': offset})}',
    ),
  );

  /// `POST /v1/desk/automation-log/undo` (contract `DeskAutomationUndoResult`).
  Future<Map<String, dynamic>> undoAutomation(List<int> ids) async =>
      _map(await _write('POST', '/v1/desk/automation-log/undo', {'ids': ids}));

  /// `GET /v1/papers/questions` (contract `PaperQuestionList`): approved questions for an exam.
  /// [kind] is `single_choice` or `descriptive` (UPSC Mains, CA, CS); null returns both.
  Future<Map<String, dynamic>> listPaperQuestions(
    String examCode, {
    int? year,
    String? kind,
    int? limit,
  }) async => _map(
    await _get(
      '/v1/papers/questions${_query({'examCode': examCode, 'year': year, 'kind': kind, 'limit': limit})}',
    ),
  );

  /// `POST /v1/desk/papers/{id}/status`
  Future<void> setPaperStatus(String id, String status) =>
      _write('POST', '/v1/desk/papers/$id/status', {'status': status});

  /// `GET /v1/desk/papers/service`
  Future<Map<String, dynamic>> papersServiceStatus() async =>
      _map(await _get('/v1/desk/papers/service'));

  /// `POST /v1/desk/papers/run`: wakes the papers service and starts a fetch.
  Future<Map<String, dynamic>> runPapersService() async =>
      _map(await _write('POST', '/v1/desk/papers/run', null));

  /// `POST /v1/desk/papers/rekey`: re-queues stuck answer keys on the papers service. Returns `queued` counts and `message`.
  Future<Map<String, dynamic>> rekeyPapersService() async =>
      _map(await _write('POST', '/v1/desk/papers/rekey', null));

  void dispose() {
    _http.close();
    updateRequired.dispose();
    profileRequired.dispose();
  }

  // ------------------------------------------------------------------ plumbing

  static const _unknown = HmApiException(
    HmApiException.unknownError,
    HmApiException.unknownMessage,
  );

  Future<void> _storeTokens(Object? json) async {
    final tokens = tokensFromJson(json);
    if (tokens == null) throw _unknown;
    await _tokens.write(tokens);
  }

  Future<Object?> _get(String path) => _call('GET', path);

  Future<Object?> _write(
    String method,
    String path,
    Map<String, Object?>? body,
  ) => _call(method, path, body: body, idempotent: true);

  /// No request waits longer than this; a slow network shows "No internet connection" instead of a spinner.
  static const requestTimeout = Duration(seconds: 25);

  Future<Object?> _call(
    String method,
    String path, {
    Map<String, Object?>? body,
    bool idempotent = false,
    String? idempotencyKey,
    Map<String, String>? headers,
  }) async {
    final request = http.Request(method, Uri.parse('${config.baseUrl}$path'))
      ..headers['accept'] = 'application/json';
    if (headers != null) request.headers.addAll(headers);
    if (idempotencyKey != null) {
      request.headers[HmHttpClient.idempotencyHeader] = idempotencyKey;
    } else if (idempotent) {
      request.headers[HmHttpClient.idempotencyHeader] = _newKey();
    }
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _http.send(request).timeout(requestTimeout),
      ).timeout(requestTimeout);
    } on http.ClientException {
      throw HmApiException.network();
    } on Exception {
      throw HmApiException.network();
    }
    final text = utf8.decode(res.bodyBytes, allowMalformed: true);
    if (res.statusCode >= 400) {
      final error = HmApiException.fromResponse(
        res.statusCode,
        text,
        headers: res.headers,
      );
      if (error.code == 'APP_UPDATE_REQUIRED') updateRequired.value = true;
      if (error.code == 'PROFILE_REQUIRED') profileRequired.value++;
      throw error;
    }
    if (text.trim().isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      throw _unknown;
    }
  }

  static Map<String, dynamic> _map(Object? json) {
    if (json is Map) return json.cast<String, dynamic>();
    throw _unknown;
  }
}
