//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstitutionInviteBody {
  /// Returns a new [InstitutionInviteBody] instance.
  InstitutionInviteBody({
    required this.email,
    this.contactName,
    required this.role,
  });

  String email;

  String? contactName;

  InstitutionInviteRole role;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstitutionInviteBody &&
    other.email == email &&
    other.contactName == contactName &&
    other.role == role;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (email.hashCode) +
    (contactName == null ? 0 : contactName!.hashCode) +
    (role.hashCode);

  @override
  String toString() => 'InstitutionInviteBody[email=$email, contactName=$contactName, role=$role]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'email'] = this.email;
    if (this.contactName != null) {
      json[r'contactName'] = this.contactName;
    } else {
      json[r'contactName'] = null;
    }
      json[r'role'] = this.role;
    return json;
  }

  /// Returns a new [InstitutionInviteBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstitutionInviteBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstitutionInviteBody[$key]" is missing from JSON.');
        });
        assert(json[r'email'] != null, 'Required key "InstitutionInviteBody[email]" has a null value in JSON.');
        assert(json[r'role'] != null, 'Required key "InstitutionInviteBody[role]" has a null value in JSON.');
        return true;
      }());

      return InstitutionInviteBody(
        email: mapValueOfType<String>(json, r'email')!,
        contactName: mapValueOfType<String>(json, r'contactName'),
        role: InstitutionInviteRole.fromJson(json[r'role'])!,
      );
    }
    return null;
  }

  static List<InstitutionInviteBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionInviteBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionInviteBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstitutionInviteBody> mapFromJson(dynamic json) {
    final map = <String, InstitutionInviteBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstitutionInviteBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstitutionInviteBody-objects as value to a dart map
  static Map<String, List<InstitutionInviteBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstitutionInviteBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstitutionInviteBody.listFromJson(entry.value, growable: growable,);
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

