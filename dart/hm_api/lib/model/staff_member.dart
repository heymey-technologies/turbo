//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StaffMember {
  /// Returns a new [StaffMember] instance.
  StaffMember({
    required this.userId,
    required this.email,
    this.roles = const [],
    required this.disabled,
    required this.disabledAt,
    required this.disabledReason,
  });

  String userId;

  String? email;

  List<StaffMemberRolesInner> roles;

  bool disabled;

  DateTime? disabledAt;

  String? disabledReason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffMember &&
    other.userId == userId &&
    other.email == email &&
    _deepEquality.equals(other.roles, roles) &&
    other.disabled == disabled &&
    other.disabledAt == disabledAt &&
    other.disabledReason == disabledReason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (roles.hashCode) +
    (disabled.hashCode) +
    (disabledAt == null ? 0 : disabledAt!.hashCode) +
    (disabledReason == null ? 0 : disabledReason!.hashCode);

  @override
  String toString() => 'StaffMember[userId=$userId, email=$email, roles=$roles, disabled=$disabled, disabledAt=$disabledAt, disabledReason=$disabledReason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
      json[r'roles'] = this.roles;
      json[r'disabled'] = this.disabled;
    if (this.disabledAt != null) {
      json[r'disabledAt'] = this.disabledAt!.toUtc().toIso8601String();
    } else {
      json[r'disabledAt'] = null;
    }
    if (this.disabledReason != null) {
      json[r'disabledReason'] = this.disabledReason;
    } else {
      json[r'disabledReason'] = null;
    }
    return json;
  }

  /// Returns a new [StaffMember] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffMember? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffMember[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "StaffMember[userId]" has a null value in JSON.');
        assert(json[r'roles'] != null, 'Required key "StaffMember[roles]" has a null value in JSON.');
        assert(json[r'disabled'] != null, 'Required key "StaffMember[disabled]" has a null value in JSON.');
        return true;
      }());

      return StaffMember(
        userId: mapValueOfType<String>(json, r'userId')!,
        email: mapValueOfType<String>(json, r'email'),
        roles: StaffMemberRolesInner.listFromJson(json[r'roles']),
        disabled: mapValueOfType<bool>(json, r'disabled')!,
        disabledAt: mapDateTime(json, r'disabledAt', r''),
        disabledReason: mapValueOfType<String>(json, r'disabledReason'),
      );
    }
    return null;
  }

  static List<StaffMember> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffMember>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffMember.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffMember> mapFromJson(dynamic json) {
    final map = <String, StaffMember>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffMember.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffMember-objects as value to a dart map
  static Map<String, List<StaffMember>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffMember>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffMember.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'email',
    'roles',
    'disabled',
    'disabledAt',
    'disabledReason',
  };
}

