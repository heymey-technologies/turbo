//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PublishCurrentAffairsBody {
  /// Returns a new [PublishCurrentAffairsBody] instance.
  PublishCurrentAffairsBody({
    required this.updatedAt,
  });

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublishCurrentAffairsBody &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (updatedAt.hashCode);

  @override
  String toString() => 'PublishCurrentAffairsBody[updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'updatedAt'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [PublishCurrentAffairsBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublishCurrentAffairsBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PublishCurrentAffairsBody[$key]" is missing from JSON.');
        });
        assert(json[r'updatedAt'] != null, 'Required key "PublishCurrentAffairsBody[updatedAt]" has a null value in JSON.');
        return true;
      }());

      return PublishCurrentAffairsBody(
        updatedAt: mapDateTime(json, r'updatedAt', r'')!,
      );
    }
    return null;
  }

  static List<PublishCurrentAffairsBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublishCurrentAffairsBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublishCurrentAffairsBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublishCurrentAffairsBody> mapFromJson(dynamic json) {
    final map = <String, PublishCurrentAffairsBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublishCurrentAffairsBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublishCurrentAffairsBody-objects as value to a dart map
  static Map<String, List<PublishCurrentAffairsBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublishCurrentAffairsBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublishCurrentAffairsBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'updatedAt',
  };
}

