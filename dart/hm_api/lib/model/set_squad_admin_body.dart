//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SetSquadAdminBody {
  /// Returns a new [SetSquadAdminBody] instance.
  SetSquadAdminBody({
    required this.admin,
  });

  bool admin;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetSquadAdminBody &&
    other.admin == admin;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (admin.hashCode);

  @override
  String toString() => 'SetSquadAdminBody[admin=$admin]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'admin'] = this.admin;
    return json;
  }

  /// Returns a new [SetSquadAdminBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetSquadAdminBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SetSquadAdminBody[$key]" is missing from JSON.');
        });
        assert(json[r'admin'] != null, 'Required key "SetSquadAdminBody[admin]" has a null value in JSON.');
        return true;
      }());

      return SetSquadAdminBody(
        admin: mapValueOfType<bool>(json, r'admin')!,
      );
    }
    return null;
  }

  static List<SetSquadAdminBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetSquadAdminBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetSquadAdminBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetSquadAdminBody> mapFromJson(dynamic json) {
    final map = <String, SetSquadAdminBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetSquadAdminBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetSquadAdminBody-objects as value to a dart map
  static Map<String, List<SetSquadAdminBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetSquadAdminBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetSquadAdminBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'admin',
  };
}

