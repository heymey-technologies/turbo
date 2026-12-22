//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ErrorEnvelopeError {
  /// Returns a new [ErrorEnvelopeError] instance.
  ErrorEnvelopeError({
    required this.code,
    required this.message,
    this.details = const {},
  });

  ErrorEnvelopeErrorCodeEnum code;

  String message;

  Map<String, Object> details;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ErrorEnvelopeError &&
    other.code == code &&
    other.message == message &&
    _deepEquality.equals(other.details, details);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (message.hashCode) +
    (details.hashCode);

  @override
  String toString() => 'ErrorEnvelopeError[code=$code, message=$message, details=$details]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'message'] = this.message;
      json[r'details'] = this.details;
    return json;
  }

  /// Returns a new [ErrorEnvelopeError] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ErrorEnvelopeError? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ErrorEnvelopeError[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "ErrorEnvelopeError[code]" has a null value in JSON.');
        assert(json[r'message'] != null, 'Required key "ErrorEnvelopeError[message]" has a null value in JSON.');
        return true;
      }());

      return ErrorEnvelopeError(
        code: ErrorEnvelopeErrorCodeEnum.fromJson(json[r'code'])!,
        message: mapValueOfType<String>(json, r'message')!,
        details: mapCastOfType<String, Object>(json, r'details') ?? const {},
      );
    }
    return null;
  }

  static List<ErrorEnvelopeError> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ErrorEnvelopeError>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ErrorEnvelopeError.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ErrorEnvelopeError> mapFromJson(dynamic json) {
    final map = <String, ErrorEnvelopeError>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ErrorEnvelopeError.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ErrorEnvelopeError-objects as value to a dart map
  static Map<String, List<ErrorEnvelopeError>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ErrorEnvelopeError>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ErrorEnvelopeError.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'message',
  };
}


