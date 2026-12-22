//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PasswordLoginBody {
  /// Returns a new [PasswordLoginBody] instance.
  PasswordLoginBody({
    required this.email,
    required this.password,
    required this.deviceId,
    required this.platform,
    this.client,
  });

  String email;

  String password;

  String deviceId;

  PasswordLoginBodyPlatformEnum platform;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  ClientKind? client;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PasswordLoginBody &&
    other.email == email &&
    other.password == password &&
    other.deviceId == deviceId &&
    other.platform == platform &&
    other.client == client;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (email.hashCode) +
    (password.hashCode) +
    (deviceId.hashCode) +
    (platform.hashCode) +
    (client == null ? 0 : client!.hashCode);

  @override
  String toString() => 'PasswordLoginBody[email=$email, password=$password, deviceId=$deviceId, platform=$platform, client=$client]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'email'] = this.email;
      json[r'password'] = this.password;
      json[r'deviceId'] = this.deviceId;
      json[r'platform'] = this.platform;
    if (this.client != null) {
      json[r'client'] = this.client;
    } else {
      json[r'client'] = null;
    }
    return json;
  }

  /// Returns a new [PasswordLoginBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PasswordLoginBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PasswordLoginBody[$key]" is missing from JSON.');
        });
        assert(json[r'email'] != null, 'Required key "PasswordLoginBody[email]" has a null value in JSON.');
        assert(json[r'password'] != null, 'Required key "PasswordLoginBody[password]" has a null value in JSON.');
        assert(json[r'deviceId'] != null, 'Required key "PasswordLoginBody[deviceId]" has a null value in JSON.');
        assert(json[r'platform'] != null, 'Required key "PasswordLoginBody[platform]" has a null value in JSON.');
        return true;
      }());

      return PasswordLoginBody(
        email: mapValueOfType<String>(json, r'email')!,
        password: mapValueOfType<String>(json, r'password')!,
        deviceId: mapValueOfType<String>(json, r'deviceId')!,
        platform: PasswordLoginBodyPlatformEnum.fromJson(json[r'platform'])!,
        client: ClientKind.fromJson(json[r'client']),
      );
    }
    return null;
  }

  static List<PasswordLoginBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PasswordLoginBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PasswordLoginBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PasswordLoginBody> mapFromJson(dynamic json) {
    final map = <String, PasswordLoginBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PasswordLoginBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PasswordLoginBody-objects as value to a dart map
  static Map<String, List<PasswordLoginBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PasswordLoginBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PasswordLoginBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'email',
    'password',
    'deviceId',
    'platform',
  };
}


class PasswordLoginBodyPlatformEnum {
  /// Instantiate a new enum with the provided [value].
  const PasswordLoginBodyPlatformEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const android = PasswordLoginBodyPlatformEnum._(r'android');
  static const ios = PasswordLoginBodyPlatformEnum._(r'ios');
  static const web = PasswordLoginBodyPlatformEnum._(r'web');

  /// List of all possible values in this [enum][PasswordLoginBodyPlatformEnum].
  static const values = <PasswordLoginBodyPlatformEnum>[
    android,
    ios,
    web,
  ];

  static PasswordLoginBodyPlatformEnum? fromJson(dynamic value) => PasswordLoginBodyPlatformEnumTypeTransformer().decode(value);

  static List<PasswordLoginBodyPlatformEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PasswordLoginBodyPlatformEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PasswordLoginBodyPlatformEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PasswordLoginBodyPlatformEnum] to String,
/// and [decode] dynamic data back to [PasswordLoginBodyPlatformEnum].
class PasswordLoginBodyPlatformEnumTypeTransformer {
  factory PasswordLoginBodyPlatformEnumTypeTransformer() => _instance ??= const PasswordLoginBodyPlatformEnumTypeTransformer._();

  const PasswordLoginBodyPlatformEnumTypeTransformer._();

  String encode(PasswordLoginBodyPlatformEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PasswordLoginBodyPlatformEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PasswordLoginBodyPlatformEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'android': return PasswordLoginBodyPlatformEnum.android;
        case r'ios': return PasswordLoginBodyPlatformEnum.ios;
        case r'web': return PasswordLoginBodyPlatformEnum.web;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PasswordLoginBodyPlatformEnumTypeTransformer] instance.
  static PasswordLoginBodyPlatformEnumTypeTransformer? _instance;
}


