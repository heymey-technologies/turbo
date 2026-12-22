//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class UpdateSquadInfoBody {
  /// Returns a new [UpdateSquadInfoBody] instance.
  UpdateSquadInfoBody({
    this.description,
    this.iconKey,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? description;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? iconKey;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateSquadInfoBody &&
    other.description == description &&
    other.iconKey == iconKey;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (description == null ? 0 : description!.hashCode) +
    (iconKey == null ? 0 : iconKey!.hashCode);

  @override
  String toString() => 'UpdateSquadInfoBody[description=$description, iconKey=$iconKey]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
    if (this.iconKey != null) {
      json[r'iconKey'] = this.iconKey;
    } else {
      json[r'iconKey'] = null;
    }
    return json;
  }

  /// Returns a new [UpdateSquadInfoBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateSquadInfoBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UpdateSquadInfoBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return UpdateSquadInfoBody(
        description: mapValueOfType<String>(json, r'description'),
        iconKey: mapValueOfType<String>(json, r'iconKey'),
      );
    }
    return null;
  }

  static List<UpdateSquadInfoBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateSquadInfoBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateSquadInfoBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateSquadInfoBody> mapFromJson(dynamic json) {
    final map = <String, UpdateSquadInfoBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateSquadInfoBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateSquadInfoBody-objects as value to a dart map
  static Map<String, List<UpdateSquadInfoBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateSquadInfoBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateSquadInfoBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

