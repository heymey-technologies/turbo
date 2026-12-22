//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SparksOverviewTopItemsInner {
  /// Returns a new [SparksOverviewTopItemsInner] instance.
  SparksOverviewTopItemsInner({
    required this.key,
    required this.name,
    required this.sparksSpent,
    required this.buyers,
  });

  String key;

  String name;

  int sparksSpent;

  int buyers;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SparksOverviewTopItemsInner &&
    other.key == key &&
    other.name == name &&
    other.sparksSpent == sparksSpent &&
    other.buyers == buyers;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (name.hashCode) +
    (sparksSpent.hashCode) +
    (buyers.hashCode);

  @override
  String toString() => 'SparksOverviewTopItemsInner[key=$key, name=$name, sparksSpent=$sparksSpent, buyers=$buyers]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'name'] = this.name;
      json[r'sparksSpent'] = this.sparksSpent;
      json[r'buyers'] = this.buyers;
    return json;
  }

  /// Returns a new [SparksOverviewTopItemsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SparksOverviewTopItemsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SparksOverviewTopItemsInner[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "SparksOverviewTopItemsInner[key]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "SparksOverviewTopItemsInner[name]" has a null value in JSON.');
        assert(json[r'sparksSpent'] != null, 'Required key "SparksOverviewTopItemsInner[sparksSpent]" has a null value in JSON.');
        assert(json[r'buyers'] != null, 'Required key "SparksOverviewTopItemsInner[buyers]" has a null value in JSON.');
        return true;
      }());

      return SparksOverviewTopItemsInner(
        key: mapValueOfType<String>(json, r'key')!,
        name: mapValueOfType<String>(json, r'name')!,
        sparksSpent: mapValueOfType<int>(json, r'sparksSpent')!,
        buyers: mapValueOfType<int>(json, r'buyers')!,
      );
    }
    return null;
  }

  static List<SparksOverviewTopItemsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SparksOverviewTopItemsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SparksOverviewTopItemsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SparksOverviewTopItemsInner> mapFromJson(dynamic json) {
    final map = <String, SparksOverviewTopItemsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SparksOverviewTopItemsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SparksOverviewTopItemsInner-objects as value to a dart map
  static Map<String, List<SparksOverviewTopItemsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SparksOverviewTopItemsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SparksOverviewTopItemsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'name',
    'sparksSpent',
    'buyers',
  };
}

