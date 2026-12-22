//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvitePreview {
  /// Returns a new [InvitePreview] instance.
  InvitePreview({
    required this.institutionName,
    required this.role,
    required this.emailHint,
    required this.expiresAt,
  });

  String institutionName;

  InstitutionInviteRole role;

  String emailHint;

  DateTime expiresAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvitePreview &&
    other.institutionName == institutionName &&
    other.role == role &&
    other.emailHint == emailHint &&
    other.expiresAt == expiresAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (institutionName.hashCode) +
    (role.hashCode) +
    (emailHint.hashCode) +
    (expiresAt.hashCode);

  @override
  String toString() => 'InvitePreview[institutionName=$institutionName, role=$role, emailHint=$emailHint, expiresAt=$expiresAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'institutionName'] = this.institutionName;
      json[r'role'] = this.role;
      json[r'emailHint'] = this.emailHint;
      json[r'expiresAt'] = this.expiresAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [InvitePreview] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvitePreview? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InvitePreview[$key]" is missing from JSON.');
        });
        assert(json[r'institutionName'] != null, 'Required key "InvitePreview[institutionName]" has a null value in JSON.');
        assert(json[r'role'] != null, 'Required key "InvitePreview[role]" has a null value in JSON.');
        assert(json[r'emailHint'] != null, 'Required key "InvitePreview[emailHint]" has a null value in JSON.');
        assert(json[r'expiresAt'] != null, 'Required key "InvitePreview[expiresAt]" has a null value in JSON.');
        return true;
      }());

      return InvitePreview(
        institutionName: mapValueOfType<String>(json, r'institutionName')!,
        role: InstitutionInviteRole.fromJson(json[r'role'])!,
        emailHint: mapValueOfType<String>(json, r'emailHint')!,
        expiresAt: mapDateTime(json, r'expiresAt', r'')!,
      );
    }
    return null;
  }

  static List<InvitePreview> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvitePreview>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvitePreview.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvitePreview> mapFromJson(dynamic json) {
    final map = <String, InvitePreview>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvitePreview.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvitePreview-objects as value to a dart map
  static Map<String, List<InvitePreview>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvitePreview>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvitePreview.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'institutionName',
    'role',
    'emailHint',
    'expiresAt',
  };
}

