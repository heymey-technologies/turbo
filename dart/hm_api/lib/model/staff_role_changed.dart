//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StaffRoleChanged {
  /// Returns a new [StaffRoleChanged] instance.
  StaffRoleChanged({
    required this.changed,
  });

  bool changed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffRoleChanged &&
    other.changed == changed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (changed.hashCode);

  @override
  String toString() => 'StaffRoleChanged[changed=$changed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'changed'] = this.changed;
    return json;
  }

  /// Returns a new [StaffRoleChanged] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffRoleChanged? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffRoleChanged[$key]" is missing from JSON.');
        });
        assert(json[r'changed'] != null, 'Required key "StaffRoleChanged[changed]" has a null value in JSON.');
        return true;
      }());

      return StaffRoleChanged(
        changed: mapValueOfType<bool>(json, r'changed')!,
      );
    }
    return null;
  }

  static List<StaffRoleChanged> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffRoleChanged>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffRoleChanged.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffRoleChanged> mapFromJson(dynamic json) {
    final map = <String, StaffRoleChanged>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffRoleChanged.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffRoleChanged-objects as value to a dart map
  static Map<String, List<StaffRoleChanged>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffRoleChanged>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffRoleChanged.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'changed',
  };
}

