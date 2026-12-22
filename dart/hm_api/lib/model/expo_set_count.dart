//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ExpoSetCount {
  /// Returns a new [ExpoSetCount] instance.
  ExpoSetCount({
    required this.setName,
    required this.active,
  });

  String setName;

  /// Minimum value: 0
  int active;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ExpoSetCount &&
    other.setName == setName &&
    other.active == active;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (setName.hashCode) +
    (active.hashCode);

  @override
  String toString() => 'ExpoSetCount[setName=$setName, active=$active]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'setName'] = this.setName;
      json[r'active'] = this.active;
    return json;
  }

  /// Returns a new [ExpoSetCount] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ExpoSetCount? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ExpoSetCount[$key]" is missing from JSON.');
        });
        assert(json[r'setName'] != null, 'Required key "ExpoSetCount[setName]" has a null value in JSON.');
        assert(json[r'active'] != null, 'Required key "ExpoSetCount[active]" has a null value in JSON.');
        return true;
      }());

      return ExpoSetCount(
        setName: mapValueOfType<String>(json, r'setName')!,
        active: mapValueOfType<int>(json, r'active')!,
      );
    }
    return null;
  }

  static List<ExpoSetCount> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoSetCount>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoSetCount.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ExpoSetCount> mapFromJson(dynamic json) {
    final map = <String, ExpoSetCount>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ExpoSetCount.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ExpoSetCount-objects as value to a dart map
  static Map<String, List<ExpoSetCount>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ExpoSetCount>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ExpoSetCount.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'setName',
    'active',
  };
}

