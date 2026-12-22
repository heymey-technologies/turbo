//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PermissionDef {
  /// Returns a new [PermissionDef] instance.
  PermissionDef({
    required this.key,
    required this.label,
    required this.group,
  });

  String key;

  String label;

  String group;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PermissionDef &&
    other.key == key &&
    other.label == label &&
    other.group == group;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (label.hashCode) +
    (group.hashCode);

  @override
  String toString() => 'PermissionDef[key=$key, label=$label, group=$group]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'label'] = this.label;
      json[r'group'] = this.group;
    return json;
  }

  /// Returns a new [PermissionDef] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PermissionDef? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PermissionDef[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "PermissionDef[key]" has a null value in JSON.');
        assert(json[r'label'] != null, 'Required key "PermissionDef[label]" has a null value in JSON.');
        assert(json[r'group'] != null, 'Required key "PermissionDef[group]" has a null value in JSON.');
        return true;
      }());

      return PermissionDef(
        key: mapValueOfType<String>(json, r'key')!,
        label: mapValueOfType<String>(json, r'label')!,
        group: mapValueOfType<String>(json, r'group')!,
      );
    }
    return null;
  }

  static List<PermissionDef> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PermissionDef>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PermissionDef.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PermissionDef> mapFromJson(dynamic json) {
    final map = <String, PermissionDef>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PermissionDef.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PermissionDef-objects as value to a dart map
  static Map<String, List<PermissionDef>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PermissionDef>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PermissionDef.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'label',
    'group',
  };
}

