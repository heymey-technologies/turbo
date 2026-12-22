//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoleMatrix {
  /// Returns a new [RoleMatrix] instance.
  RoleMatrix({
    this.permissions = const [],
    this.roles = const [],
  });

  List<PermissionDef> permissions;

  List<RoleMatrixRolesInner> roles;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoleMatrix &&
    _deepEquality.equals(other.permissions, permissions) &&
    _deepEquality.equals(other.roles, roles);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (permissions.hashCode) +
    (roles.hashCode);

  @override
  String toString() => 'RoleMatrix[permissions=$permissions, roles=$roles]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'permissions'] = this.permissions;
      json[r'roles'] = this.roles;
    return json;
  }

  /// Returns a new [RoleMatrix] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoleMatrix? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RoleMatrix[$key]" is missing from JSON.');
        });
        assert(json[r'permissions'] != null, 'Required key "RoleMatrix[permissions]" has a null value in JSON.');
        assert(json[r'roles'] != null, 'Required key "RoleMatrix[roles]" has a null value in JSON.');
        return true;
      }());

      return RoleMatrix(
        permissions: PermissionDef.listFromJson(json[r'permissions']),
        roles: RoleMatrixRolesInner.listFromJson(json[r'roles']),
      );
    }
    return null;
  }

  static List<RoleMatrix> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoleMatrix>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoleMatrix.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoleMatrix> mapFromJson(dynamic json) {
    final map = <String, RoleMatrix>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoleMatrix.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoleMatrix-objects as value to a dart map
  static Map<String, List<RoleMatrix>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoleMatrix>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoleMatrix.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'permissions',
    'roles',
  };
}

