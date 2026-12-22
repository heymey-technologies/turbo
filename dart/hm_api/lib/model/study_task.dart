//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudyTask {
  /// Returns a new [StudyTask] instance.
  StudyTask({
    required this.id,
    required this.day,
    required this.title,
    required this.subject,
    required this.plannedMinutes,
    required this.done,
    required this.doneAt,
  });

  String id;

  String day;

  String title;

  String? subject;

  int? plannedMinutes;

  bool done;

  DateTime? doneAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudyTask &&
    other.id == id &&
    other.day == day &&
    other.title == title &&
    other.subject == subject &&
    other.plannedMinutes == plannedMinutes &&
    other.done == done &&
    other.doneAt == doneAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (day.hashCode) +
    (title.hashCode) +
    (subject == null ? 0 : subject!.hashCode) +
    (plannedMinutes == null ? 0 : plannedMinutes!.hashCode) +
    (done.hashCode) +
    (doneAt == null ? 0 : doneAt!.hashCode);

  @override
  String toString() => 'StudyTask[id=$id, day=$day, title=$title, subject=$subject, plannedMinutes=$plannedMinutes, done=$done, doneAt=$doneAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'day'] = this.day;
      json[r'title'] = this.title;
    if (this.subject != null) {
      json[r'subject'] = this.subject;
    } else {
      json[r'subject'] = null;
    }
    if (this.plannedMinutes != null) {
      json[r'plannedMinutes'] = this.plannedMinutes;
    } else {
      json[r'plannedMinutes'] = null;
    }
      json[r'done'] = this.done;
    if (this.doneAt != null) {
      json[r'doneAt'] = this.doneAt!.toUtc().toIso8601String();
    } else {
      json[r'doneAt'] = null;
    }
    return json;
  }

  /// Returns a new [StudyTask] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudyTask? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudyTask[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "StudyTask[id]" has a null value in JSON.');
        assert(json[r'day'] != null, 'Required key "StudyTask[day]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "StudyTask[title]" has a null value in JSON.');
        assert(json[r'done'] != null, 'Required key "StudyTask[done]" has a null value in JSON.');
        return true;
      }());

      return StudyTask(
        id: mapValueOfType<String>(json, r'id')!,
        day: mapValueOfType<String>(json, r'day')!,
        title: mapValueOfType<String>(json, r'title')!,
        subject: mapValueOfType<String>(json, r'subject'),
        plannedMinutes: mapValueOfType<int>(json, r'plannedMinutes'),
        done: mapValueOfType<bool>(json, r'done')!,
        doneAt: mapDateTime(json, r'doneAt', r''),
      );
    }
    return null;
  }

  static List<StudyTask> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudyTask>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudyTask.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudyTask> mapFromJson(dynamic json) {
    final map = <String, StudyTask>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudyTask.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudyTask-objects as value to a dart map
  static Map<String, List<StudyTask>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudyTask>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudyTask.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'day',
    'title',
    'subject',
    'plannedMinutes',
    'done',
    'doneAt',
  };
}

