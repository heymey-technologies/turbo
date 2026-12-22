//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailSquadsInner {
  /// Returns a new [DeskUserDetailSquadsInner] instance.
  DeskUserDetailSquadsInner({
    required this.id,
    required this.name,
    required this.role,
    required this.joinedAt,
  });

  String id;

  String name;

  String role;

  DateTime joinedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailSquadsInner &&
    other.id == id &&
    other.name == name &&
    other.role == role &&
    other.joinedAt == joinedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (role.hashCode) +
    (joinedAt.hashCode);

  @override
  String toString() => 'DeskUserDetailSquadsInner[id=$id, name=$name, role=$role, joinedAt=$joinedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'role'] = this.role;
      json[r'joinedAt'] = this.joinedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [DeskUserDetailSquadsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailSquadsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailSquadsInner[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskUserDetailSquadsInner[id]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "DeskUserDetailSquadsInner[name]" has a null value in JSON.');
        assert(json[r'role'] != null, 'Required key "DeskUserDetailSquadsInner[role]" has a null value in JSON.');
        assert(json[r'joinedAt'] != null, 'Required key "DeskUserDetailSquadsInner[joinedAt]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailSquadsInner(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        role: mapValueOfType<String>(json, r'role')!,
        joinedAt: mapDateTime(json, r'joinedAt', r'')!,
      );
    }
    return null;
  }

  static List<DeskUserDetailSquadsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailSquadsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailSquadsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailSquadsInner> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailSquadsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailSquadsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailSquadsInner-objects as value to a dart map
  static Map<String, List<DeskUserDetailSquadsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailSquadsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailSquadsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'role',
    'joinedAt',
  };
}

