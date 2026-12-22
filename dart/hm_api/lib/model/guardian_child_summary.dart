//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianChildSummary {
  /// Returns a new [GuardianChildSummary] instance.
  GuardianChildSummary({
    required this.child,
    this.studyMinutesLast7Days = const [],
    required this.lampsLit,
    required this.lampsTotal,
    required this.lastActiveAt,
  });

  GuardianChild child;

  List<GuardianChildSummaryStudyMinutesLast7DaysInner> studyMinutesLast7Days;

  int lampsLit;

  int lampsTotal;

  DateTime? lastActiveAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianChildSummary &&
    other.child == child &&
    _deepEquality.equals(other.studyMinutesLast7Days, studyMinutesLast7Days) &&
    other.lampsLit == lampsLit &&
    other.lampsTotal == lampsTotal &&
    other.lastActiveAt == lastActiveAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (child.hashCode) +
    (studyMinutesLast7Days.hashCode) +
    (lampsLit.hashCode) +
    (lampsTotal.hashCode) +
    (lastActiveAt == null ? 0 : lastActiveAt!.hashCode);

  @override
  String toString() => 'GuardianChildSummary[child=$child, studyMinutesLast7Days=$studyMinutesLast7Days, lampsLit=$lampsLit, lampsTotal=$lampsTotal, lastActiveAt=$lastActiveAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'child'] = this.child;
      json[r'studyMinutesLast7Days'] = this.studyMinutesLast7Days;
      json[r'lampsLit'] = this.lampsLit;
      json[r'lampsTotal'] = this.lampsTotal;
    if (this.lastActiveAt != null) {
      json[r'lastActiveAt'] = this.lastActiveAt!.toUtc().toIso8601String();
    } else {
      json[r'lastActiveAt'] = null;
    }
    return json;
  }

  /// Returns a new [GuardianChildSummary] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianChildSummary? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianChildSummary[$key]" is missing from JSON.');
        });
        assert(json[r'child'] != null, 'Required key "GuardianChildSummary[child]" has a null value in JSON.');
        assert(json[r'studyMinutesLast7Days'] != null, 'Required key "GuardianChildSummary[studyMinutesLast7Days]" has a null value in JSON.');
        assert(json[r'lampsLit'] != null, 'Required key "GuardianChildSummary[lampsLit]" has a null value in JSON.');
        assert(json[r'lampsTotal'] != null, 'Required key "GuardianChildSummary[lampsTotal]" has a null value in JSON.');
        return true;
      }());

      return GuardianChildSummary(
        child: GuardianChild.fromJson(json[r'child'])!,
        studyMinutesLast7Days: GuardianChildSummaryStudyMinutesLast7DaysInner.listFromJson(json[r'studyMinutesLast7Days']),
        lampsLit: mapValueOfType<int>(json, r'lampsLit')!,
        lampsTotal: mapValueOfType<int>(json, r'lampsTotal')!,
        lastActiveAt: mapDateTime(json, r'lastActiveAt', r''),
      );
    }
    return null;
  }

  static List<GuardianChildSummary> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianChildSummary>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianChildSummary.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianChildSummary> mapFromJson(dynamic json) {
    final map = <String, GuardianChildSummary>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianChildSummary.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianChildSummary-objects as value to a dart map
  static Map<String, List<GuardianChildSummary>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianChildSummary>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianChildSummary.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'child',
    'studyMinutesLast7Days',
    'lampsLit',
    'lampsTotal',
    'lastActiveAt',
  };
}

