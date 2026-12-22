//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SaveDistractingAppBody {
  /// Returns a new [SaveDistractingAppBody] instance.
  SaveDistractingAppBody({
    required this.packageName,
    required this.name,
    required this.category,
    required this.defaultBlocked,
    this.active,
  });

  String packageName;

  String name;

  DistractingCategory category;

  bool defaultBlocked;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? active;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SaveDistractingAppBody &&
    other.packageName == packageName &&
    other.name == name &&
    other.category == category &&
    other.defaultBlocked == defaultBlocked &&
    other.active == active;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (packageName.hashCode) +
    (name.hashCode) +
    (category.hashCode) +
    (defaultBlocked.hashCode) +
    (active == null ? 0 : active!.hashCode);

  @override
  String toString() => 'SaveDistractingAppBody[packageName=$packageName, name=$name, category=$category, defaultBlocked=$defaultBlocked, active=$active]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'packageName'] = this.packageName;
      json[r'name'] = this.name;
      json[r'category'] = this.category;
      json[r'defaultBlocked'] = this.defaultBlocked;
    if (this.active != null) {
      json[r'active'] = this.active;
    } else {
      json[r'active'] = null;
    }
    return json;
  }

  /// Returns a new [SaveDistractingAppBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SaveDistractingAppBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SaveDistractingAppBody[$key]" is missing from JSON.');
        });
        assert(json[r'packageName'] != null, 'Required key "SaveDistractingAppBody[packageName]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "SaveDistractingAppBody[name]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "SaveDistractingAppBody[category]" has a null value in JSON.');
        assert(json[r'defaultBlocked'] != null, 'Required key "SaveDistractingAppBody[defaultBlocked]" has a null value in JSON.');
        return true;
      }());

      return SaveDistractingAppBody(
        packageName: mapValueOfType<String>(json, r'packageName')!,
        name: mapValueOfType<String>(json, r'name')!,
        category: DistractingCategory.fromJson(json[r'category'])!,
        defaultBlocked: mapValueOfType<bool>(json, r'defaultBlocked')!,
        active: mapValueOfType<bool>(json, r'active'),
      );
    }
    return null;
  }

  static List<SaveDistractingAppBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SaveDistractingAppBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SaveDistractingAppBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SaveDistractingAppBody> mapFromJson(dynamic json) {
    final map = <String, SaveDistractingAppBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SaveDistractingAppBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SaveDistractingAppBody-objects as value to a dart map
  static Map<String, List<SaveDistractingAppBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SaveDistractingAppBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SaveDistractingAppBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'packageName',
    'name',
    'category',
    'defaultBlocked',
  };
}

