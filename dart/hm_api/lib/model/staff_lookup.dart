//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StaffLookup {
  /// Returns a new [StaffLookup] instance.
  StaffLookup({
    required this.found,
    required this.userId,
    required this.email,
    this.roles = const [],
    required this.canHoldStaffRole,
  });

  bool found;

  String? userId;

  String? email;

  List<Role> roles;

  bool canHoldStaffRole;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffLookup &&
    other.found == found &&
    other.userId == userId &&
    other.email == email &&
    _deepEquality.equals(other.roles, roles) &&
    other.canHoldStaffRole == canHoldStaffRole;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (found.hashCode) +
    (userId == null ? 0 : userId!.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (roles.hashCode) +
    (canHoldStaffRole.hashCode);

  @override
  String toString() => 'StaffLookup[found=$found, userId=$userId, email=$email, roles=$roles, canHoldStaffRole=$canHoldStaffRole]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'found'] = this.found;
    if (this.userId != null) {
      json[r'userId'] = this.userId;
    } else {
      json[r'userId'] = null;
    }
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
      json[r'roles'] = this.roles;
      json[r'canHoldStaffRole'] = this.canHoldStaffRole;
    return json;
  }

  /// Returns a new [StaffLookup] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffLookup? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffLookup[$key]" is missing from JSON.');
        });
        assert(json[r'found'] != null, 'Required key "StaffLookup[found]" has a null value in JSON.');
        assert(json[r'roles'] != null, 'Required key "StaffLookup[roles]" has a null value in JSON.');
        assert(json[r'canHoldStaffRole'] != null, 'Required key "StaffLookup[canHoldStaffRole]" has a null value in JSON.');
        return true;
      }());

      return StaffLookup(
        found: mapValueOfType<bool>(json, r'found')!,
        userId: mapValueOfType<String>(json, r'userId'),
        email: mapValueOfType<String>(json, r'email'),
        roles: Role.listFromJson(json[r'roles']),
        canHoldStaffRole: mapValueOfType<bool>(json, r'canHoldStaffRole')!,
      );
    }
    return null;
  }

  static List<StaffLookup> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffLookup>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffLookup.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffLookup> mapFromJson(dynamic json) {
    final map = <String, StaffLookup>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffLookup.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffLookup-objects as value to a dart map
  static Map<String, List<StaffLookup>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffLookup>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffLookup.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'found',
    'userId',
    'email',
    'roles',
    'canHoldStaffRole',
  };
}

