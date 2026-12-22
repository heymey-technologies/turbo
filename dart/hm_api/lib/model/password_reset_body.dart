//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PasswordResetBody {
  /// Returns a new [PasswordResetBody] instance.
  PasswordResetBody({
    required this.email,
    required this.code,
    required this.password,
    required this.deviceId,
    required this.platform,
  });

  String email;

  String code;

  String password;

  String deviceId;

  PasswordResetBodyPlatformEnum platform;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PasswordResetBody &&
    other.email == email &&
    other.code == code &&
    other.password == password &&
    other.deviceId == deviceId &&
    other.platform == platform;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (email.hashCode) +
    (code.hashCode) +
    (password.hashCode) +
    (deviceId.hashCode) +
    (platform.hashCode);

  @override
  String toString() => 'PasswordResetBody[email=$email, code=$code, password=$password, deviceId=$deviceId, platform=$platform]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'email'] = this.email;
      json[r'code'] = this.code;
      json[r'password'] = this.password;
      json[r'deviceId'] = this.deviceId;
      json[r'platform'] = this.platform;
    return json;
  }

  /// Returns a new [PasswordResetBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PasswordResetBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PasswordResetBody[$key]" is missing from JSON.');
        });
        assert(json[r'email'] != null, 'Required key "PasswordResetBody[email]" has a null value in JSON.');
        assert(json[r'code'] != null, 'Required key "PasswordResetBody[code]" has a null value in JSON.');
        assert(json[r'password'] != null, 'Required key "PasswordResetBody[password]" has a null value in JSON.');
        assert(json[r'deviceId'] != null, 'Required key "PasswordResetBody[deviceId]" has a null value in JSON.');
        assert(json[r'platform'] != null, 'Required key "PasswordResetBody[platform]" has a null value in JSON.');
        return true;
      }());

      return PasswordResetBody(
        email: mapValueOfType<String>(json, r'email')!,
        code: mapValueOfType<String>(json, r'code')!,
        password: mapValueOfType<String>(json, r'password')!,
        deviceId: mapValueOfType<String>(json, r'deviceId')!,
        platform: PasswordResetBodyPlatformEnum.fromJson(json[r'platform'])!,
      );
    }
    return null;
  }

  static List<PasswordResetBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PasswordResetBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PasswordResetBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PasswordResetBody> mapFromJson(dynamic json) {
    final map = <String, PasswordResetBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PasswordResetBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PasswordResetBody-objects as value to a dart map
  static Map<String, List<PasswordResetBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PasswordResetBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PasswordResetBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'email',
    'code',
    'password',
    'deviceId',
    'platform',
  };
}


class PasswordResetBodyPlatformEnum {
  /// Instantiate a new enum with the provided [value].
  const PasswordResetBodyPlatformEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const android = PasswordResetBodyPlatformEnum._(r'android');
  static const ios = PasswordResetBodyPlatformEnum._(r'ios');
  static const web = PasswordResetBodyPlatformEnum._(r'web');

  /// List of all possible values in this [enum][PasswordResetBodyPlatformEnum].
  static const values = <PasswordResetBodyPlatformEnum>[
    android,
    ios,
    web,
  ];

  static PasswordResetBodyPlatformEnum? fromJson(dynamic value) => PasswordResetBodyPlatformEnumTypeTransformer().decode(value);

  static List<PasswordResetBodyPlatformEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PasswordResetBodyPlatformEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PasswordResetBodyPlatformEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PasswordResetBodyPlatformEnum] to String,
/// and [decode] dynamic data back to [PasswordResetBodyPlatformEnum].
class PasswordResetBodyPlatformEnumTypeTransformer {
  factory PasswordResetBodyPlatformEnumTypeTransformer() => _instance ??= const PasswordResetBodyPlatformEnumTypeTransformer._();

  const PasswordResetBodyPlatformEnumTypeTransformer._();

  String encode(PasswordResetBodyPlatformEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PasswordResetBodyPlatformEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PasswordResetBodyPlatformEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'android': return PasswordResetBodyPlatformEnum.android;
        case r'ios': return PasswordResetBodyPlatformEnum.ios;
        case r'web': return PasswordResetBodyPlatformEnum.web;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PasswordResetBodyPlatformEnumTypeTransformer] instance.
  static PasswordResetBodyPlatformEnumTypeTransformer? _instance;
}


