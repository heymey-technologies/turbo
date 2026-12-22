//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ExpoChecklistPost {
  /// Returns a new [ExpoChecklistPost] instance.
  ExpoChecklistPost({
    required this.id,
    required this.body,
    required this.createdAt,
  });

  String id;

  String body;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ExpoChecklistPost &&
    other.id == id &&
    other.body == body &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (body.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'ExpoChecklistPost[id=$id, body=$body, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'body'] = this.body;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ExpoChecklistPost] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ExpoChecklistPost? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ExpoChecklistPost[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ExpoChecklistPost[id]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "ExpoChecklistPost[body]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "ExpoChecklistPost[createdAt]" has a null value in JSON.');
        return true;
      }());

      return ExpoChecklistPost(
        id: mapValueOfType<String>(json, r'id')!,
        body: mapValueOfType<String>(json, r'body')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<ExpoChecklistPost> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoChecklistPost>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoChecklistPost.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ExpoChecklistPost> mapFromJson(dynamic json) {
    final map = <String, ExpoChecklistPost>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ExpoChecklistPost.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ExpoChecklistPost-objects as value to a dart map
  static Map<String, List<ExpoChecklistPost>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ExpoChecklistPost>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ExpoChecklistPost.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'body',
    'createdAt',
  };
}

