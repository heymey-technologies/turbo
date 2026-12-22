//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TaskList {
  /// Returns a new [TaskList] instance.
  TaskList({
    required this.day,
    this.items = const [],
  });

  String day;

  List<StudyTask> items;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TaskList &&
    other.day == day &&
    _deepEquality.equals(other.items, items);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (day.hashCode) +
    (items.hashCode);

  @override
  String toString() => 'TaskList[day=$day, items=$items]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'day'] = this.day;
      json[r'items'] = this.items;
    return json;
  }

  /// Returns a new [TaskList] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TaskList? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TaskList[$key]" is missing from JSON.');
        });
        assert(json[r'day'] != null, 'Required key "TaskList[day]" has a null value in JSON.');
        assert(json[r'items'] != null, 'Required key "TaskList[items]" has a null value in JSON.');
        return true;
      }());

      return TaskList(
        day: mapValueOfType<String>(json, r'day')!,
        items: StudyTask.listFromJson(json[r'items']),
      );
    }
    return null;
  }

  static List<TaskList> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TaskList>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TaskList.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TaskList> mapFromJson(dynamic json) {
    final map = <String, TaskList>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TaskList.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TaskList-objects as value to a dart map
  static Map<String, List<TaskList>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TaskList>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TaskList.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'day',
    'items',
  };
}

