//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianChildSummaryStudyMinutesLast7DaysInner {
  /// Returns a new [GuardianChildSummaryStudyMinutesLast7DaysInner] instance.
  GuardianChildSummaryStudyMinutesLast7DaysInner({
    required this.day,
    required this.minutes,
  });

  DateTime day;

  int minutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianChildSummaryStudyMinutesLast7DaysInner &&
    other.day == day &&
    other.minutes == minutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (day.hashCode) +
    (minutes.hashCode);

  @override
  String toString() => 'GuardianChildSummaryStudyMinutesLast7DaysInner[day=$day, minutes=$minutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'day'] = _dateFormatter.format(this.day.toUtc());
      json[r'minutes'] = this.minutes;
    return json;
  }

  /// Returns a new [GuardianChildSummaryStudyMinutesLast7DaysInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianChildSummaryStudyMinutesLast7DaysInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianChildSummaryStudyMinutesLast7DaysInner[$key]" is missing from JSON.');
        });
        assert(json[r'day'] != null, 'Required key "GuardianChildSummaryStudyMinutesLast7DaysInner[day]" has a null value in JSON.');
        assert(json[r'minutes'] != null, 'Required key "GuardianChildSummaryStudyMinutesLast7DaysInner[minutes]" has a null value in JSON.');
        return true;
      }());

      return GuardianChildSummaryStudyMinutesLast7DaysInner(
        day: mapDateTime(json, r'day', r'')!,
        minutes: mapValueOfType<int>(json, r'minutes')!,
      );
    }
    return null;
  }

  static List<GuardianChildSummaryStudyMinutesLast7DaysInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianChildSummaryStudyMinutesLast7DaysInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianChildSummaryStudyMinutesLast7DaysInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianChildSummaryStudyMinutesLast7DaysInner> mapFromJson(dynamic json) {
    final map = <String, GuardianChildSummaryStudyMinutesLast7DaysInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianChildSummaryStudyMinutesLast7DaysInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianChildSummaryStudyMinutesLast7DaysInner-objects as value to a dart map
  static Map<String, List<GuardianChildSummaryStudyMinutesLast7DaysInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianChildSummaryStudyMinutesLast7DaysInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianChildSummaryStudyMinutesLast7DaysInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'day',
    'minutes',
  };
}

