//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AddTaskBody {
  /// Returns a new [AddTaskBody] instance.
  AddTaskBody({
    this.day,
    required this.title,
    this.subject,
    this.plannedMinutes,
  });

  DateTime? day;

  String title;

  String? subject;

  /// Minimum value: 5
  /// Maximum value: 600
  int? plannedMinutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AddTaskBody &&
    other.day == day &&
    other.title == title &&
    other.subject == subject &&
    other.plannedMinutes == plannedMinutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (day == null ? 0 : day!.hashCode) +
    (title.hashCode) +
    (subject == null ? 0 : subject!.hashCode) +
    (plannedMinutes == null ? 0 : plannedMinutes!.hashCode);

  @override
  String toString() => 'AddTaskBody[day=$day, title=$title, subject=$subject, plannedMinutes=$plannedMinutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.day != null) {
      json[r'day'] = _dateFormatter.format(this.day!.toUtc());
    } else {
      json[r'day'] = null;
    }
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
    return json;
  }

  /// Returns a new [AddTaskBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AddTaskBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AddTaskBody[$key]" is missing from JSON.');
        });
        assert(json[r'title'] != null, 'Required key "AddTaskBody[title]" has a null value in JSON.');
        return true;
      }());

      return AddTaskBody(
        day: mapDateTime(json, r'day', r''),
        title: mapValueOfType<String>(json, r'title')!,
        subject: mapValueOfType<String>(json, r'subject'),
        plannedMinutes: mapValueOfType<int>(json, r'plannedMinutes'),
      );
    }
    return null;
  }

  static List<AddTaskBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AddTaskBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AddTaskBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AddTaskBody> mapFromJson(dynamic json) {
    final map = <String, AddTaskBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AddTaskBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AddTaskBody-objects as value to a dart map
  static Map<String, List<AddTaskBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AddTaskBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AddTaskBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'title',
  };
}

