//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SetPasswordBody {
  /// Returns a new [SetPasswordBody] instance.
  SetPasswordBody({
    required this.password,
  });

  String password;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetPasswordBody &&
    other.password == password;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (password.hashCode);

  @override
  String toString() => 'SetPasswordBody[password=$password]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'password'] = this.password;
    return json;
  }

  /// Returns a new [SetPasswordBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetPasswordBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SetPasswordBody[$key]" is missing from JSON.');
        });
        assert(json[r'password'] != null, 'Required key "SetPasswordBody[password]" has a null value in JSON.');
        return true;
      }());

      return SetPasswordBody(
        password: mapValueOfType<String>(json, r'password')!,
      );
    }
    return null;
  }

  static List<SetPasswordBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetPasswordBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetPasswordBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetPasswordBody> mapFromJson(dynamic json) {
    final map = <String, SetPasswordBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetPasswordBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetPasswordBody-objects as value to a dart map
  static Map<String, List<SetPasswordBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetPasswordBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetPasswordBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'password',
  };
}

