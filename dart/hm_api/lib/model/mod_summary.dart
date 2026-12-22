//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModSummary {
  /// Returns a new [ModSummary] instance.
  ModSummary({
    required this.waiting,
    required this.autoFlagged,
    required this.actionedToday,
    required this.appealsOpen,
  });

  int waiting;

  int autoFlagged;

  int actionedToday;

  int appealsOpen;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModSummary &&
    other.waiting == waiting &&
    other.autoFlagged == autoFlagged &&
    other.actionedToday == actionedToday &&
    other.appealsOpen == appealsOpen;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (waiting.hashCode) +
    (autoFlagged.hashCode) +
    (actionedToday.hashCode) +
    (appealsOpen.hashCode);

  @override
  String toString() => 'ModSummary[waiting=$waiting, autoFlagged=$autoFlagged, actionedToday=$actionedToday, appealsOpen=$appealsOpen]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'waiting'] = this.waiting;
      json[r'autoFlagged'] = this.autoFlagged;
      json[r'actionedToday'] = this.actionedToday;
      json[r'appealsOpen'] = this.appealsOpen;
    return json;
  }

  /// Returns a new [ModSummary] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModSummary? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModSummary[$key]" is missing from JSON.');
        });
        assert(json[r'waiting'] != null, 'Required key "ModSummary[waiting]" has a null value in JSON.');
        assert(json[r'autoFlagged'] != null, 'Required key "ModSummary[autoFlagged]" has a null value in JSON.');
        assert(json[r'actionedToday'] != null, 'Required key "ModSummary[actionedToday]" has a null value in JSON.');
        assert(json[r'appealsOpen'] != null, 'Required key "ModSummary[appealsOpen]" has a null value in JSON.');
        return true;
      }());

      return ModSummary(
        waiting: mapValueOfType<int>(json, r'waiting')!,
        autoFlagged: mapValueOfType<int>(json, r'autoFlagged')!,
        actionedToday: mapValueOfType<int>(json, r'actionedToday')!,
        appealsOpen: mapValueOfType<int>(json, r'appealsOpen')!,
      );
    }
    return null;
  }

  static List<ModSummary> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModSummary>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModSummary.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModSummary> mapFromJson(dynamic json) {
    final map = <String, ModSummary>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModSummary.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModSummary-objects as value to a dart map
  static Map<String, List<ModSummary>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModSummary>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModSummary.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'waiting',
    'autoFlagged',
    'actionedToday',
    'appealsOpen',
  };
}

