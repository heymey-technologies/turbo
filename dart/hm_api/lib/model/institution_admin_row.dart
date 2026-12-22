//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstitutionAdminRow {
  /// Returns a new [InstitutionAdminRow] instance.
  InstitutionAdminRow({
    required this.userId,
    required this.email,
    required this.grantedAt,
  });

  String userId;

  String? email;

  DateTime grantedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstitutionAdminRow &&
    other.userId == userId &&
    other.email == email &&
    other.grantedAt == grantedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (grantedAt.hashCode);

  @override
  String toString() => 'InstitutionAdminRow[userId=$userId, email=$email, grantedAt=$grantedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
      json[r'grantedAt'] = this.grantedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [InstitutionAdminRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstitutionAdminRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstitutionAdminRow[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "InstitutionAdminRow[userId]" has a null value in JSON.');
        assert(json[r'grantedAt'] != null, 'Required key "InstitutionAdminRow[grantedAt]" has a null value in JSON.');
        return true;
      }());

      return InstitutionAdminRow(
        userId: mapValueOfType<String>(json, r'userId')!,
        email: mapValueOfType<String>(json, r'email'),
        grantedAt: mapDateTime(json, r'grantedAt', r'')!,
      );
    }
    return null;
  }

  static List<InstitutionAdminRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionAdminRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionAdminRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstitutionAdminRow> mapFromJson(dynamic json) {
    final map = <String, InstitutionAdminRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstitutionAdminRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstitutionAdminRow-objects as value to a dart map
  static Map<String, List<InstitutionAdminRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstitutionAdminRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstitutionAdminRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'email',
    'grantedAt',
  };
}

