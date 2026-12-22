//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SavedReply {
  /// Returns a new [SavedReply] instance.
  SavedReply({
    required this.id,
    required this.title,
    required this.category,
    required this.body,
    required this.usageCount,
    required this.updatedAt,
  });

  String id;

  String title;

  String category;

  String body;

  int usageCount;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SavedReply &&
    other.id == id &&
    other.title == title &&
    other.category == category &&
    other.body == body &&
    other.usageCount == usageCount &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (category.hashCode) +
    (body.hashCode) +
    (usageCount.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'SavedReply[id=$id, title=$title, category=$category, body=$body, usageCount=$usageCount, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
      json[r'category'] = this.category;
      json[r'body'] = this.body;
      json[r'usageCount'] = this.usageCount;
      json[r'updatedAt'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [SavedReply] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SavedReply? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SavedReply[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "SavedReply[id]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "SavedReply[title]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "SavedReply[category]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "SavedReply[body]" has a null value in JSON.');
        assert(json[r'usageCount'] != null, 'Required key "SavedReply[usageCount]" has a null value in JSON.');
        assert(json[r'updatedAt'] != null, 'Required key "SavedReply[updatedAt]" has a null value in JSON.');
        return true;
      }());

      return SavedReply(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        category: mapValueOfType<String>(json, r'category')!,
        body: mapValueOfType<String>(json, r'body')!,
        usageCount: mapValueOfType<int>(json, r'usageCount')!,
        updatedAt: mapDateTime(json, r'updatedAt', r'')!,
      );
    }
    return null;
  }

  static List<SavedReply> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SavedReply>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SavedReply.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SavedReply> mapFromJson(dynamic json) {
    final map = <String, SavedReply>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SavedReply.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SavedReply-objects as value to a dart map
  static Map<String, List<SavedReply>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SavedReply>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SavedReply.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'title',
    'category',
    'body',
    'usageCount',
    'updatedAt',
  };
}

