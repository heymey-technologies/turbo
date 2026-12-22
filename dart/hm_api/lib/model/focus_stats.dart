//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FocusStats {
  /// Returns a new [FocusStats] instance.
  FocusStats({
    required this.unit,
    required this.focusSeconds,
    required this.breakSeconds,
    required this.sessions,
    required this.completed,
    this.subjects = const [],
    this.days = const [],
    this.hours = const [],
    required this.todaySeconds,
    required this.goalMinutes,
    this.exams = const [],
  });

  String unit;

  int focusSeconds;

  int breakSeconds;

  int sessions;

  int completed;

  List<FocusStatsSubjectsInner> subjects;

  List<FocusStatsDaysInner> days;

  List<int> hours;

  int todaySeconds;

  int goalMinutes;

  List<FocusStatsExamsInner> exams;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FocusStats &&
    other.unit == unit &&
    other.focusSeconds == focusSeconds &&
    other.breakSeconds == breakSeconds &&
    other.sessions == sessions &&
    other.completed == completed &&
    _deepEquality.equals(other.subjects, subjects) &&
    _deepEquality.equals(other.days, days) &&
    _deepEquality.equals(other.hours, hours) &&
    other.todaySeconds == todaySeconds &&
    other.goalMinutes == goalMinutes &&
    _deepEquality.equals(other.exams, exams);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (unit.hashCode) +
    (focusSeconds.hashCode) +
    (breakSeconds.hashCode) +
    (sessions.hashCode) +
    (completed.hashCode) +
    (subjects.hashCode) +
    (days.hashCode) +
    (hours.hashCode) +
    (todaySeconds.hashCode) +
    (goalMinutes.hashCode) +
    (exams.hashCode);

  @override
  String toString() => 'FocusStats[unit=$unit, focusSeconds=$focusSeconds, breakSeconds=$breakSeconds, sessions=$sessions, completed=$completed, subjects=$subjects, days=$days, hours=$hours, todaySeconds=$todaySeconds, goalMinutes=$goalMinutes, exams=$exams]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'unit'] = this.unit;
      json[r'focusSeconds'] = this.focusSeconds;
      json[r'breakSeconds'] = this.breakSeconds;
      json[r'sessions'] = this.sessions;
      json[r'completed'] = this.completed;
      json[r'subjects'] = this.subjects;
      json[r'days'] = this.days;
      json[r'hours'] = this.hours;
      json[r'todaySeconds'] = this.todaySeconds;
      json[r'goalMinutes'] = this.goalMinutes;
      json[r'exams'] = this.exams;
    return json;
  }

  /// Returns a new [FocusStats] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FocusStats? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FocusStats[$key]" is missing from JSON.');
        });
        assert(json[r'unit'] != null, 'Required key "FocusStats[unit]" has a null value in JSON.');
        assert(json[r'focusSeconds'] != null, 'Required key "FocusStats[focusSeconds]" has a null value in JSON.');
        assert(json[r'breakSeconds'] != null, 'Required key "FocusStats[breakSeconds]" has a null value in JSON.');
        assert(json[r'sessions'] != null, 'Required key "FocusStats[sessions]" has a null value in JSON.');
        assert(json[r'completed'] != null, 'Required key "FocusStats[completed]" has a null value in JSON.');
        assert(json[r'subjects'] != null, 'Required key "FocusStats[subjects]" has a null value in JSON.');
        assert(json[r'days'] != null, 'Required key "FocusStats[days]" has a null value in JSON.');
        assert(json[r'hours'] != null, 'Required key "FocusStats[hours]" has a null value in JSON.');
        assert(json[r'todaySeconds'] != null, 'Required key "FocusStats[todaySeconds]" has a null value in JSON.');
        assert(json[r'goalMinutes'] != null, 'Required key "FocusStats[goalMinutes]" has a null value in JSON.');
        assert(json[r'exams'] != null, 'Required key "FocusStats[exams]" has a null value in JSON.');
        return true;
      }());

      return FocusStats(
        unit: mapValueOfType<String>(json, r'unit')!,
        focusSeconds: mapValueOfType<int>(json, r'focusSeconds')!,
        breakSeconds: mapValueOfType<int>(json, r'breakSeconds')!,
        sessions: mapValueOfType<int>(json, r'sessions')!,
        completed: mapValueOfType<int>(json, r'completed')!,
        subjects: FocusStatsSubjectsInner.listFromJson(json[r'subjects']),
        days: FocusStatsDaysInner.listFromJson(json[r'days']),
        hours: json[r'hours'] is Iterable
            ? (json[r'hours'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        todaySeconds: mapValueOfType<int>(json, r'todaySeconds')!,
        goalMinutes: mapValueOfType<int>(json, r'goalMinutes')!,
        exams: FocusStatsExamsInner.listFromJson(json[r'exams']),
      );
    }
    return null;
  }

  static List<FocusStats> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FocusStats>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FocusStats.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FocusStats> mapFromJson(dynamic json) {
    final map = <String, FocusStats>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FocusStats.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FocusStats-objects as value to a dart map
  static Map<String, List<FocusStats>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FocusStats>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FocusStats.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'unit',
    'focusSeconds',
    'breakSeconds',
    'sessions',
    'completed',
    'subjects',
    'days',
    'hours',
    'todaySeconds',
    'goalMinutes',
    'exams',
  };
}

