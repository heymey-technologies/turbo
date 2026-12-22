//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GrantStaffRoleBody {
  /// Returns a new [GrantStaffRoleBody] instance.
  GrantStaffRoleBody({
    required this.email,
    required this.role,
    this.reason,
  });

  String email;

  StaffRole role;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GrantStaffRoleBody &&
    other.email == email &&
    other.role == role &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (email.hashCode) +
    (role.hashCode) +
    (reason == null ? 0 : reason!.hashCode);

  @override
  String toString() => 'GrantStaffRoleBody[email=$email, role=$role, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'email'] = this.email;
      json[r'role'] = this.role;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
    return json;
  }

  /// Returns a new [GrantStaffRoleBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GrantStaffRoleBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GrantStaffRoleBody[$key]" is missing from JSON.');
        });
        assert(json[r'email'] != null, 'Required key "GrantStaffRoleBody[email]" has a null value in JSON.');
        assert(json[r'role'] != null, 'Required key "GrantStaffRoleBody[role]" has a null value in JSON.');
        return true;
      }());

      return GrantStaffRoleBody(
        email: mapValueOfType<String>(json, r'email')!,
        role: StaffRole.fromJson(json[r'role'])!,
        reason: mapValueOfType<String>(json, r'reason'),
      );
    }
    return null;
  }

  static List<GrantStaffRoleBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GrantStaffRoleBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GrantStaffRoleBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GrantStaffRoleBody> mapFromJson(dynamic json) {
    final map = <String, GrantStaffRoleBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GrantStaffRoleBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GrantStaffRoleBody-objects as value to a dart map
  static Map<String, List<GrantStaffRoleBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GrantStaffRoleBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GrantStaffRoleBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'email',
    'role',
  };
}

