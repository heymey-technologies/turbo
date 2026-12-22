//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DistractingApp {
  /// Returns a new [DistractingApp] instance.
  DistractingApp({
    required this.packageName,
    required this.name,
    required this.category,
    required this.defaultBlocked,
  });

  String packageName;

  String name;

  DistractingCategory category;

  bool defaultBlocked;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DistractingApp &&
    other.packageName == packageName &&
    other.name == name &&
    other.category == category &&
    other.defaultBlocked == defaultBlocked;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (packageName.hashCode) +
    (name.hashCode) +
    (category.hashCode) +
    (defaultBlocked.hashCode);

  @override
  String toString() => 'DistractingApp[packageName=$packageName, name=$name, category=$category, defaultBlocked=$defaultBlocked]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'packageName'] = this.packageName;
      json[r'name'] = this.name;
      json[r'category'] = this.category;
      json[r'defaultBlocked'] = this.defaultBlocked;
    return json;
  }

  /// Returns a new [DistractingApp] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DistractingApp? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DistractingApp[$key]" is missing from JSON.');
        });
        assert(json[r'packageName'] != null, 'Required key "DistractingApp[packageName]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "DistractingApp[name]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "DistractingApp[category]" has a null value in JSON.');
        assert(json[r'defaultBlocked'] != null, 'Required key "DistractingApp[defaultBlocked]" has a null value in JSON.');
        return true;
      }());

      return DistractingApp(
        packageName: mapValueOfType<String>(json, r'packageName')!,
        name: mapValueOfType<String>(json, r'name')!,
        category: DistractingCategory.fromJson(json[r'category'])!,
        defaultBlocked: mapValueOfType<bool>(json, r'defaultBlocked')!,
      );
    }
    return null;
  }

  static List<DistractingApp> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DistractingApp>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DistractingApp.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DistractingApp> mapFromJson(dynamic json) {
    final map = <String, DistractingApp>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DistractingApp.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DistractingApp-objects as value to a dart map
  static Map<String, List<DistractingApp>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DistractingApp>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DistractingApp.listFromJson(entry.value, growable: growable,);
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

