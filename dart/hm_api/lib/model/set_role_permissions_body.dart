//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SetRolePermissionsBody {
  /// Returns a new [SetRolePermissionsBody] instance.
  SetRolePermissionsBody({
    required this.role,
    this.permissions = const [],
  });

  Role role;

  List<String> permissions;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetRolePermissionsBody &&
    other.role == role &&
    _deepEquality.equals(other.permissions, permissions);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (role.hashCode) +
    (permissions.hashCode);

  @override
  String toString() => 'SetRolePermissionsBody[role=$role, permissions=$permissions]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'role'] = this.role;
      json[r'permissions'] = this.permissions;
    return json;
  }

  /// Returns a new [SetRolePermissionsBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetRolePermissionsBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SetRolePermissionsBody[$key]" is missing from JSON.');
        });
        assert(json[r'role'] != null, 'Required key "SetRolePermissionsBody[role]" has a null value in JSON.');
        assert(json[r'permissions'] != null, 'Required key "SetRolePermissionsBody[permissions]" has a null value in JSON.');
        return true;
      }());

      return SetRolePermissionsBody(
        role: Role.fromJson(json[r'role'])!,
        permissions: json[r'permissions'] is Iterable
            ? (json[r'permissions'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<SetRolePermissionsBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetRolePermissionsBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetRolePermissionsBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetRolePermissionsBody> mapFromJson(dynamic json) {
    final map = <String, SetRolePermissionsBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetRolePermissionsBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetRolePermissionsBody-objects as value to a dart map
  static Map<String, List<SetRolePermissionsBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetRolePermissionsBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetRolePermissionsBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'role',
    'permissions',
  };
}

