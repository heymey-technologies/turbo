//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PasskeyRegistered {
  /// Returns a new [PasskeyRegistered] instance.
  PasskeyRegistered({
    required this.credentialId,
  });

  String credentialId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PasskeyRegistered &&
    other.credentialId == credentialId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (credentialId.hashCode);

  @override
  String toString() => 'PasskeyRegistered[credentialId=$credentialId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'credentialId'] = this.credentialId;
    return json;
  }

  /// Returns a new [PasskeyRegistered] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PasskeyRegistered? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PasskeyRegistered[$key]" is missing from JSON.');
        });
        assert(json[r'credentialId'] != null, 'Required key "PasskeyRegistered[credentialId]" has a null value in JSON.');
        return true;
      }());

      return PasskeyRegistered(
        credentialId: mapValueOfType<String>(json, r'credentialId')!,
      );
    }
    return null;
  }

  static List<PasskeyRegistered> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PasskeyRegistered>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PasskeyRegistered.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PasskeyRegistered> mapFromJson(dynamic json) {
    final map = <String, PasskeyRegistered>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PasskeyRegistered.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PasskeyRegistered-objects as value to a dart map
  static Map<String, List<PasskeyRegistered>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PasskeyRegistered>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PasskeyRegistered.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'credentialId',
  };
}

