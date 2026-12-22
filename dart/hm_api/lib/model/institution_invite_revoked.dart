//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstitutionInviteRevoked {
  /// Returns a new [InstitutionInviteRevoked] instance.
  InstitutionInviteRevoked({
    required this.revoked,
  });

  bool revoked;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstitutionInviteRevoked &&
    other.revoked == revoked;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (revoked.hashCode);

  @override
  String toString() => 'InstitutionInviteRevoked[revoked=$revoked]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'revoked'] = this.revoked;
    return json;
  }

  /// Returns a new [InstitutionInviteRevoked] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstitutionInviteRevoked? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstitutionInviteRevoked[$key]" is missing from JSON.');
        });
        assert(json[r'revoked'] != null, 'Required key "InstitutionInviteRevoked[revoked]" has a null value in JSON.');
        return true;
      }());

      return InstitutionInviteRevoked(
        revoked: mapValueOfType<bool>(json, r'revoked')!,
      );
    }
    return null;
  }

  static List<InstitutionInviteRevoked> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionInviteRevoked>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionInviteRevoked.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstitutionInviteRevoked> mapFromJson(dynamic json) {
    final map = <String, InstitutionInviteRevoked>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstitutionInviteRevoked.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstitutionInviteRevoked-objects as value to a dart map
  static Map<String, List<InstitutionInviteRevoked>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstitutionInviteRevoked>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstitutionInviteRevoked.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'revoked',
  };
}