class ErrorEnvelopeErrorCodeEnum {
  /// Instantiate a new enum with the provided [value].
  const ErrorEnvelopeErrorCodeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const VALIDATION_FAILED = ErrorEnvelopeErrorCodeEnum._(r'VALIDATION_FAILED');
  static const UNAUTHENTICATED = ErrorEnvelopeErrorCodeEnum._(r'UNAUTHENTICATED');
  static const FORBIDDEN = ErrorEnvelopeErrorCodeEnum._(r'FORBIDDEN');
  static const NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'NOT_FOUND');
  static const RATE_LIMITED = ErrorEnvelopeErrorCodeEnum._(r'RATE_LIMITED');
  static const IDEMPOTENCY_KEY_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'IDEMPOTENCY_KEY_REQUIRED');
  static const IDEMPOTENCY_KEY_REUSED = ErrorEnvelopeErrorCodeEnum._(r'IDEMPOTENCY_KEY_REUSED');
  static const IDEMPOTENT_RESPONSE_UNAVAILABLE = ErrorEnvelopeErrorCodeEnum._(r'IDEMPOTENT_RESPONSE_UNAVAILABLE');
  static const IDEMPOTENCY_IN_PROGRESS = ErrorEnvelopeErrorCodeEnum._(r'IDEMPOTENCY_IN_PROGRESS');
  static const APP_UPDATE_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'APP_UPDATE_REQUIRED');
  static const FEATURE_PAUSED = ErrorEnvelopeErrorCodeEnum._(r'FEATURE_PAUSED');
  static const INTERNAL_ERROR = ErrorEnvelopeErrorCodeEnum._(r'INTERNAL_ERROR');
  static const OTP_INVALID = ErrorEnvelopeErrorCodeEnum._(r'OTP_INVALID');
  static const OTP_EXPIRED = ErrorEnvelopeErrorCodeEnum._(r'OTP_EXPIRED');
  static const OTP_LOCKED = ErrorEnvelopeErrorCodeEnum._(r'OTP_LOCKED');
  static const EMAIL_NOT_ALLOWED = ErrorEnvelopeErrorCodeEnum._(r'EMAIL_NOT_ALLOWED');
  static const uNDER18 = ErrorEnvelopeErrorCodeEnum._(r'UNDER_18');
  static const dESK2FAREQUIRED = ErrorEnvelopeErrorCodeEnum._(r'DESK_2FA_REQUIRED');
  static const TOTP_INVALID = ErrorEnvelopeErrorCodeEnum._(r'TOTP_INVALID');
  static const TOTP_LOCKED = ErrorEnvelopeErrorCodeEnum._(r'TOTP_LOCKED');
  static const CHALLENGE_EXPIRED = ErrorEnvelopeErrorCodeEnum._(r'CHALLENGE_EXPIRED');
  static const DESK_NOT_ALLOWED = ErrorEnvelopeErrorCodeEnum._(r'DESK_NOT_ALLOWED');
  static const SESSION_REVOKED = ErrorEnvelopeErrorCodeEnum._(r'SESSION_REVOKED');
  static const CONSENT_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'CONSENT_REQUIRED');
  static const EXAM_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'EXAM_NOT_FOUND');
  static const LESSON_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'LESSON_NOT_FOUND');
  static const LIMIT_REACHED = ErrorEnvelopeErrorCodeEnum._(r'LIMIT_REACHED');
  static const PRACTICE_DAILY_LIMIT = ErrorEnvelopeErrorCodeEnum._(r'PRACTICE_DAILY_LIMIT');
  static const AI_LIMIT_REACHED = ErrorEnvelopeErrorCodeEnum._(r'AI_LIMIT_REACHED');
  static const AI_BUSY = ErrorEnvelopeErrorCodeEnum._(r'AI_BUSY');
  static const AI_TOO_LARGE = ErrorEnvelopeErrorCodeEnum._(r'AI_TOO_LARGE');
  static const AI_SLOW_DOWN = ErrorEnvelopeErrorCodeEnum._(r'AI_SLOW_DOWN');
  static const GAMES_SLEEPING = ErrorEnvelopeErrorCodeEnum._(r'GAMES_SLEEPING');
  static const RANKED_DAILY_CAP = ErrorEnvelopeErrorCodeEnum._(r'RANKED_DAILY_CAP');
  static const DUEL_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'DUEL_NOT_FOUND');
  static const DUEL_ALREADY_SUBMITTED = ErrorEnvelopeErrorCodeEnum._(r'DUEL_ALREADY_SUBMITTED');
  static const DUEL_NO_QUESTIONS = ErrorEnvelopeErrorCodeEnum._(r'DUEL_NO_QUESTIONS');
  static const DASH_NOT_ENOUGH_QUESTIONS = ErrorEnvelopeErrorCodeEnum._(r'DASH_NOT_ENOUGH_QUESTIONS');
  static const DASH_ALREADY_PLAYED = ErrorEnvelopeErrorCodeEnum._(r'DASH_ALREADY_PLAYED');
  static const DASH_RUN_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'DASH_RUN_NOT_FOUND');
  static const DASH_COURSE_CHANGED = ErrorEnvelopeErrorCodeEnum._(r'DASH_COURSE_CHANGED');
  static const DASH_PRACTICE_LOCKED = ErrorEnvelopeErrorCodeEnum._(r'DASH_PRACTICE_LOCKED');
  static const TOPIC_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'TOPIC_NOT_FOUND');
  static const QUESTION_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'QUESTION_NOT_FOUND');
  static const CHECK_NOT_AVAILABLE = ErrorEnvelopeErrorCodeEnum._(r'CHECK_NOT_AVAILABLE');
  static const TOPIC_LOCKED = ErrorEnvelopeErrorCodeEnum._(r'TOPIC_LOCKED');
  static const CHECK_EXPIRED = ErrorEnvelopeErrorCodeEnum._(r'CHECK_EXPIRED');
  static const CHECK_ALREADY_SUBMITTED = ErrorEnvelopeErrorCodeEnum._(r'CHECK_ALREADY_SUBMITTED');
  static const GOLD_DAILY_LIMIT = ErrorEnvelopeErrorCodeEnum._(r'GOLD_DAILY_LIMIT');
  static const PRO_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'PRO_REQUIRED');
  static const PRACTICE_SESSION_CLOSED = ErrorEnvelopeErrorCodeEnum._(r'PRACTICE_SESSION_CLOSED');
  static const MOCK_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'MOCK_NOT_FOUND');
  static const MOCK_NOT_OPEN = ErrorEnvelopeErrorCodeEnum._(r'MOCK_NOT_OPEN');
  static const MOCK_CLOSED = ErrorEnvelopeErrorCodeEnum._(r'MOCK_CLOSED');
  static const MOCK_NOT_READY = ErrorEnvelopeErrorCodeEnum._(r'MOCK_NOT_READY');
  static const MOCK_MONTHLY_LIMIT = ErrorEnvelopeErrorCodeEnum._(r'MOCK_MONTHLY_LIMIT');
  static const MOCK_FREE_LIMIT = ErrorEnvelopeErrorCodeEnum._(r'MOCK_FREE_LIMIT');
  static const MOCK_DEADLINE_PASSED = ErrorEnvelopeErrorCodeEnum._(r'MOCK_DEADLINE_PASSED');
  static const MOCK_ALREADY_SUBMITTED = ErrorEnvelopeErrorCodeEnum._(r'MOCK_ALREADY_SUBMITTED');
  static const PAPER_TYPE_NOT_SUPPORTED = ErrorEnvelopeErrorCodeEnum._(r'PAPER_TYPE_NOT_SUPPORTED');
  static const RANK_NOT_READY = ErrorEnvelopeErrorCodeEnum._(r'RANK_NOT_READY');
  static const PLAN_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'PLAN_NOT_FOUND');
  static const REPORT_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'REPORT_NOT_FOUND');
  static const WEBHOOK_UNAUTHORIZED = ErrorEnvelopeErrorCodeEnum._(r'WEBHOOK_UNAUTHORIZED');
  static const WEBHOOK_REPLAYED = ErrorEnvelopeErrorCodeEnum._(r'WEBHOOK_REPLAYED');
  static const EXAM_CHANGE_ALREADY_REVIEWED = ErrorEnvelopeErrorCodeEnum._(r'EXAM_CHANGE_ALREADY_REVIEWED');
  static const ALREADY_REVIEWED = ErrorEnvelopeErrorCodeEnum._(r'ALREADY_REVIEWED');
  static const REVIEW_NOTE_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'REVIEW_NOTE_REQUIRED');
  static const ALERT_SOURCE_NOT_OFFICIAL = ErrorEnvelopeErrorCodeEnum._(r'ALERT_SOURCE_NOT_OFFICIAL');
  static const SAME_PERSON_APPROVAL = ErrorEnvelopeErrorCodeEnum._(r'SAME_PERSON_APPROVAL');
  static const FLAG_LOCKED = ErrorEnvelopeErrorCodeEnum._(r'FLAG_LOCKED');
  static const PAPERS_SERVICE_NOT_SET_UP = ErrorEnvelopeErrorCodeEnum._(r'PAPERS_SERVICE_NOT_SET_UP');
  static const PAPERS_SERVICE_UNAVAILABLE = ErrorEnvelopeErrorCodeEnum._(r'PAPERS_SERVICE_UNAVAILABLE');
  static const PAYMENTS_NOT_SET_UP = ErrorEnvelopeErrorCodeEnum._(r'PAYMENTS_NOT_SET_UP');
  static const GUEST_CANNOT_PAY = ErrorEnvelopeErrorCodeEnum._(r'GUEST_CANNOT_PAY');
  static const PAYMENT_SIGNATURE_INVALID = ErrorEnvelopeErrorCodeEnum._(r'PAYMENT_SIGNATURE_INVALID');
  static const ORDER_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'ORDER_NOT_FOUND');
  static const PAYMENT_GATEWAY_ERROR = ErrorEnvelopeErrorCodeEnum._(r'PAYMENT_GATEWAY_ERROR');
  static const NOT_ENOUGH_SPARKS = ErrorEnvelopeErrorCodeEnum._(r'NOT_ENOUGH_SPARKS');
  static const NOT_ENOUGH_POINTS = ErrorEnvelopeErrorCodeEnum._(r'NOT_ENOUGH_POINTS');
  static const NOT_FOR_SALE = ErrorEnvelopeErrorCodeEnum._(r'NOT_FOR_SALE');
  static const COSMETIC_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'COSMETIC_NOT_FOUND');
  static const NOT_OWNED = ErrorEnvelopeErrorCodeEnum._(r'NOT_OWNED');
  static const KIND_CHANGE_REFUSED = ErrorEnvelopeErrorCodeEnum._(r'KIND_CHANGE_REFUSED');
  static const ARTWORK_UPLOADS_DISABLED = ErrorEnvelopeErrorCodeEnum._(r'ARTWORK_UPLOADS_DISABLED');
  static const POST_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'POST_NOT_FOUND');
  static const BOOST_OFF = ErrorEnvelopeErrorCodeEnum._(r'BOOST_OFF');
  static const BOOST_NOT_ALLOWED = ErrorEnvelopeErrorCodeEnum._(r'BOOST_NOT_ALLOWED');
  static const BOOST_ALREADY_LIVE = ErrorEnvelopeErrorCodeEnum._(r'BOOST_ALREADY_LIVE');
  static const POST_NOT_EDITABLE = ErrorEnvelopeErrorCodeEnum._(r'POST_NOT_EDITABLE');
  static const FEED_RESTRICTED = ErrorEnvelopeErrorCodeEnum._(r'FEED_RESTRICTED');
  static const IMAGE_UPLOADS_DISABLED = ErrorEnvelopeErrorCodeEnum._(r'IMAGE_UPLOADS_DISABLED');
  static const IMAGE_UPLOAD_INVALID = ErrorEnvelopeErrorCodeEnum._(r'IMAGE_UPLOAD_INVALID');
  static const SQUAD_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'SQUAD_NOT_FOUND');
  static const SQUAD_NOT_MEMBER = ErrorEnvelopeErrorCodeEnum._(r'SQUAD_NOT_MEMBER');
  static const SQUAD_FULL = ErrorEnvelopeErrorCodeEnum._(r'SQUAD_FULL');
  static const SQUAD_LIMIT = ErrorEnvelopeErrorCodeEnum._(r'SQUAD_LIMIT');
  static const SQUAD_INVITE_ONLY = ErrorEnvelopeErrorCodeEnum._(r'SQUAD_INVITE_ONLY');
  static const JOIN_REQUEST_DECLINED = ErrorEnvelopeErrorCodeEnum._(r'JOIN_REQUEST_DECLINED');
  static const SQUAD_MESSAGE_BLOCKED = ErrorEnvelopeErrorCodeEnum._(r'SQUAD_MESSAGE_BLOCKED');
  static const SQUAD_RESTRICTED = ErrorEnvelopeErrorCodeEnum._(r'SQUAD_RESTRICTED');
  static const NUDGE_TOO_SOON = ErrorEnvelopeErrorCodeEnum._(r'NUDGE_TOO_SOON');
  static const CHAT_NOT_ADMIN = ErrorEnvelopeErrorCodeEnum._(r'CHAT_NOT_ADMIN');
  static const CHAT_DELETE_EXPIRED = ErrorEnvelopeErrorCodeEnum._(r'CHAT_DELETE_EXPIRED');
  static const DM_NOT_ALLOWED = ErrorEnvelopeErrorCodeEnum._(r'DM_NOT_ALLOWED');
  static const FOCUS_NOT_RUNNING = ErrorEnvelopeErrorCodeEnum._(r'FOCUS_NOT_RUNNING');
  static const CASE_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'CASE_NOT_FOUND');
  static const CASE_ALREADY_DECIDED = ErrorEnvelopeErrorCodeEnum._(r'CASE_ALREADY_DECIDED');
  static const MODERATION_REASON_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'MODERATION_REASON_REQUIRED');
  static const APPEAL_EXISTS = ErrorEnvelopeErrorCodeEnum._(r'APPEAL_EXISTS');
  static const APPEAL_SAME_MODERATOR = ErrorEnvelopeErrorCodeEnum._(r'APPEAL_SAME_MODERATOR');
  static const TICKET_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'TICKET_NOT_FOUND');
  static const STUDIO_INVALID = ErrorEnvelopeErrorCodeEnum._(r'STUDIO_INVALID');
  static const STUDIO_NOT_DRAFT = ErrorEnvelopeErrorCodeEnum._(r'STUDIO_NOT_DRAFT');
  static const REVIEW_SOURCE_MISSING = ErrorEnvelopeErrorCodeEnum._(r'REVIEW_SOURCE_MISSING');
  static const SYNC_ACTION_TOO_OLD = ErrorEnvelopeErrorCodeEnum._(r'SYNC_ACTION_TOO_OLD');
  static const EXPO_CHALLENGE_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'EXPO_CHALLENGE_NOT_FOUND');
  static const EXPO_CHALLENGE_EXPIRED = ErrorEnvelopeErrorCodeEnum._(r'EXPO_CHALLENGE_EXPIRED');
  static const EXPO_CHALLENGE_ALREADY_SUBMITTED = ErrorEnvelopeErrorCodeEnum._(r'EXPO_CHALLENGE_ALREADY_SUBMITTED');
  static const EXPO_CHALLENGE_UNAVAILABLE = ErrorEnvelopeErrorCodeEnum._(r'EXPO_CHALLENGE_UNAVAILABLE');
  static const EXPO_CHALLENGE_NOT_PASSED = ErrorEnvelopeErrorCodeEnum._(r'EXPO_CHALLENGE_NOT_PASSED');
  static const STICKER_CODE_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'STICKER_CODE_NOT_FOUND');
  static const STICKER_CODE_ALREADY_REDEEMED = ErrorEnvelopeErrorCodeEnum._(r'STICKER_CODE_ALREADY_REDEEMED');
  static const ROLE_NOT_ALLOWED = ErrorEnvelopeErrorCodeEnum._(r'ROLE_NOT_ALLOWED');
  static const USER_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'USER_NOT_FOUND');
  static const LAST_ADMIN = ErrorEnvelopeErrorCodeEnum._(r'LAST_ADMIN');
  static const FIREWALL_VIOLATION = ErrorEnvelopeErrorCodeEnum._(r'FIREWALL_VIOLATION');
  static const CHEST_LOCKED = ErrorEnvelopeErrorCodeEnum._(r'CHEST_LOCKED');
  static const GUEST_NOT_ALLOWED = ErrorEnvelopeErrorCodeEnum._(r'GUEST_NOT_ALLOWED');
  static const PURCHASE_NOT_VERIFIED = ErrorEnvelopeErrorCodeEnum._(r'PURCHASE_NOT_VERIFIED');
  static const SPENDING_LIMIT_REACHED = ErrorEnvelopeErrorCodeEnum._(r'SPENDING_LIMIT_REACHED');
  static const REFERRAL_CODE_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'REFERRAL_CODE_NOT_FOUND');
  static const REFERRAL_ALREADY_CLAIMED = ErrorEnvelopeErrorCodeEnum._(r'REFERRAL_ALREADY_CLAIMED');
  static const REFERRAL_OWN_CODE = ErrorEnvelopeErrorCodeEnum._(r'REFERRAL_OWN_CODE');
  static const REFERRAL_CLAIM_CLOSED = ErrorEnvelopeErrorCodeEnum._(r'REFERRAL_CLAIM_CLOSED');
  static const REFERRAL_MUTUAL = ErrorEnvelopeErrorCodeEnum._(r'REFERRAL_MUTUAL');
  static const MINOR_RESTRICTED = ErrorEnvelopeErrorCodeEnum._(r'MINOR_RESTRICTED');
  static const PROFILE_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'PROFILE_REQUIRED');
  static const ACCOUNT_PAUSED = ErrorEnvelopeErrorCodeEnum._(r'ACCOUNT_PAUSED');
  static const uNDER13 = ErrorEnvelopeErrorCodeEnum._(r'UNDER_13');
  static const NOT_A_MINOR = ErrorEnvelopeErrorCodeEnum._(r'NOT_A_MINOR');
  static const GUARDIAN_CODE_INVALID = ErrorEnvelopeErrorCodeEnum._(r'GUARDIAN_CODE_INVALID');
  static const GUARDIAN_CODE_LOCKED = ErrorEnvelopeErrorCodeEnum._(r'GUARDIAN_CODE_LOCKED');
  static const GUARDIAN_REQUEST_EXPIRED = ErrorEnvelopeErrorCodeEnum._(r'GUARDIAN_REQUEST_EXPIRED');
  static const GUARDIAN_PAIRING_INVALID = ErrorEnvelopeErrorCodeEnum._(r'GUARDIAN_PAIRING_INVALID');
  static const GUARDIAN_SAME_PERSON = ErrorEnvelopeErrorCodeEnum._(r'GUARDIAN_SAME_PERSON');
  static const GUARDIAN_NOT_ADULT = ErrorEnvelopeErrorCodeEnum._(r'GUARDIAN_NOT_ADULT');
  static const GUARDIAN_LINK_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'GUARDIAN_LINK_NOT_FOUND');
  static const GUARDIAN_NOTICE_OUTDATED = ErrorEnvelopeErrorCodeEnum._(r'GUARDIAN_NOTICE_OUTDATED');
  static const PRICE_CONFIRMATION_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'PRICE_CONFIRMATION_REQUIRED');
  static const INSTITUTION_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'INSTITUTION_NOT_FOUND');
  static const INSTITUTION_SUSPENDED = ErrorEnvelopeErrorCodeEnum._(r'INSTITUTION_SUSPENDED');
  static const INSTITUTE_CODE_INVALID = ErrorEnvelopeErrorCodeEnum._(r'INSTITUTE_CODE_INVALID');
  static const INSTITUTE_ALREADY_JOINED = ErrorEnvelopeErrorCodeEnum._(r'INSTITUTE_ALREADY_JOINED');
  static const INSTITUTE_CONSENT_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'INSTITUTE_CONSENT_REQUIRED');
  static const INSTITUTE_NOTICE_CHANGED = ErrorEnvelopeErrorCodeEnum._(r'INSTITUTE_NOTICE_CHANGED');
  static const INSTITUTE_NO_SEATS = ErrorEnvelopeErrorCodeEnum._(r'INSTITUTE_NO_SEATS');
  static const INSTITUTE_NOT_JOINED = ErrorEnvelopeErrorCodeEnum._(r'INSTITUTE_NOT_JOINED');
  static const SEAT_PLAN_INVALID = ErrorEnvelopeErrorCodeEnum._(r'SEAT_PLAN_INVALID');
  static const ROOM_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'ROOM_NOT_FOUND');
  static const ROOM_FULL = ErrorEnvelopeErrorCodeEnum._(r'ROOM_FULL');
  static const ROOM_CLOSED = ErrorEnvelopeErrorCodeEnum._(r'ROOM_CLOSED');
  static const ROOM_NOT_IN = ErrorEnvelopeErrorCodeEnum._(r'ROOM_NOT_IN');
  static const ROOM_INVITE_ONLY = ErrorEnvelopeErrorCodeEnum._(r'ROOM_INVITE_ONLY');
  static const ROOM_NOT_OWNER = ErrorEnvelopeErrorCodeEnum._(r'ROOM_NOT_OWNER');
  static const ROOM_REMOVED = ErrorEnvelopeErrorCodeEnum._(r'ROOM_REMOVED');
  static const ROOM_SIGNAL_TOO_LARGE = ErrorEnvelopeErrorCodeEnum._(r'ROOM_SIGNAL_TOO_LARGE');
  static const ROOM_SIGNAL_RATE = ErrorEnvelopeErrorCodeEnum._(r'ROOM_SIGNAL_RATE');
  static const ESSENTIAL_APP = ErrorEnvelopeErrorCodeEnum._(r'ESSENTIAL_APP');
  static const CALENDAR_FEED_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'CALENDAR_FEED_NOT_FOUND');
  static const SUBSCRIPTION_EXISTS = ErrorEnvelopeErrorCodeEnum._(r'SUBSCRIPTION_EXISTS');
  static const SUBJECT_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'SUBJECT_NOT_FOUND');
  static const SUBJECT_CODE_TAKEN = ErrorEnvelopeErrorCodeEnum._(r'SUBJECT_CODE_TAKEN');
  static const TOPIC_CODE_TAKEN = ErrorEnvelopeErrorCodeEnum._(r'TOPIC_CODE_TAKEN');
  static const AI_DRAFTS_OFF = ErrorEnvelopeErrorCodeEnum._(r'AI_DRAFTS_OFF');
  static const PAPER_QUESTION_DECIDED = ErrorEnvelopeErrorCodeEnum._(r'PAPER_QUESTION_DECIDED');
  static const PAPER_SOURCE_DISABLED = ErrorEnvelopeErrorCodeEnum._(r'PAPER_SOURCE_DISABLED');
  static const PAPER_NOT_READY = ErrorEnvelopeErrorCodeEnum._(r'PAPER_NOT_READY');
  static const PAPER_REVIEW_NOT_CONFIRMED = ErrorEnvelopeErrorCodeEnum._(r'PAPER_REVIEW_NOT_CONFIRMED');
  static const MEDIA_UPLOADS_DISABLED = ErrorEnvelopeErrorCodeEnum._(r'MEDIA_UPLOADS_DISABLED');
  static const SELF_ROLE_EDIT = ErrorEnvelopeErrorCodeEnum._(r'SELF_ROLE_EDIT');
  static const REASON_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'REASON_REQUIRED');
  static const DESK_REAUTH_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'DESK_REAUTH_REQUIRED');
  static const SELF_LOCKOUT = ErrorEnvelopeErrorCodeEnum._(r'SELF_LOCKOUT');
  static const PERMISSION_INVALID = ErrorEnvelopeErrorCodeEnum._(r'PERMISSION_INVALID');
  static const PAYMENT_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'PAYMENT_NOT_FOUND');
  static const REFUND_NOT_ALLOWED = ErrorEnvelopeErrorCodeEnum._(r'REFUND_NOT_ALLOWED');
  static const REFUND_FAILED = ErrorEnvelopeErrorCodeEnum._(r'REFUND_FAILED');
  static const INVITE_INVALID = ErrorEnvelopeErrorCodeEnum._(r'INVITE_INVALID');
  static const INVITE_EXPIRED = ErrorEnvelopeErrorCodeEnum._(r'INVITE_EXPIRED');
  static const INVITE_EMAIL_MISMATCH = ErrorEnvelopeErrorCodeEnum._(r'INVITE_EMAIL_MISMATCH');
  static const INVITE_ALREADY_USED = ErrorEnvelopeErrorCodeEnum._(r'INVITE_ALREADY_USED');
  static const CHALLENGE_NOT_FOUND = ErrorEnvelopeErrorCodeEnum._(r'CHALLENGE_NOT_FOUND');
  static const CHALLENGE_NOT_READY = ErrorEnvelopeErrorCodeEnum._(r'CHALLENGE_NOT_READY');
  static const CHALLENGE_PREFIX_TAKEN = ErrorEnvelopeErrorCodeEnum._(r'CHALLENGE_PREFIX_TAKEN');
  static const CHALLENGE_LOCKED = ErrorEnvelopeErrorCodeEnum._(r'CHALLENGE_LOCKED');
  static const INVALID_CREDENTIALS = ErrorEnvelopeErrorCodeEnum._(r'INVALID_CREDENTIALS');
  static const PASSWORD_LOGIN_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'PASSWORD_LOGIN_REQUIRED');
  static const PASSWORD_ALREADY_SET = ErrorEnvelopeErrorCodeEnum._(r'PASSWORD_ALREADY_SET');
  static const PASSKEY_INVALID = ErrorEnvelopeErrorCodeEnum._(r'PASSKEY_INVALID');
  static const PASSKEY_CHALLENGE_EXPIRED = ErrorEnvelopeErrorCodeEnum._(r'PASSKEY_CHALLENGE_EXPIRED');
  static const GOOGLE_TOKEN_INVALID = ErrorEnvelopeErrorCodeEnum._(r'GOOGLE_TOKEN_INVALID');
  static const GOOGLE_EMAIL_NOT_VERIFIED = ErrorEnvelopeErrorCodeEnum._(r'GOOGLE_EMAIL_NOT_VERIFIED');
  static const SIGN_IN_METHOD_UNAVAILABLE = ErrorEnvelopeErrorCodeEnum._(r'SIGN_IN_METHOD_UNAVAILABLE');
  static const CHALLENGE_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'CHALLENGE_REQUIRED');
  static const EMAIL_QUOTA_EXHAUSTED = ErrorEnvelopeErrorCodeEnum._(r'EMAIL_QUOTA_EXHAUSTED');
  static const DEVICE_IN_USE = ErrorEnvelopeErrorCodeEnum._(r'DEVICE_IN_USE');
  static const MAIN_EXAM_REQUIRED = ErrorEnvelopeErrorCodeEnum._(r'MAIN_EXAM_REQUIRED');

  /// List of all possible values in this [enum][ErrorEnvelopeErrorCodeEnum].
  static const values = <ErrorEnvelopeErrorCodeEnum>[
    VALIDATION_FAILED,
    UNAUTHENTICATED,
    FORBIDDEN,
    NOT_FOUND,
    RATE_LIMITED,
    IDEMPOTENCY_KEY_REQUIRED,
    IDEMPOTENCY_KEY_REUSED,
    IDEMPOTENT_RESPONSE_UNAVAILABLE,
    IDEMPOTENCY_IN_PROGRESS,
    APP_UPDATE_REQUIRED,
    FEATURE_PAUSED,
    INTERNAL_ERROR,
    OTP_INVALID,
    OTP_EXPIRED,
    OTP_LOCKED,
    EMAIL_NOT_ALLOWED,
    uNDER18,
    dESK2FAREQUIRED,
    TOTP_INVALID,
    TOTP_LOCKED,
    CHALLENGE_EXPIRED,
    DESK_NOT_ALLOWED,
    SESSION_REVOKED,
    CONSENT_REQUIRED,
    EXAM_NOT_FOUND,
    LESSON_NOT_FOUND,
    LIMIT_REACHED,
    PRACTICE_DAILY_LIMIT,
    AI_LIMIT_REACHED,
    AI_BUSY,
    AI_TOO_LARGE,
    AI_SLOW_DOWN,
    GAMES_SLEEPING,
    RANKED_DAILY_CAP,
    DUEL_NOT_FOUND,
    DUEL_ALREADY_SUBMITTED,
    DUEL_NO_QUESTIONS,
    DASH_NOT_ENOUGH_QUESTIONS,
    DASH_ALREADY_PLAYED,
    DASH_RUN_NOT_FOUND,
    DASH_COURSE_CHANGED,
    DASH_PRACTICE_LOCKED,
    TOPIC_NOT_FOUND,
    QUESTION_NOT_FOUND,
    CHECK_NOT_AVAILABLE,
    TOPIC_LOCKED,
    CHECK_EXPIRED,
    CHECK_ALREADY_SUBMITTED,
    GOLD_DAILY_LIMIT,
    PRO_REQUIRED,
    PRACTICE_SESSION_CLOSED,
    MOCK_NOT_FOUND,
    MOCK_NOT_OPEN,
    MOCK_CLOSED,
    MOCK_NOT_READY,
    MOCK_MONTHLY_LIMIT,
    MOCK_FREE_LIMIT,
    MOCK_DEADLINE_PASSED,
    MOCK_ALREADY_SUBMITTED,
    PAPER_TYPE_NOT_SUPPORTED,
    RANK_NOT_READY,
    PLAN_NOT_FOUND,
    REPORT_NOT_FOUND,
    WEBHOOK_UNAUTHORIZED,
    WEBHOOK_REPLAYED,
    EXAM_CHANGE_ALREADY_REVIEWED,
    ALREADY_REVIEWED,
    REVIEW_NOTE_REQUIRED,
    ALERT_SOURCE_NOT_OFFICIAL,
    SAME_PERSON_APPROVAL,
    FLAG_LOCKED,
    PAPERS_SERVICE_NOT_SET_UP,
    PAPERS_SERVICE_UNAVAILABLE,
    PAYMENTS_NOT_SET_UP,
    GUEST_CANNOT_PAY,
    PAYMENT_SIGNATURE_INVALID,
    ORDER_NOT_FOUND,
    PAYMENT_GATEWAY_ERROR,
    NOT_ENOUGH_SPARKS,
    NOT_ENOUGH_POINTS,
    NOT_FOR_SALE,
    COSMETIC_NOT_FOUND,
    NOT_OWNED,
    KIND_CHANGE_REFUSED,
    ARTWORK_UPLOADS_DISABLED,
    POST_NOT_FOUND,
    BOOST_OFF,
    BOOST_NOT_ALLOWED,
    BOOST_ALREADY_LIVE,
    POST_NOT_EDITABLE,
    FEED_RESTRICTED,
    IMAGE_UPLOADS_DISABLED,
    IMAGE_UPLOAD_INVALID,
    SQUAD_NOT_FOUND,
    SQUAD_NOT_MEMBER,
    SQUAD_FULL,
    SQUAD_LIMIT,
    SQUAD_INVITE_ONLY,
    JOIN_REQUEST_DECLINED,
    SQUAD_MESSAGE_BLOCKED,
    SQUAD_RESTRICTED,
    NUDGE_TOO_SOON,
    CHAT_NOT_ADMIN,
    CHAT_DELETE_EXPIRED,
    DM_NOT_ALLOWED,
    FOCUS_NOT_RUNNING,
    CASE_NOT_FOUND,
    CASE_ALREADY_DECIDED,
    MODERATION_REASON_REQUIRED,
    APPEAL_EXISTS,
    APPEAL_SAME_MODERATOR,
    TICKET_NOT_FOUND,
    STUDIO_INVALID,
    STUDIO_NOT_DRAFT,
    REVIEW_SOURCE_MISSING,
    SYNC_ACTION_TOO_OLD,
    EXPO_CHALLENGE_NOT_FOUND,
    EXPO_CHALLENGE_EXPIRED,
    EXPO_CHALLENGE_ALREADY_SUBMITTED,
    EXPO_CHALLENGE_UNAVAILABLE,
    EXPO_CHALLENGE_NOT_PASSED,
    STICKER_CODE_NOT_FOUND,
    STICKER_CODE_ALREADY_REDEEMED,
    ROLE_NOT_ALLOWED,
    USER_NOT_FOUND,
    LAST_ADMIN,
    FIREWALL_VIOLATION,
    CHEST_LOCKED,
    GUEST_NOT_ALLOWED,
    PURCHASE_NOT_VERIFIED,
    SPENDING_LIMIT_REACHED,
    REFERRAL_CODE_NOT_FOUND,
    REFERRAL_ALREADY_CLAIMED,
    REFERRAL_OWN_CODE,
    REFERRAL_CLAIM_CLOSED,
    REFERRAL_MUTUAL,
    MINOR_RESTRICTED,
    PROFILE_REQUIRED,
    ACCOUNT_PAUSED,
    uNDER13,
    NOT_A_MINOR,
    GUARDIAN_CODE_INVALID,
    GUARDIAN_CODE_LOCKED,
    GUARDIAN_REQUEST_EXPIRED,
    GUARDIAN_PAIRING_INVALID,
    GUARDIAN_SAME_PERSON,
    GUARDIAN_NOT_ADULT,
    GUARDIAN_LINK_NOT_FOUND,
    GUARDIAN_NOTICE_OUTDATED,
    PRICE_CONFIRMATION_REQUIRED,
    INSTITUTION_NOT_FOUND,
    INSTITUTION_SUSPENDED,
    INSTITUTE_CODE_INVALID,
    INSTITUTE_ALREADY_JOINED,
    INSTITUTE_CONSENT_REQUIRED,
    INSTITUTE_NOTICE_CHANGED,
    INSTITUTE_NO_SEATS,
    INSTITUTE_NOT_JOINED,
    SEAT_PLAN_INVALID,
    ROOM_NOT_FOUND,
    ROOM_FULL,
    ROOM_CLOSED,
    ROOM_NOT_IN,
    ROOM_INVITE_ONLY,
    ROOM_NOT_OWNER,
    ROOM_REMOVED,
    ROOM_SIGNAL_TOO_LARGE,
    ROOM_SIGNAL_RATE,
    ESSENTIAL_APP,
    CALENDAR_FEED_NOT_FOUND,
    SUBSCRIPTION_EXISTS,
    SUBJECT_NOT_FOUND,
    SUBJECT_CODE_TAKEN,
    TOPIC_CODE_TAKEN,
    AI_DRAFTS_OFF,
    PAPER_QUESTION_DECIDED,
    PAPER_SOURCE_DISABLED,
    PAPER_NOT_READY,
    PAPER_REVIEW_NOT_CONFIRMED,
    MEDIA_UPLOADS_DISABLED,
    SELF_ROLE_EDIT,
    REASON_REQUIRED,
    DESK_REAUTH_REQUIRED,
    SELF_LOCKOUT,
    PERMISSION_INVALID,
    PAYMENT_NOT_FOUND,
    REFUND_NOT_ALLOWED,
    REFUND_FAILED,
    INVITE_INVALID,
    INVITE_EXPIRED,
    INVITE_EMAIL_MISMATCH,
    INVITE_ALREADY_USED,
    CHALLENGE_NOT_FOUND,
    CHALLENGE_NOT_READY,
    CHALLENGE_PREFIX_TAKEN,
    CHALLENGE_LOCKED,
    INVALID_CREDENTIALS,
    PASSWORD_LOGIN_REQUIRED,
    PASSWORD_ALREADY_SET,
    PASSKEY_INVALID,
    PASSKEY_CHALLENGE_EXPIRED,
    GOOGLE_TOKEN_INVALID,
    GOOGLE_EMAIL_NOT_VERIFIED,
    SIGN_IN_METHOD_UNAVAILABLE,
    CHALLENGE_REQUIRED,
    EMAIL_QUOTA_EXHAUSTED,
    DEVICE_IN_USE,
    MAIN_EXAM_REQUIRED,
  ];

  static ErrorEnvelopeErrorCodeEnum? fromJson(dynamic value) => ErrorEnvelopeErrorCodeEnumTypeTransformer().decode(value);

  static List<ErrorEnvelopeErrorCodeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ErrorEnvelopeErrorCodeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ErrorEnvelopeErrorCodeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ErrorEnvelopeErrorCodeEnum] to String,
