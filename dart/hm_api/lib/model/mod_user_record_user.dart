//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModUserRecordUser {
  /// Returns a new [ModUserRecordUser] instance.
  ModUserRecordUser({
    required this.id,
    required this.displayName,
    required this.joinedAt,
  });

  String id;

  String displayName;

  DateTime? joinedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModUserRecordUser &&
    other.id == id &&
    other.displayName == displayName &&
    other.joinedAt == joinedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (displayName.hashCode) +
    (joinedAt == null ? 0 : joinedAt!.hashCode);

  @override
  String toString() => 'ModUserRecordUser[id=$id, displayName=$displayName, joinedAt=$joinedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'displayName'] = this.displayName;
    if (this.joinedAt != null) {
      json[r'joinedAt'] = this.joinedAt!.toUtc().toIso8601String();
    } else {
      json[r'joinedAt'] = null;
    }
    return json;
  }

  /// Returns a new [ModUserRecordUser] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModUserRecordUser? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModUserRecordUser[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ModUserRecordUser[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "ModUserRecordUser[displayName]" has a null value in JSON.');
        return true;
      }());

      return ModUserRecordUser(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        joinedAt: mapDateTime(json, r'joinedAt', r''),
      );
    }
    return null;
  }

  static List<ModUserRecordUser> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModUserRecordUser>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModUserRecordUser.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModUserRecordUser> mapFromJson(dynamic json) {
    final map = <String, ModUserRecordUser>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModUserRecordUser.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModUserRecordUser-objects as value to a dart map
  static Map<String, List<ModUserRecordUser>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModUserRecordUser>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModUserRecordUser.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'displayName',
    'joinedAt',
  };
}

