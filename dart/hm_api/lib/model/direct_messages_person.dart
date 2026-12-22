//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectMessagesPerson {
  /// Returns a new [DirectMessagesPerson] instance.
  DirectMessagesPerson({
    required this.id,
    required this.displayName,
    required this.avatarId,
    this.avatarKey,
  });

  String id;

  String displayName;

  int avatarId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? avatarKey;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectMessagesPerson &&
    other.id == id &&
    other.displayName == displayName &&
    other.avatarId == avatarId &&
    other.avatarKey == avatarKey;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (displayName.hashCode) +
    (avatarId.hashCode) +
    (avatarKey == null ? 0 : avatarKey!.hashCode);

  @override
  String toString() => 'DirectMessagesPerson[id=$id, displayName=$displayName, avatarId=$avatarId, avatarKey=$avatarKey]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'displayName'] = this.displayName;
      json[r'avatarId'] = this.avatarId;
    if (this.avatarKey != null) {
      json[r'avatarKey'] = this.avatarKey;
    } else {
      json[r'avatarKey'] = null;
    }
    return json;
  }

  /// Returns a new [DirectMessagesPerson] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectMessagesPerson? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectMessagesPerson[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DirectMessagesPerson[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "DirectMessagesPerson[displayName]" has a null value in JSON.');
        assert(json[r'avatarId'] != null, 'Required key "DirectMessagesPerson[avatarId]" has a null value in JSON.');
        return true;
      }());

      return DirectMessagesPerson(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarId: mapValueOfType<int>(json, r'avatarId')!,
        avatarKey: mapValueOfType<String>(json, r'avatarKey'),
      );
    }
    return null;
  }

  static List<DirectMessagesPerson> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessagesPerson>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessagesPerson.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectMessagesPerson> mapFromJson(dynamic json) {
    final map = <String, DirectMessagesPerson>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectMessagesPerson.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectMessagesPerson-objects as value to a dart map
  static Map<String, List<DirectMessagesPerson>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectMessagesPerson>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectMessagesPerson.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'displayName',
    'avatarId',
  };
}