/// and [decode] dynamic data back to [ErrorEnvelopeErrorCodeEnum].
class ErrorEnvelopeErrorCodeEnumTypeTransformer {
  factory ErrorEnvelopeErrorCodeEnumTypeTransformer() => _instance ??= const ErrorEnvelopeErrorCodeEnumTypeTransformer._();

  const ErrorEnvelopeErrorCodeEnumTypeTransformer._();

  String encode(ErrorEnvelopeErrorCodeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ErrorEnvelopeErrorCodeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ErrorEnvelopeErrorCodeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'VALIDATION_FAILED': return ErrorEnvelopeErrorCodeEnum.VALIDATION_FAILED;
        case r'UNAUTHENTICATED': return ErrorEnvelopeErrorCodeEnum.UNAUTHENTICATED;
        case r'FORBIDDEN': return ErrorEnvelopeErrorCodeEnum.FORBIDDEN;
        case r'NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.NOT_FOUND;
        case r'RATE_LIMITED': return ErrorEnvelopeErrorCodeEnum.RATE_LIMITED;
        case r'IDEMPOTENCY_KEY_REQUIRED': return ErrorEnvelopeErrorCodeEnum.IDEMPOTENCY_KEY_REQUIRED;
        case r'IDEMPOTENCY_KEY_REUSED': return ErrorEnvelopeErrorCodeEnum.IDEMPOTENCY_KEY_REUSED;
        case r'IDEMPOTENT_RESPONSE_UNAVAILABLE': return ErrorEnvelopeErrorCodeEnum.IDEMPOTENT_RESPONSE_UNAVAILABLE;
        case r'IDEMPOTENCY_IN_PROGRESS': return ErrorEnvelopeErrorCodeEnum.IDEMPOTENCY_IN_PROGRESS;
        case r'APP_UPDATE_REQUIRED': return ErrorEnvelopeErrorCodeEnum.APP_UPDATE_REQUIRED;
        case r'FEATURE_PAUSED': return ErrorEnvelopeErrorCodeEnum.FEATURE_PAUSED;
        case r'INTERNAL_ERROR': return ErrorEnvelopeErrorCodeEnum.INTERNAL_ERROR;
        case r'OTP_INVALID': return ErrorEnvelopeErrorCodeEnum.OTP_INVALID;
        case r'OTP_EXPIRED': return ErrorEnvelopeErrorCodeEnum.OTP_EXPIRED;
        case r'OTP_LOCKED': return ErrorEnvelopeErrorCodeEnum.OTP_LOCKED;
        case r'EMAIL_NOT_ALLOWED': return ErrorEnvelopeErrorCodeEnum.EMAIL_NOT_ALLOWED;
        case r'UNDER_18': return ErrorEnvelopeErrorCodeEnum.uNDER18;
        case r'DESK_2FA_REQUIRED': return ErrorEnvelopeErrorCodeEnum.dESK2FAREQUIRED;
        case r'TOTP_INVALID': return ErrorEnvelopeErrorCodeEnum.TOTP_INVALID;
        case r'TOTP_LOCKED': return ErrorEnvelopeErrorCodeEnum.TOTP_LOCKED;
        case r'CHALLENGE_EXPIRED': return ErrorEnvelopeErrorCodeEnum.CHALLENGE_EXPIRED;
        case r'DESK_NOT_ALLOWED': return ErrorEnvelopeErrorCodeEnum.DESK_NOT_ALLOWED;
        case r'SESSION_REVOKED': return ErrorEnvelopeErrorCodeEnum.SESSION_REVOKED;
        case r'CONSENT_REQUIRED': return ErrorEnvelopeErrorCodeEnum.CONSENT_REQUIRED;
        case r'EXAM_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.EXAM_NOT_FOUND;
        case r'LESSON_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.LESSON_NOT_FOUND;
        case r'LIMIT_REACHED': return ErrorEnvelopeErrorCodeEnum.LIMIT_REACHED;
        case r'PRACTICE_DAILY_LIMIT': return ErrorEnvelopeErrorCodeEnum.PRACTICE_DAILY_LIMIT;
        case r'AI_LIMIT_REACHED': return ErrorEnvelopeErrorCodeEnum.AI_LIMIT_REACHED;
        case r'AI_BUSY': return ErrorEnvelopeErrorCodeEnum.AI_BUSY;
        case r'AI_TOO_LARGE': return ErrorEnvelopeErrorCodeEnum.AI_TOO_LARGE;
        case r'AI_SLOW_DOWN': return ErrorEnvelopeErrorCodeEnum.AI_SLOW_DOWN;
        case r'GAMES_SLEEPING': return ErrorEnvelopeErrorCodeEnum.GAMES_SLEEPING;
        case r'RANKED_DAILY_CAP': return ErrorEnvelopeErrorCodeEnum.RANKED_DAILY_CAP;
        case r'DUEL_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.DUEL_NOT_FOUND;
        case r'DUEL_ALREADY_SUBMITTED': return ErrorEnvelopeErrorCodeEnum.DUEL_ALREADY_SUBMITTED;
        case r'DUEL_NO_QUESTIONS': return ErrorEnvelopeErrorCodeEnum.DUEL_NO_QUESTIONS;
        case r'DASH_NOT_ENOUGH_QUESTIONS': return ErrorEnvelopeErrorCodeEnum.DASH_NOT_ENOUGH_QUESTIONS;
        case r'DASH_ALREADY_PLAYED': return ErrorEnvelopeErrorCodeEnum.DASH_ALREADY_PLAYED;
        case r'DASH_RUN_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.DASH_RUN_NOT_FOUND;
        case r'DASH_COURSE_CHANGED': return ErrorEnvelopeErrorCodeEnum.DASH_COURSE_CHANGED;
        case r'DASH_PRACTICE_LOCKED': return ErrorEnvelopeErrorCodeEnum.DASH_PRACTICE_LOCKED;
        case r'TOPIC_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.TOPIC_NOT_FOUND;
        case r'QUESTION_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.QUESTION_NOT_FOUND;
        case r'CHECK_NOT_AVAILABLE': return ErrorEnvelopeErrorCodeEnum.CHECK_NOT_AVAILABLE;
        case r'TOPIC_LOCKED': return ErrorEnvelopeErrorCodeEnum.TOPIC_LOCKED;
        case r'CHECK_EXPIRED': return ErrorEnvelopeErrorCodeEnum.CHECK_EXPIRED;
        case r'CHECK_ALREADY_SUBMITTED': return ErrorEnvelopeErrorCodeEnum.CHECK_ALREADY_SUBMITTED;
        case r'GOLD_DAILY_LIMIT': return ErrorEnvelopeErrorCodeEnum.GOLD_DAILY_LIMIT;
        case r'PRO_REQUIRED': return ErrorEnvelopeErrorCodeEnum.PRO_REQUIRED;
        case r'PRACTICE_SESSION_CLOSED': return ErrorEnvelopeErrorCodeEnum.PRACTICE_SESSION_CLOSED;
        case r'MOCK_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.MOCK_NOT_FOUND;
        case r'MOCK_NOT_OPEN': return ErrorEnvelopeErrorCodeEnum.MOCK_NOT_OPEN;
        case r'MOCK_CLOSED': return ErrorEnvelopeErrorCodeEnum.MOCK_CLOSED;
        case r'MOCK_NOT_READY': return ErrorEnvelopeErrorCodeEnum.MOCK_NOT_READY;
        case r'MOCK_MONTHLY_LIMIT': return ErrorEnvelopeErrorCodeEnum.MOCK_MONTHLY_LIMIT;
        case r'MOCK_FREE_LIMIT': return ErrorEnvelopeErrorCodeEnum.MOCK_FREE_LIMIT;
        case r'MOCK_DEADLINE_PASSED': return ErrorEnvelopeErrorCodeEnum.MOCK_DEADLINE_PASSED;
        case r'MOCK_ALREADY_SUBMITTED': return ErrorEnvelopeErrorCodeEnum.MOCK_ALREADY_SUBMITTED;
        case r'PAPER_TYPE_NOT_SUPPORTED': return ErrorEnvelopeErrorCodeEnum.PAPER_TYPE_NOT_SUPPORTED;
        case r'RANK_NOT_READY': return ErrorEnvelopeErrorCodeEnum.RANK_NOT_READY;
        case r'PLAN_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.PLAN_NOT_FOUND;
        case r'REPORT_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.REPORT_NOT_FOUND;
        case r'WEBHOOK_UNAUTHORIZED': return ErrorEnvelopeErrorCodeEnum.WEBHOOK_UNAUTHORIZED;
        case r'WEBHOOK_REPLAYED': return ErrorEnvelopeErrorCodeEnum.WEBHOOK_REPLAYED;
        case r'EXAM_CHANGE_ALREADY_REVIEWED': return ErrorEnvelopeErrorCodeEnum.EXAM_CHANGE_ALREADY_REVIEWED;
        case r'ALREADY_REVIEWED': return ErrorEnvelopeErrorCodeEnum.ALREADY_REVIEWED;
        case r'REVIEW_NOTE_REQUIRED': return ErrorEnvelopeErrorCodeEnum.REVIEW_NOTE_REQUIRED;
        case r'ALERT_SOURCE_NOT_OFFICIAL': return ErrorEnvelopeErrorCodeEnum.ALERT_SOURCE_NOT_OFFICIAL;
        case r'SAME_PERSON_APPROVAL': return ErrorEnvelopeErrorCodeEnum.SAME_PERSON_APPROVAL;
        case r'FLAG_LOCKED': return ErrorEnvelopeErrorCodeEnum.FLAG_LOCKED;
        case r'PAPERS_SERVICE_NOT_SET_UP': return ErrorEnvelopeErrorCodeEnum.PAPERS_SERVICE_NOT_SET_UP;
        case r'PAPERS_SERVICE_UNAVAILABLE': return ErrorEnvelopeErrorCodeEnum.PAPERS_SERVICE_UNAVAILABLE;
        case r'PAYMENTS_NOT_SET_UP': return ErrorEnvelopeErrorCodeEnum.PAYMENTS_NOT_SET_UP;
        case r'GUEST_CANNOT_PAY': return ErrorEnvelopeErrorCodeEnum.GUEST_CANNOT_PAY;
        case r'PAYMENT_SIGNATURE_INVALID': return ErrorEnvelopeErrorCodeEnum.PAYMENT_SIGNATURE_INVALID;
        case r'ORDER_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.ORDER_NOT_FOUND;
        case r'PAYMENT_GATEWAY_ERROR': return ErrorEnvelopeErrorCodeEnum.PAYMENT_GATEWAY_ERROR;
        case r'NOT_ENOUGH_SPARKS': return ErrorEnvelopeErrorCodeEnum.NOT_ENOUGH_SPARKS;
        case r'NOT_ENOUGH_POINTS': return ErrorEnvelopeErrorCodeEnum.NOT_ENOUGH_POINTS;
        case r'NOT_FOR_SALE': return ErrorEnvelopeErrorCodeEnum.NOT_FOR_SALE;
        case r'COSMETIC_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.COSMETIC_NOT_FOUND;
        case r'NOT_OWNED': return ErrorEnvelopeErrorCodeEnum.NOT_OWNED;
        case r'KIND_CHANGE_REFUSED': return ErrorEnvelopeErrorCodeEnum.KIND_CHANGE_REFUSED;
        case r'ARTWORK_UPLOADS_DISABLED': return ErrorEnvelopeErrorCodeEnum.ARTWORK_UPLOADS_DISABLED;
        case r'POST_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.POST_NOT_FOUND;
        case r'BOOST_OFF': return ErrorEnvelopeErrorCodeEnum.BOOST_OFF;
        case r'BOOST_NOT_ALLOWED': return ErrorEnvelopeErrorCodeEnum.BOOST_NOT_ALLOWED;
        case r'BOOST_ALREADY_LIVE': return ErrorEnvelopeErrorCodeEnum.BOOST_ALREADY_LIVE;
        case r'POST_NOT_EDITABLE': return ErrorEnvelopeErrorCodeEnum.POST_NOT_EDITABLE;
        case r'FEED_RESTRICTED': return ErrorEnvelopeErrorCodeEnum.FEED_RESTRICTED;
        case r'IMAGE_UPLOADS_DISABLED': return ErrorEnvelopeErrorCodeEnum.IMAGE_UPLOADS_DISABLED;
        case r'IMAGE_UPLOAD_INVALID': return ErrorEnvelopeErrorCodeEnum.IMAGE_UPLOAD_INVALID;
        case r'SQUAD_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.SQUAD_NOT_FOUND;
        case r'SQUAD_NOT_MEMBER': return ErrorEnvelopeErrorCodeEnum.SQUAD_NOT_MEMBER;
        case r'SQUAD_FULL': return ErrorEnvelopeErrorCodeEnum.SQUAD_FULL;
        case r'SQUAD_LIMIT': return ErrorEnvelopeErrorCodeEnum.SQUAD_LIMIT;
        case r'SQUAD_INVITE_ONLY': return ErrorEnvelopeErrorCodeEnum.SQUAD_INVITE_ONLY;
        case r'JOIN_REQUEST_DECLINED': return ErrorEnvelopeErrorCodeEnum.JOIN_REQUEST_DECLINED;
        case r'SQUAD_MESSAGE_BLOCKED': return ErrorEnvelopeErrorCodeEnum.SQUAD_MESSAGE_BLOCKED;
        case r'SQUAD_RESTRICTED': return ErrorEnvelopeErrorCodeEnum.SQUAD_RESTRICTED;
        case r'NUDGE_TOO_SOON': return ErrorEnvelopeErrorCodeEnum.NUDGE_TOO_SOON;
        case r'CHAT_NOT_ADMIN': return ErrorEnvelopeErrorCodeEnum.CHAT_NOT_ADMIN;
        case r'CHAT_DELETE_EXPIRED': return ErrorEnvelopeErrorCodeEnum.CHAT_DELETE_EXPIRED;
        case r'DM_NOT_ALLOWED': return ErrorEnvelopeErrorCodeEnum.DM_NOT_ALLOWED;
        case r'FOCUS_NOT_RUNNING': return ErrorEnvelopeErrorCodeEnum.FOCUS_NOT_RUNNING;
        case r'CASE_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.CASE_NOT_FOUND;
        case r'CASE_ALREADY_DECIDED': return ErrorEnvelopeErrorCodeEnum.CASE_ALREADY_DECIDED;
        case r'MODERATION_REASON_REQUIRED': return ErrorEnvelopeErrorCodeEnum.MODERATION_REASON_REQUIRED;
        case r'APPEAL_EXISTS': return ErrorEnvelopeErrorCodeEnum.APPEAL_EXISTS;
        case r'APPEAL_SAME_MODERATOR': return ErrorEnvelopeErrorCodeEnum.APPEAL_SAME_MODERATOR;
        case r'TICKET_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.TICKET_NOT_FOUND;
        case r'STUDIO_INVALID': return ErrorEnvelopeErrorCodeEnum.STUDIO_INVALID;
        case r'STUDIO_NOT_DRAFT': return ErrorEnvelopeErrorCodeEnum.STUDIO_NOT_DRAFT;
        case r'REVIEW_SOURCE_MISSING': return ErrorEnvelopeErrorCodeEnum.REVIEW_SOURCE_MISSING;
        case r'SYNC_ACTION_TOO_OLD': return ErrorEnvelopeErrorCodeEnum.SYNC_ACTION_TOO_OLD;
        case r'EXPO_CHALLENGE_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.EXPO_CHALLENGE_NOT_FOUND;
        case r'EXPO_CHALLENGE_EXPIRED': return ErrorEnvelopeErrorCodeEnum.EXPO_CHALLENGE_EXPIRED;
        case r'EXPO_CHALLENGE_ALREADY_SUBMITTED': return ErrorEnvelopeErrorCodeEnum.EXPO_CHALLENGE_ALREADY_SUBMITTED;
        case r'EXPO_CHALLENGE_UNAVAILABLE': return ErrorEnvelopeErrorCodeEnum.EXPO_CHALLENGE_UNAVAILABLE;
        case r'EXPO_CHALLENGE_NOT_PASSED': return ErrorEnvelopeErrorCodeEnum.EXPO_CHALLENGE_NOT_PASSED;
        case r'STICKER_CODE_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.STICKER_CODE_NOT_FOUND;
        case r'STICKER_CODE_ALREADY_REDEEMED': return ErrorEnvelopeErrorCodeEnum.STICKER_CODE_ALREADY_REDEEMED;
        case r'ROLE_NOT_ALLOWED': return ErrorEnvelopeErrorCodeEnum.ROLE_NOT_ALLOWED;
        case r'USER_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.USER_NOT_FOUND;
        case r'LAST_ADMIN': return ErrorEnvelopeErrorCodeEnum.LAST_ADMIN;
        case r'FIREWALL_VIOLATION': return ErrorEnvelopeErrorCodeEnum.FIREWALL_VIOLATION;
        case r'CHEST_LOCKED': return ErrorEnvelopeErrorCodeEnum.CHEST_LOCKED;
        case r'GUEST_NOT_ALLOWED': return ErrorEnvelopeErrorCodeEnum.GUEST_NOT_ALLOWED;
        case r'PURCHASE_NOT_VERIFIED': return ErrorEnvelopeErrorCodeEnum.PURCHASE_NOT_VERIFIED;
        case r'SPENDING_LIMIT_REACHED': return ErrorEnvelopeErrorCodeEnum.SPENDING_LIMIT_REACHED;
        case r'REFERRAL_CODE_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.REFERRAL_CODE_NOT_FOUND;
        case r'REFERRAL_ALREADY_CLAIMED': return ErrorEnvelopeErrorCodeEnum.REFERRAL_ALREADY_CLAIMED;
        case r'REFERRAL_OWN_CODE': return ErrorEnvelopeErrorCodeEnum.REFERRAL_OWN_CODE;
        case r'REFERRAL_CLAIM_CLOSED': return ErrorEnvelopeErrorCodeEnum.REFERRAL_CLAIM_CLOSED;
        case r'REFERRAL_MUTUAL': return ErrorEnvelopeErrorCodeEnum.REFERRAL_MUTUAL;
        case r'MINOR_RESTRICTED': return ErrorEnvelopeErrorCodeEnum.MINOR_RESTRICTED;
        case r'PROFILE_REQUIRED': return ErrorEnvelopeErrorCodeEnum.PROFILE_REQUIRED;
        case r'ACCOUNT_PAUSED': return ErrorEnvelopeErrorCodeEnum.ACCOUNT_PAUSED;
        case r'UNDER_13': return ErrorEnvelopeErrorCodeEnum.uNDER13;
        case r'NOT_A_MINOR': return ErrorEnvelopeErrorCodeEnum.NOT_A_MINOR;
        case r'GUARDIAN_CODE_INVALID': return ErrorEnvelopeErrorCodeEnum.GUARDIAN_CODE_INVALID;
        case r'GUARDIAN_CODE_LOCKED': return ErrorEnvelopeErrorCodeEnum.GUARDIAN_CODE_LOCKED;
        case r'GUARDIAN_REQUEST_EXPIRED': return ErrorEnvelopeErrorCodeEnum.GUARDIAN_REQUEST_EXPIRED;
        case r'GUARDIAN_PAIRING_INVALID': return ErrorEnvelopeErrorCodeEnum.GUARDIAN_PAIRING_INVALID;
        case r'GUARDIAN_SAME_PERSON': return ErrorEnvelopeErrorCodeEnum.GUARDIAN_SAME_PERSON;
        case r'GUARDIAN_NOT_ADULT': return ErrorEnvelopeErrorCodeEnum.GUARDIAN_NOT_ADULT;
        case r'GUARDIAN_LINK_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.GUARDIAN_LINK_NOT_FOUND;
        case r'GUARDIAN_NOTICE_OUTDATED': return ErrorEnvelopeErrorCodeEnum.GUARDIAN_NOTICE_OUTDATED;
        case r'PRICE_CONFIRMATION_REQUIRED': return ErrorEnvelopeErrorCodeEnum.PRICE_CONFIRMATION_REQUIRED;
        case r'INSTITUTION_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.INSTITUTION_NOT_FOUND;
        case r'INSTITUTION_SUSPENDED': return ErrorEnvelopeErrorCodeEnum.INSTITUTION_SUSPENDED;
        case r'INSTITUTE_CODE_INVALID': return ErrorEnvelopeErrorCodeEnum.INSTITUTE_CODE_INVALID;
        case r'INSTITUTE_ALREADY_JOINED': return ErrorEnvelopeErrorCodeEnum.INSTITUTE_ALREADY_JOINED;
        case r'INSTITUTE_CONSENT_REQUIRED': return ErrorEnvelopeErrorCodeEnum.INSTITUTE_CONSENT_REQUIRED;
        case r'INSTITUTE_NOTICE_CHANGED': return ErrorEnvelopeErrorCodeEnum.INSTITUTE_NOTICE_CHANGED;
        case r'INSTITUTE_NO_SEATS': return ErrorEnvelopeErrorCodeEnum.INSTITUTE_NO_SEATS;
        case r'INSTITUTE_NOT_JOINED': return ErrorEnvelopeErrorCodeEnum.INSTITUTE_NOT_JOINED;
        case r'SEAT_PLAN_INVALID': return ErrorEnvelopeErrorCodeEnum.SEAT_PLAN_INVALID;
        case r'ROOM_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.ROOM_NOT_FOUND;
        case r'ROOM_FULL': return ErrorEnvelopeErrorCodeEnum.ROOM_FULL;
        case r'ROOM_CLOSED': return ErrorEnvelopeErrorCodeEnum.ROOM_CLOSED;
        case r'ROOM_NOT_IN': return ErrorEnvelopeErrorCodeEnum.ROOM_NOT_IN;
        case r'ROOM_INVITE_ONLY': return ErrorEnvelopeErrorCodeEnum.ROOM_INVITE_ONLY;
        case r'ROOM_NOT_OWNER': return ErrorEnvelopeErrorCodeEnum.ROOM_NOT_OWNER;
        case r'ROOM_REMOVED': return ErrorEnvelopeErrorCodeEnum.ROOM_REMOVED;
        case r'ROOM_SIGNAL_TOO_LARGE': return ErrorEnvelopeErrorCodeEnum.ROOM_SIGNAL_TOO_LARGE;
        case r'ROOM_SIGNAL_RATE': return ErrorEnvelopeErrorCodeEnum.ROOM_SIGNAL_RATE;
        case r'ESSENTIAL_APP': return ErrorEnvelopeErrorCodeEnum.ESSENTIAL_APP;
        case r'CALENDAR_FEED_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.CALENDAR_FEED_NOT_FOUND;
        case r'SUBSCRIPTION_EXISTS': return ErrorEnvelopeErrorCodeEnum.SUBSCRIPTION_EXISTS;
        case r'SUBJECT_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.SUBJECT_NOT_FOUND;
        case r'SUBJECT_CODE_TAKEN': return ErrorEnvelopeErrorCodeEnum.SUBJECT_CODE_TAKEN;
        case r'TOPIC_CODE_TAKEN': return ErrorEnvelopeErrorCodeEnum.TOPIC_CODE_TAKEN;
        case r'AI_DRAFTS_OFF': return ErrorEnvelopeErrorCodeEnum.AI_DRAFTS_OFF;
        case r'PAPER_QUESTION_DECIDED': return ErrorEnvelopeErrorCodeEnum.PAPER_QUESTION_DECIDED;
        case r'PAPER_SOURCE_DISABLED': return ErrorEnvelopeErrorCodeEnum.PAPER_SOURCE_DISABLED;
        case r'PAPER_NOT_READY': return ErrorEnvelopeErrorCodeEnum.PAPER_NOT_READY;
        case r'PAPER_REVIEW_NOT_CONFIRMED': return ErrorEnvelopeErrorCodeEnum.PAPER_REVIEW_NOT_CONFIRMED;
        case r'MEDIA_UPLOADS_DISABLED': return ErrorEnvelopeErrorCodeEnum.MEDIA_UPLOADS_DISABLED;
        case r'SELF_ROLE_EDIT': return ErrorEnvelopeErrorCodeEnum.SELF_ROLE_EDIT;
        case r'REASON_REQUIRED': return ErrorEnvelopeErrorCodeEnum.REASON_REQUIRED;
        case r'DESK_REAUTH_REQUIRED': return ErrorEnvelopeErrorCodeEnum.DESK_REAUTH_REQUIRED;
        case r'SELF_LOCKOUT': return ErrorEnvelopeErrorCodeEnum.SELF_LOCKOUT;
        case r'PERMISSION_INVALID': return ErrorEnvelopeErrorCodeEnum.PERMISSION_INVALID;
        case r'PAYMENT_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.PAYMENT_NOT_FOUND;
        case r'REFUND_NOT_ALLOWED': return ErrorEnvelopeErrorCodeEnum.REFUND_NOT_ALLOWED;
        case r'REFUND_FAILED': return ErrorEnvelopeErrorCodeEnum.REFUND_FAILED;
        case r'INVITE_INVALID': return ErrorEnvelopeErrorCodeEnum.INVITE_INVALID;
        case r'INVITE_EXPIRED': return ErrorEnvelopeErrorCodeEnum.INVITE_EXPIRED;
        case r'INVITE_EMAIL_MISMATCH': return ErrorEnvelopeErrorCodeEnum.INVITE_EMAIL_MISMATCH;
        case r'INVITE_ALREADY_USED': return ErrorEnvelopeErrorCodeEnum.INVITE_ALREADY_USED;
        case r'CHALLENGE_NOT_FOUND': return ErrorEnvelopeErrorCodeEnum.CHALLENGE_NOT_FOUND;
        case r'CHALLENGE_NOT_READY': return ErrorEnvelopeErrorCodeEnum.CHALLENGE_NOT_READY;
        case r'CHALLENGE_PREFIX_TAKEN': return ErrorEnvelopeErrorCodeEnum.CHALLENGE_PREFIX_TAKEN;
        case r'CHALLENGE_LOCKED': return ErrorEnvelopeErrorCodeEnum.CHALLENGE_LOCKED;
        case r'INVALID_CREDENTIALS': return ErrorEnvelopeErrorCodeEnum.INVALID_CREDENTIALS;
        case r'PASSWORD_LOGIN_REQUIRED': return ErrorEnvelopeErrorCodeEnum.PASSWORD_LOGIN_REQUIRED;
        case r'PASSWORD_ALREADY_SET': return ErrorEnvelopeErrorCodeEnum.PASSWORD_ALREADY_SET;
        case r'PASSKEY_INVALID': return ErrorEnvelopeErrorCodeEnum.PASSKEY_INVALID;
        case r'PASSKEY_CHALLENGE_EXPIRED': return ErrorEnvelopeErrorCodeEnum.PASSKEY_CHALLENGE_EXPIRED;
        case r'GOOGLE_TOKEN_INVALID': return ErrorEnvelopeErrorCodeEnum.GOOGLE_TOKEN_INVALID;
        case r'GOOGLE_EMAIL_NOT_VERIFIED': return ErrorEnvelopeErrorCodeEnum.GOOGLE_EMAIL_NOT_VERIFIED;
        case r'SIGN_IN_METHOD_UNAVAILABLE': return ErrorEnvelopeErrorCodeEnum.SIGN_IN_METHOD_UNAVAILABLE;
        case r'CHALLENGE_REQUIRED': return ErrorEnvelopeErrorCodeEnum.CHALLENGE_REQUIRED;
        case r'EMAIL_QUOTA_EXHAUSTED': return ErrorEnvelopeErrorCodeEnum.EMAIL_QUOTA_EXHAUSTED;
        case r'DEVICE_IN_USE': return ErrorEnvelopeErrorCodeEnum.DEVICE_IN_USE;
        case r'MAIN_EXAM_REQUIRED': return ErrorEnvelopeErrorCodeEnum.MAIN_EXAM_REQUIRED;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ErrorEnvelopeErrorCodeEnumTypeTransformer] instance.
  static ErrorEnvelopeErrorCodeEnumTypeTransformer? _instance;
}


