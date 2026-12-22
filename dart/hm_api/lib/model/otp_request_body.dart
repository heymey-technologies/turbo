//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OtpRequestBody {
  /// Returns a new [OtpRequestBody] instance.
  OtpRequestBody({
    required this.email,
    this.purpose,
    this.client,
    this.deviceId,
    this.challengeToken,
  });

  String email;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  OtpPurpose? purpose;

  OtpRequestBodyClientEnum? client;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? deviceId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? challengeToken;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OtpRequestBody &&
    other.email == email &&
    other.purpose == purpose &&
    other.client == client &&
    other.deviceId == deviceId &&
    other.challengeToken == challengeToken;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (email.hashCode) +
    (purpose == null ? 0 : purpose!.hashCode) +
    (client == null ? 0 : client!.hashCode) +
    (deviceId == null ? 0 : deviceId!.hashCode) +
    (challengeToken == null ? 0 : challengeToken!.hashCode);

  @override
  String toString() => 'OtpRequestBody[email=$email, purpose=$purpose, client=$client, deviceId=$deviceId, challengeToken=$challengeToken]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'email'] = this.email;
    if (this.purpose != null) {
      json[r'purpose'] = this.purpose;
    } else {
      json[r'purpose'] = null;
    }
    if (this.client != null) {
      json[r'client'] = this.client;
    } else {
      json[r'client'] = null;
    }
    if (this.deviceId != null) {
      json[r'deviceId'] = this.deviceId;
    } else {
      json[r'deviceId'] = null;
    }
    if (this.challengeToken != null) {
      json[r'challengeToken'] = this.challengeToken;
    } else {
      json[r'challengeToken'] = null;
    }
    return json;
  }

  /// Returns a new [OtpRequestBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OtpRequestBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OtpRequestBody[$key]" is missing from JSON.');
        });
        assert(json[r'email'] != null, 'Required key "OtpRequestBody[email]" has a null value in JSON.');
        return true;
      }());

      return OtpRequestBody(
        email: mapValueOfType<String>(json, r'email')!,
        purpose: OtpPurpose.fromJson(json[r'purpose']),
        client: OtpRequestBodyClientEnum.fromJson(json[r'client']),
        deviceId: mapValueOfType<String>(json, r'deviceId'),
        challengeToken: mapValueOfType<String>(json, r'challengeToken'),
      );
    }
    return null;
  }

  static List<OtpRequestBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OtpRequestBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OtpRequestBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OtpRequestBody> mapFromJson(dynamic json) {
    final map = <String, OtpRequestBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OtpRequestBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OtpRequestBody-objects as value to a dart map
  static Map<String, List<OtpRequestBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OtpRequestBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OtpRequestBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'email',
  };
}


class OtpRequestBodyClientEnum {
  /// Instantiate a new enum with the provided [value].
  const OtpRequestBodyClientEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const app = OtpRequestBodyClientEnum._(r'app');
  static const desk = OtpRequestBodyClientEnum._(r'desk');

  /// List of all possible values in this [enum][OtpRequestBodyClientEnum].
  static const values = <OtpRequestBodyClientEnum>[
    app,
    desk,
  ];

  static OtpRequestBodyClientEnum? fromJson(dynamic value) => OtpRequestBodyClientEnumTypeTransformer().decode(value);

  static List<OtpRequestBodyClientEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OtpRequestBodyClientEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OtpRequestBodyClientEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [OtpRequestBodyClientEnum] to String,
/// and [decode] dynamic data back to [OtpRequestBodyClientEnum].
class OtpRequestBodyClientEnumTypeTransformer {
  factory OtpRequestBodyClientEnumTypeTransformer() => _instance ??= const OtpRequestBodyClientEnumTypeTransformer._();

  const OtpRequestBodyClientEnumTypeTransformer._();

  String encode(OtpRequestBodyClientEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a OtpRequestBodyClientEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  OtpRequestBodyClientEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'app': return OtpRequestBodyClientEnum.app;
        case r'desk': return OtpRequestBodyClientEnum.desk;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [OtpRequestBodyClientEnumTypeTransformer] instance.
  static OtpRequestBodyClientEnumTypeTransformer? _instance;
}


