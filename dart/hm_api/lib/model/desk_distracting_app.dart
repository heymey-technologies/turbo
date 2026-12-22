//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskDistractingApp {
  /// Returns a new [DeskDistractingApp] instance.
  DeskDistractingApp({
    required this.packageName,
    required this.name,
    required this.category,
    required this.defaultBlocked,
    required this.active,
    required this.updatedBy,
    required this.updatedAt,
  });

  String packageName;

  String name;

  DistractingCategory category;

  bool defaultBlocked;

  bool active;

  String? updatedBy;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskDistractingApp &&
    other.packageName == packageName &&
    other.name == name &&
    other.category == category &&
    other.defaultBlocked == defaultBlocked &&
    other.active == active &&
    other.updatedBy == updatedBy &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (packageName.hashCode) +
    (name.hashCode) +
    (category.hashCode) +
    (defaultBlocked.hashCode) +
    (active.hashCode) +
    (updatedBy == null ? 0 : updatedBy!.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'DeskDistractingApp[packageName=$packageName, name=$name, category=$category, defaultBlocked=$defaultBlocked, active=$active, updatedBy=$updatedBy, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'packageName'] = this.packageName;
      json[r'name'] = this.name;
      json[r'category'] = this.category;
      json[r'defaultBlocked'] = this.defaultBlocked;
      json[r'active'] = this.active;
    if (this.updatedBy != null) {
      json[r'updatedBy'] = this.updatedBy;
    } else {
      json[r'updatedBy'] = null;
    }
      json[r'updatedAt'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [DeskDistractingApp] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskDistractingApp? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskDistractingApp[$key]" is missing from JSON.');
        });
        assert(json[r'packageName'] != null, 'Required key "DeskDistractingApp[packageName]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "DeskDistractingApp[name]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "DeskDistractingApp[category]" has a null value in JSON.');
        assert(json[r'defaultBlocked'] != null, 'Required key "DeskDistractingApp[defaultBlocked]" has a null value in JSON.');
        assert(json[r'active'] != null, 'Required key "DeskDistractingApp[active]" has a null value in JSON.');
        assert(json[r'updatedAt'] != null, 'Required key "DeskDistractingApp[updatedAt]" has a null value in JSON.');
        return true;
      }());

      return DeskDistractingApp(
        packageName: mapValueOfType<String>(json, r'packageName')!,
        name: mapValueOfType<String>(json, r'name')!,
        category: DistractingCategory.fromJson(json[r'category'])!,
        defaultBlocked: mapValueOfType<bool>(json, r'defaultBlocked')!,
        active: mapValueOfType<bool>(json, r'active')!,
        updatedBy: mapValueOfType<String>(json, r'updatedBy'),
        updatedAt: mapDateTime(json, r'updatedAt', r'')!,
      );
    }
    return null;
  }

  static List<DeskDistractingApp> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskDistractingApp>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskDistractingApp.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskDistractingApp> mapFromJson(dynamic json) {
    final map = <String, DeskDistractingApp>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskDistractingApp.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskDistractingApp-objects as value to a dart map
  static Map<String, List<DeskDistractingApp>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskDistractingApp>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskDistractingApp.listFromJson(entry.value, growable: growable,);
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
    'active',
    'updatedBy',
    'updatedAt',
  };
}

