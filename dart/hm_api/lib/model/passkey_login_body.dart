//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PasskeyLoginBody {
  /// Returns a new [PasskeyLoginBody] instance.
  PasskeyLoginBody({
    required this.ceremonyId,
    this.credential = const {},
    required this.deviceId,
    required this.platform,
  });

  String ceremonyId;

  Map<String, Object> credential;

  String deviceId;

  PasskeyLoginBodyPlatformEnum platform;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PasskeyLoginBody &&
    other.ceremonyId == ceremonyId &&
    _deepEquality.equals(other.credential, credential) &&
    other.deviceId == deviceId &&
    other.platform == platform;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ceremonyId.hashCode) +
    (credential.hashCode) +
    (deviceId.hashCode) +
    (platform.hashCode);

  @override
  String toString() => 'PasskeyLoginBody[ceremonyId=$ceremonyId, credential=$credential, deviceId=$deviceId, platform=$platform]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ceremonyId'] = this.ceremonyId;
      json[r'credential'] = this.credential;
      json[r'deviceId'] = this.deviceId;
      json[r'platform'] = this.platform;
    return json;
  }

  /// Returns a new [PasskeyLoginBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PasskeyLoginBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PasskeyLoginBody[$key]" is missing from JSON.');
        });
        assert(json[r'ceremonyId'] != null, 'Required key "PasskeyLoginBody[ceremonyId]" has a null value in JSON.');
        assert(json[r'credential'] != null, 'Required key "PasskeyLoginBody[credential]" has a null value in JSON.');
        assert(json[r'deviceId'] != null, 'Required key "PasskeyLoginBody[deviceId]" has a null value in JSON.');
        assert(json[r'platform'] != null, 'Required key "PasskeyLoginBody[platform]" has a null value in JSON.');
        return true;
      }());

      return PasskeyLoginBody(
        ceremonyId: mapValueOfType<String>(json, r'ceremonyId')!,
        credential: mapCastOfType<String, Object>(json, r'credential')!,
        deviceId: mapValueOfType<String>(json, r'deviceId')!,
        platform: PasskeyLoginBodyPlatformEnum.fromJson(json[r'platform'])!,
      );
    }
    return null;
  }

  static List<PasskeyLoginBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PasskeyLoginBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PasskeyLoginBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PasskeyLoginBody> mapFromJson(dynamic json) {
    final map = <String, PasskeyLoginBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PasskeyLoginBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PasskeyLoginBody-objects as value to a dart map
  static Map<String, List<PasskeyLoginBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PasskeyLoginBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PasskeyLoginBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ceremonyId',
    'credential',
    'deviceId',
    'platform',
  };
}


class PasskeyLoginBodyPlatformEnum {
  /// Instantiate a new enum with the provided [value].
  const PasskeyLoginBodyPlatformEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const android = PasskeyLoginBodyPlatformEnum._(r'android');
  static const ios = PasskeyLoginBodyPlatformEnum._(r'ios');
  static const web = PasskeyLoginBodyPlatformEnum._(r'web');

  /// List of all possible values in this [enum][PasskeyLoginBodyPlatformEnum].
  static const values = <PasskeyLoginBodyPlatformEnum>[
    android,
    ios,
    web,
  ];

  static PasskeyLoginBodyPlatformEnum? fromJson(dynamic value) => PasskeyLoginBodyPlatformEnumTypeTransformer().decode(value);

  static List<PasskeyLoginBodyPlatformEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PasskeyLoginBodyPlatformEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PasskeyLoginBodyPlatformEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PasskeyLoginBodyPlatformEnum] to String,
/// and [decode] dynamic data back to [PasskeyLoginBodyPlatformEnum].
class PasskeyLoginBodyPlatformEnumTypeTransformer {
  factory PasskeyLoginBodyPlatformEnumTypeTransformer() => _instance ??= const PasskeyLoginBodyPlatformEnumTypeTransformer._();

  const PasskeyLoginBodyPlatformEnumTypeTransformer._();

  String encode(PasskeyLoginBodyPlatformEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PasskeyLoginBodyPlatformEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PasskeyLoginBodyPlatformEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'android': return PasskeyLoginBodyPlatformEnum.android;
        case r'ios': return PasskeyLoginBodyPlatformEnum.ios;
        case r'web': return PasskeyLoginBodyPlatformEnum.web;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PasskeyLoginBodyPlatformEnumTypeTransformer] instance.
  static PasskeyLoginBodyPlatformEnumTypeTransformer? _instance;
}


