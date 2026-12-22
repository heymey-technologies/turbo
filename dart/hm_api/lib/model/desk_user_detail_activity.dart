//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailActivity {
  /// Returns a new [DeskUserDetailActivity] instance.
  DeskUserDetailActivity({
    this.studyDays = const [],
    required this.totalStudyMinutes,
    required this.lamps,
    required this.practice,
    required this.mocks,
    required this.activeDays30,
    required this.currentStreak,
    this.timeline = const [],
  });

  List<DeskUserDetailActivityStudyDaysInner> studyDays;

  int totalStudyMinutes;

  DeskUserDetailActivityLamps lamps;

  DeskUserDetailActivityPractice practice;

  DeskUserDetailActivityMocks mocks;

  int activeDays30;

  int currentStreak;

  List<DeskUserDetailActivityTimelineInner> timeline;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailActivity &&
    _deepEquality.equals(other.studyDays, studyDays) &&
    other.totalStudyMinutes == totalStudyMinutes &&
    other.lamps == lamps &&
    other.practice == practice &&
    other.mocks == mocks &&
    other.activeDays30 == activeDays30 &&
    other.currentStreak == currentStreak &&
    _deepEquality.equals(other.timeline, timeline);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (studyDays.hashCode) +
    (totalStudyMinutes.hashCode) +
    (lamps.hashCode) +
    (practice.hashCode) +
    (mocks.hashCode) +
    (activeDays30.hashCode) +
    (currentStreak.hashCode) +
    (timeline.hashCode);

  @override
  String toString() => 'DeskUserDetailActivity[studyDays=$studyDays, totalStudyMinutes=$totalStudyMinutes, lamps=$lamps, practice=$practice, mocks=$mocks, activeDays30=$activeDays30, currentStreak=$currentStreak, timeline=$timeline]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'studyDays'] = this.studyDays;
      json[r'totalStudyMinutes'] = this.totalStudyMinutes;
      json[r'lamps'] = this.lamps;
      json[r'practice'] = this.practice;
      json[r'mocks'] = this.mocks;
      json[r'activeDays30'] = this.activeDays30;
      json[r'currentStreak'] = this.currentStreak;
      json[r'timeline'] = this.timeline;
    return json;
  }

  /// Returns a new [DeskUserDetailActivity] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailActivity? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailActivity[$key]" is missing from JSON.');
        });
        assert(json[r'studyDays'] != null, 'Required key "DeskUserDetailActivity[studyDays]" has a null value in JSON.');
        assert(json[r'totalStudyMinutes'] != null, 'Required key "DeskUserDetailActivity[totalStudyMinutes]" has a null value in JSON.');
        assert(json[r'lamps'] != null, 'Required key "DeskUserDetailActivity[lamps]" has a null value in JSON.');
        assert(json[r'practice'] != null, 'Required key "DeskUserDetailActivity[practice]" has a null value in JSON.');
        assert(json[r'mocks'] != null, 'Required key "DeskUserDetailActivity[mocks]" has a null value in JSON.');
        assert(json[r'activeDays30'] != null, 'Required key "DeskUserDetailActivity[activeDays30]" has a null value in JSON.');
        assert(json[r'currentStreak'] != null, 'Required key "DeskUserDetailActivity[currentStreak]" has a null value in JSON.');
        assert(json[r'timeline'] != null, 'Required key "DeskUserDetailActivity[timeline]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailActivity(
        studyDays: DeskUserDetailActivityStudyDaysInner.listFromJson(json[r'studyDays']),
        totalStudyMinutes: mapValueOfType<int>(json, r'totalStudyMinutes')!,
        lamps: DeskUserDetailActivityLamps.fromJson(json[r'lamps'])!,
        practice: DeskUserDetailActivityPractice.fromJson(json[r'practice'])!,
        mocks: DeskUserDetailActivityMocks.fromJson(json[r'mocks'])!,
        activeDays30: mapValueOfType<int>(json, r'activeDays30')!,
        currentStreak: mapValueOfType<int>(json, r'currentStreak')!,
        timeline: DeskUserDetailActivityTimelineInner.listFromJson(json[r'timeline']),
      );
    }
    return null;
  }

  static List<DeskUserDetailActivity> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailActivity>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailActivity.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailActivity> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailActivity>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailActivity.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailActivity-objects as value to a dart map
  static Map<String, List<DeskUserDetailActivity>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailActivity>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailActivity.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'studyDays',
    'totalStudyMinutes',
    'lamps',
    'practice',
    'mocks',
    'activeDays30',
    'currentStreak',
    'timeline',
  };
}

