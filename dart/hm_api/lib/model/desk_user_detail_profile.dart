//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailProfile {
  /// Returns a new [DeskUserDetailProfile] instance.
  DeskUserDetailProfile({
    required this.id,
    required this.displayName,
    required this.avatarKey,
    required this.joinedAt,
    required this.lastActiveAt,
    required this.plan,
    required this.planEndsAt,
    required this.ageBand,
    required this.onboarding,
    required this.dailyGoalMinutes,
    required this.maskedEmail,
    required this.isGuest,
    required this.restricted,
  });

  String id;

  String displayName;

  String? avatarKey;

  DateTime joinedAt;

  DateTime? lastActiveAt;

  DeskUserDetailProfilePlanEnum plan;

  DateTime? planEndsAt;

  String ageBand;

  DeskUserDetailProfileOnboardingEnum onboarding;

  int? dailyGoalMinutes;

  String? maskedEmail;

  bool isGuest;

  bool restricted;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailProfile &&
    other.id == id &&
    other.displayName == displayName &&
    other.avatarKey == avatarKey &&
    other.joinedAt == joinedAt &&
    other.lastActiveAt == lastActiveAt &&
    other.plan == plan &&
    other.planEndsAt == planEndsAt &&
    other.ageBand == ageBand &&
    other.onboarding == onboarding &&
    other.dailyGoalMinutes == dailyGoalMinutes &&
    other.maskedEmail == maskedEmail &&
    other.isGuest == isGuest &&
    other.restricted == restricted;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (displayName.hashCode) +
    (avatarKey == null ? 0 : avatarKey!.hashCode) +
    (joinedAt.hashCode) +
    (lastActiveAt == null ? 0 : lastActiveAt!.hashCode) +
    (plan.hashCode) +
    (planEndsAt == null ? 0 : planEndsAt!.hashCode) +
    (ageBand.hashCode) +
    (onboarding.hashCode) +
    (dailyGoalMinutes == null ? 0 : dailyGoalMinutes!.hashCode) +
    (maskedEmail == null ? 0 : maskedEmail!.hashCode) +
    (isGuest.hashCode) +
    (restricted.hashCode);

  @override
  String toString() => 'DeskUserDetailProfile[id=$id, displayName=$displayName, avatarKey=$avatarKey, joinedAt=$joinedAt, lastActiveAt=$lastActiveAt, plan=$plan, planEndsAt=$planEndsAt, ageBand=$ageBand, onboarding=$onboarding, dailyGoalMinutes=$dailyGoalMinutes, maskedEmail=$maskedEmail, isGuest=$isGuest, restricted=$restricted]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'displayName'] = this.displayName;
    if (this.avatarKey != null) {
      json[r'avatarKey'] = this.avatarKey;
    } else {
      json[r'avatarKey'] = null;
    }
      json[r'joinedAt'] = this.joinedAt.toUtc().toIso8601String();
    if (this.lastActiveAt != null) {
      json[r'lastActiveAt'] = this.lastActiveAt!.toUtc().toIso8601String();
    } else {
      json[r'lastActiveAt'] = null;
    }
      json[r'plan'] = this.plan;
    if (this.planEndsAt != null) {
      json[r'planEndsAt'] = this.planEndsAt!.toUtc().toIso8601String();
    } else {
      json[r'planEndsAt'] = null;
    }
      json[r'ageBand'] = this.ageBand;
      json[r'onboarding'] = this.onboarding;
    if (this.dailyGoalMinutes != null) {
      json[r'dailyGoalMinutes'] = this.dailyGoalMinutes;
    } else {
      json[r'dailyGoalMinutes'] = null;
    }
    if (this.maskedEmail != null) {
      json[r'maskedEmail'] = this.maskedEmail;
    } else {
      json[r'maskedEmail'] = null;
    }
      json[r'isGuest'] = this.isGuest;
      json[r'restricted'] = this.restricted;
    return json;
  }

  /// Returns a new [DeskUserDetailProfile] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailProfile? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailProfile[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskUserDetailProfile[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "DeskUserDetailProfile[displayName]" has a null value in JSON.');
        assert(json[r'joinedAt'] != null, 'Required key "DeskUserDetailProfile[joinedAt]" has a null value in JSON.');
        assert(json[r'plan'] != null, 'Required key "DeskUserDetailProfile[plan]" has a null value in JSON.');
        assert(json[r'ageBand'] != null, 'Required key "DeskUserDetailProfile[ageBand]" has a null value in JSON.');
        assert(json[r'onboarding'] != null, 'Required key "DeskUserDetailProfile[onboarding]" has a null value in JSON.');
        assert(json[r'isGuest'] != null, 'Required key "DeskUserDetailProfile[isGuest]" has a null value in JSON.');
        assert(json[r'restricted'] != null, 'Required key "DeskUserDetailProfile[restricted]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailProfile(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarKey: mapValueOfType<String>(json, r'avatarKey'),
        joinedAt: mapDateTime(json, r'joinedAt', r'')!,
        lastActiveAt: mapDateTime(json, r'lastActiveAt', r''),
        plan: DeskUserDetailProfilePlanEnum.fromJson(json[r'plan'])!,
        planEndsAt: mapDateTime(json, r'planEndsAt', r''),
        ageBand: mapValueOfType<String>(json, r'ageBand')!,
        onboarding: DeskUserDetailProfileOnboardingEnum.fromJson(json[r'onboarding'])!,
        dailyGoalMinutes: mapValueOfType<int>(json, r'dailyGoalMinutes'),
        maskedEmail: mapValueOfType<String>(json, r'maskedEmail'),
        isGuest: mapValueOfType<bool>(json, r'isGuest')!,
        restricted: mapValueOfType<bool>(json, r'restricted')!,
      );
    }
    return null;
  }

  static List<DeskUserDetailProfile> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailProfile>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailProfile.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailProfile> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailProfile>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailProfile.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailProfile-objects as value to a dart map
  static Map<String, List<DeskUserDetailProfile>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailProfile>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailProfile.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'displayName',
    'avatarKey',
    'joinedAt',
    'lastActiveAt',
    'plan',
    'planEndsAt',
    'ageBand',
    'onboarding',
    'dailyGoalMinutes',
    'maskedEmail',
    'isGuest',
    'restricted',
  };
}


class DeskUserDetailProfilePlanEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskUserDetailProfilePlanEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const free = DeskUserDetailProfilePlanEnum._(r'free');
  static const pro = DeskUserDetailProfilePlanEnum._(r'pro');

  /// List of all possible values in this [enum][DeskUserDetailProfilePlanEnum].
  static const values = <DeskUserDetailProfilePlanEnum>[
    free,
    pro,
  ];

  static DeskUserDetailProfilePlanEnum? fromJson(dynamic value) => DeskUserDetailProfilePlanEnumTypeTransformer().decode(value);

  static List<DeskUserDetailProfilePlanEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailProfilePlanEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailProfilePlanEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskUserDetailProfilePlanEnum] to String,
/// and [decode] dynamic data back to [DeskUserDetailProfilePlanEnum].
class DeskUserDetailProfilePlanEnumTypeTransformer {
  factory DeskUserDetailProfilePlanEnumTypeTransformer() => _instance ??= const DeskUserDetailProfilePlanEnumTypeTransformer._();

  const DeskUserDetailProfilePlanEnumTypeTransformer._();

  String encode(DeskUserDetailProfilePlanEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskUserDetailProfilePlanEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskUserDetailProfilePlanEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'free': return DeskUserDetailProfilePlanEnum.free;
        case r'pro': return DeskUserDetailProfilePlanEnum.pro;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskUserDetailProfilePlanEnumTypeTransformer] instance.
  static DeskUserDetailProfilePlanEnumTypeTransformer? _instance;
}



class DeskUserDetailProfileOnboardingEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskUserDetailProfileOnboardingEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const profilePending = DeskUserDetailProfileOnboardingEnum._(r'profile_pending');
  static const trackPending = DeskUserDetailProfileOnboardingEnum._(r'track_pending');
  static const complete = DeskUserDetailProfileOnboardingEnum._(r'complete');

  /// List of all possible values in this [enum][DeskUserDetailProfileOnboardingEnum].
  static const values = <DeskUserDetailProfileOnboardingEnum>[
    profilePending,
    trackPending,
    complete,
  ];

  static DeskUserDetailProfileOnboardingEnum? fromJson(dynamic value) => DeskUserDetailProfileOnboardingEnumTypeTransformer().decode(value);

  static List<DeskUserDetailProfileOnboardingEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailProfileOnboardingEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailProfileOnboardingEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskUserDetailProfileOnboardingEnum] to String,
/// and [decode] dynamic data back to [DeskUserDetailProfileOnboardingEnum].
class DeskUserDetailProfileOnboardingEnumTypeTransformer {
  factory DeskUserDetailProfileOnboardingEnumTypeTransformer() => _instance ??= const DeskUserDetailProfileOnboardingEnumTypeTransformer._();

  const DeskUserDetailProfileOnboardingEnumTypeTransformer._();

  String encode(DeskUserDetailProfileOnboardingEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskUserDetailProfileOnboardingEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskUserDetailProfileOnboardingEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'profile_pending': return DeskUserDetailProfileOnboardingEnum.profilePending;
        case r'track_pending': return DeskUserDetailProfileOnboardingEnum.trackPending;
        case r'complete': return DeskUserDetailProfileOnboardingEnum.complete;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskUserDetailProfileOnboardingEnumTypeTransformer] instance.
  static DeskUserDetailProfileOnboardingEnumTypeTransformer? _instance;
}


