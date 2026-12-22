//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianPairing {
  /// Returns a new [GuardianPairing] instance.
  GuardianPairing({
    required this.requestId,
    required this.secret,
  });

  String requestId;

  String secret;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianPairing &&
    other.requestId == requestId &&
    other.secret == secret;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (requestId.hashCode) +
    (secret.hashCode);

  @override
  String toString() => 'GuardianPairing[requestId=$requestId, secret=$secret]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'requestId'] = this.requestId;
      json[r'secret'] = this.secret;
    return json;
  }

  /// Returns a new [GuardianPairing] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianPairing? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianPairing[$key]" is missing from JSON.');
        });
        assert(json[r'requestId'] != null, 'Required key "GuardianPairing[requestId]" has a null value in JSON.');
        assert(json[r'secret'] != null, 'Required key "GuardianPairing[secret]" has a null value in JSON.');
        return true;
      }());

      return GuardianPairing(
        requestId: mapValueOfType<String>(json, r'requestId')!,
        secret: mapValueOfType<String>(json, r'secret')!,
      );
    }
    return null;
  }

  static List<GuardianPairing> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianPairing>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianPairing.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianPairing> mapFromJson(dynamic json) {
    final map = <String, GuardianPairing>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianPairing.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianPairing-objects as value to a dart map
  static Map<String, List<GuardianPairing>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianPairing>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianPairing.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'requestId',
    'secret',
  };
}

