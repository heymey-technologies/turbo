//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RevokeStaffRoleBody {
  /// Returns a new [RevokeStaffRoleBody] instance.
  RevokeStaffRoleBody({
    required this.userId,
    required this.role,
    this.reason,
  });

  String userId;

  StaffRole role;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RevokeStaffRoleBody &&
    other.userId == userId &&
    other.role == role &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (role.hashCode) +
    (reason == null ? 0 : reason!.hashCode);

  @override
  String toString() => 'RevokeStaffRoleBody[userId=$userId, role=$role, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
      json[r'role'] = this.role;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
    return json;
  }

  /// Returns a new [RevokeStaffRoleBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RevokeStaffRoleBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RevokeStaffRoleBody[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "RevokeStaffRoleBody[userId]" has a null value in JSON.');
        assert(json[r'role'] != null, 'Required key "RevokeStaffRoleBody[role]" has a null value in JSON.');
        return true;
      }());

      return RevokeStaffRoleBody(
        userId: mapValueOfType<String>(json, r'userId')!,
        role: StaffRole.fromJson(json[r'role'])!,
        reason: mapValueOfType<String>(json, r'reason'),
      );
    }
    return null;
  }

  static List<RevokeStaffRoleBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RevokeStaffRoleBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RevokeStaffRoleBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RevokeStaffRoleBody> mapFromJson(dynamic json) {
    final map = <String, RevokeStaffRoleBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RevokeStaffRoleBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RevokeStaffRoleBody-objects as value to a dart map
  static Map<String, List<RevokeStaffRoleBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RevokeStaffRoleBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RevokeStaffRoleBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'role',
  };
}

