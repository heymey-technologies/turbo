//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SetFlagBody {
  /// Returns a new [SetFlagBody] instance.
  SetFlagBody({
    required this.key,
    required this.enabled,
  });

  String key;

  bool enabled;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetFlagBody &&
    other.key == key &&
    other.enabled == enabled;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (enabled.hashCode);

  @override
  String toString() => 'SetFlagBody[key=$key, enabled=$enabled]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'enabled'] = this.enabled;
    return json;
  }

  /// Returns a new [SetFlagBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetFlagBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SetFlagBody[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "SetFlagBody[key]" has a null value in JSON.');
        assert(json[r'enabled'] != null, 'Required key "SetFlagBody[enabled]" has a null value in JSON.');
        return true;
      }());

      return SetFlagBody(
        key: mapValueOfType<String>(json, r'key')!,
        enabled: mapValueOfType<bool>(json, r'enabled')!,
      );
    }
    return null;
  }

  static List<SetFlagBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetFlagBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetFlagBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetFlagBody> mapFromJson(dynamic json) {
    final map = <String, SetFlagBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetFlagBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetFlagBody-objects as value to a dart map
  static Map<String, List<SetFlagBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetFlagBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetFlagBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'enabled',
  };
}

