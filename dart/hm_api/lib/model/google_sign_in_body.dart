//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GoogleSignInBody {
  /// Returns a new [GoogleSignInBody] instance.
  GoogleSignInBody({
    required this.idToken,
    required this.deviceId,
    required this.platform,
  });

  String idToken;

  String deviceId;

  GoogleSignInBodyPlatformEnum platform;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GoogleSignInBody &&
    other.idToken == idToken &&
    other.deviceId == deviceId &&
    other.platform == platform;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (idToken.hashCode) +
    (deviceId.hashCode) +
    (platform.hashCode);

  @override
  String toString() => 'GoogleSignInBody[idToken=$idToken, deviceId=$deviceId, platform=$platform]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'idToken'] = this.idToken;
      json[r'deviceId'] = this.deviceId;
      json[r'platform'] = this.platform;
    return json;
  }

  /// Returns a new [GoogleSignInBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GoogleSignInBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GoogleSignInBody[$key]" is missing from JSON.');
        });
        assert(json[r'idToken'] != null, 'Required key "GoogleSignInBody[idToken]" has a null value in JSON.');
        assert(json[r'deviceId'] != null, 'Required key "GoogleSignInBody[deviceId]" has a null value in JSON.');
        assert(json[r'platform'] != null, 'Required key "GoogleSignInBody[platform]" has a null value in JSON.');
        return true;
      }());

      return GoogleSignInBody(
        idToken: mapValueOfType<String>(json, r'idToken')!,
        deviceId: mapValueOfType<String>(json, r'deviceId')!,
        platform: GoogleSignInBodyPlatformEnum.fromJson(json[r'platform'])!,
      );
    }
    return null;
  }

  static List<GoogleSignInBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GoogleSignInBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GoogleSignInBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GoogleSignInBody> mapFromJson(dynamic json) {
    final map = <String, GoogleSignInBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GoogleSignInBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GoogleSignInBody-objects as value to a dart map
  static Map<String, List<GoogleSignInBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GoogleSignInBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GoogleSignInBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'idToken',
    'deviceId',
    'platform',
  };
}


class GoogleSignInBodyPlatformEnum {
  /// Instantiate a new enum with the provided [value].
  const GoogleSignInBodyPlatformEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const android = GoogleSignInBodyPlatformEnum._(r'android');
  static const ios = GoogleSignInBodyPlatformEnum._(r'ios');
  static const web = GoogleSignInBodyPlatformEnum._(r'web');

  /// List of all possible values in this [enum][GoogleSignInBodyPlatformEnum].
  static const values = <GoogleSignInBodyPlatformEnum>[
    android,
    ios,
    web,
  ];

  static GoogleSignInBodyPlatformEnum? fromJson(dynamic value) => GoogleSignInBodyPlatformEnumTypeTransformer().decode(value);

  static List<GoogleSignInBodyPlatformEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GoogleSignInBodyPlatformEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GoogleSignInBodyPlatformEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [GoogleSignInBodyPlatformEnum] to String,
/// and [decode] dynamic data back to [GoogleSignInBodyPlatformEnum].
class GoogleSignInBodyPlatformEnumTypeTransformer {
  factory GoogleSignInBodyPlatformEnumTypeTransformer() => _instance ??= const GoogleSignInBodyPlatformEnumTypeTransformer._();

  const GoogleSignInBodyPlatformEnumTypeTransformer._();

  String encode(GoogleSignInBodyPlatformEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a GoogleSignInBodyPlatformEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  GoogleSignInBodyPlatformEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'android': return GoogleSignInBodyPlatformEnum.android;
        case r'ios': return GoogleSignInBodyPlatformEnum.ios;
        case r'web': return GoogleSignInBodyPlatformEnum.web;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [GoogleSignInBodyPlatformEnumTypeTransformer] instance.
  static GoogleSignInBodyPlatformEnumTypeTransformer? _instance;
}


