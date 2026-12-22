//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianChild {
  /// Returns a new [GuardianChild] instance.
  GuardianChild({
    required this.childId,
    required this.displayName,
    required this.status,
    required this.consentVersion,
    required this.consentedAt,
    required this.pausedAt,
    required this.adultOn,
  });

  String childId;

  String displayName;

  GuardianChildStatusEnum status;

  String consentVersion;

  DateTime consentedAt;

  DateTime? pausedAt;

  DateTime? adultOn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianChild &&
    other.childId == childId &&
    other.displayName == displayName &&
    other.status == status &&
    other.consentVersion == consentVersion &&
    other.consentedAt == consentedAt &&
    other.pausedAt == pausedAt &&
    other.adultOn == adultOn;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (childId.hashCode) +
    (displayName.hashCode) +
    (status.hashCode) +
    (consentVersion.hashCode) +
    (consentedAt.hashCode) +
    (pausedAt == null ? 0 : pausedAt!.hashCode) +
    (adultOn == null ? 0 : adultOn!.hashCode);

  @override
  String toString() => 'GuardianChild[childId=$childId, displayName=$displayName, status=$status, consentVersion=$consentVersion, consentedAt=$consentedAt, pausedAt=$pausedAt, adultOn=$adultOn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'childId'] = this.childId;
      json[r'displayName'] = this.displayName;
      json[r'status'] = this.status;
      json[r'consentVersion'] = this.consentVersion;
      json[r'consentedAt'] = this.consentedAt.toUtc().toIso8601String();
    if (this.pausedAt != null) {
      json[r'pausedAt'] = this.pausedAt!.toUtc().toIso8601String();
    } else {
      json[r'pausedAt'] = null;
    }
    if (this.adultOn != null) {
      json[r'adultOn'] = _dateFormatter.format(this.adultOn!.toUtc());
    } else {
      json[r'adultOn'] = null;
    }
    return json;
  }

  /// Returns a new [GuardianChild] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianChild? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianChild[$key]" is missing from JSON.');
        });
        assert(json[r'childId'] != null, 'Required key "GuardianChild[childId]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "GuardianChild[displayName]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "GuardianChild[status]" has a null value in JSON.');
        assert(json[r'consentVersion'] != null, 'Required key "GuardianChild[consentVersion]" has a null value in JSON.');
        assert(json[r'consentedAt'] != null, 'Required key "GuardianChild[consentedAt]" has a null value in JSON.');
        return true;
      }());

      return GuardianChild(
        childId: mapValueOfType<String>(json, r'childId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        status: GuardianChildStatusEnum.fromJson(json[r'status'])!,
        consentVersion: mapValueOfType<String>(json, r'consentVersion')!,
        consentedAt: mapDateTime(json, r'consentedAt', r'')!,
        pausedAt: mapDateTime(json, r'pausedAt', r''),
        adultOn: mapDateTime(json, r'adultOn', r''),
      );
    }
    return null;
  }

  static List<GuardianChild> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianChild>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianChild.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianChild> mapFromJson(dynamic json) {
    final map = <String, GuardianChild>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianChild.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianChild-objects as value to a dart map
  static Map<String, List<GuardianChild>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianChild>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianChild.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'childId',
    'displayName',
    'status',
    'consentVersion',
    'consentedAt',
    'pausedAt',
    'adultOn',
  };
}


class GuardianChildStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const GuardianChildStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const active = GuardianChildStatusEnum._(r'active');
  static const paused = GuardianChildStatusEnum._(r'paused');
  static const adult = GuardianChildStatusEnum._(r'adult');
  static const ended = GuardianChildStatusEnum._(r'ended');

  /// List of all possible values in this [enum][GuardianChildStatusEnum].
  static const values = <GuardianChildStatusEnum>[
    active,
    paused,
    adult,
    ended,
  ];

  static GuardianChildStatusEnum? fromJson(dynamic value) => GuardianChildStatusEnumTypeTransformer().decode(value);

  static List<GuardianChildStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianChildStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianChildStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [GuardianChildStatusEnum] to String,
/// and [decode] dynamic data back to [GuardianChildStatusEnum].
class GuardianChildStatusEnumTypeTransformer {
  factory GuardianChildStatusEnumTypeTransformer() => _instance ??= const GuardianChildStatusEnumTypeTransformer._();

  const GuardianChildStatusEnumTypeTransformer._();

  String encode(GuardianChildStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a GuardianChildStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  GuardianChildStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'active': return GuardianChildStatusEnum.active;
        case r'paused': return GuardianChildStatusEnum.paused;
        case r'adult': return GuardianChildStatusEnum.adult;
        case r'ended': return GuardianChildStatusEnum.ended;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [GuardianChildStatusEnumTypeTransformer] instance.
  static GuardianChildStatusEnumTypeTransformer? _instance;
}


