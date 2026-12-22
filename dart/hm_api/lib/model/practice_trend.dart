//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PracticeTrend {
  /// Returns a new [PracticeTrend] instance.
  PracticeTrend({
    this.weeks = const [],
    required this.totalAnswered,
    required this.totalCorrect,
    this.limitedToWeeks,
  });

  List<PracticeTrendWeeksInner> weeks;

  /// Minimum value: 0
  int totalAnswered;

  /// Minimum value: 0
  int totalCorrect;

  /// Minimum value: 0
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? limitedToWeeks;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PracticeTrend &&
    _deepEquality.equals(other.weeks, weeks) &&
    other.totalAnswered == totalAnswered &&
    other.totalCorrect == totalCorrect &&
    other.limitedToWeeks == limitedToWeeks;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (weeks.hashCode) +
    (totalAnswered.hashCode) +
    (totalCorrect.hashCode) +
    (limitedToWeeks == null ? 0 : limitedToWeeks!.hashCode);

  @override
  String toString() => 'PracticeTrend[weeks=$weeks, totalAnswered=$totalAnswered, totalCorrect=$totalCorrect, limitedToWeeks=$limitedToWeeks]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'weeks'] = this.weeks;
      json[r'totalAnswered'] = this.totalAnswered;
      json[r'totalCorrect'] = this.totalCorrect;
    if (this.limitedToWeeks != null) {
      json[r'limitedToWeeks'] = this.limitedToWeeks;
    } else {
      json[r'limitedToWeeks'] = null;
    }
    return json;
  }

  /// Returns a new [PracticeTrend] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PracticeTrend? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PracticeTrend[$key]" is missing from JSON.');
        });
        assert(json[r'weeks'] != null, 'Required key "PracticeTrend[weeks]" has a null value in JSON.');
        assert(json[r'totalAnswered'] != null, 'Required key "PracticeTrend[totalAnswered]" has a null value in JSON.');
        assert(json[r'totalCorrect'] != null, 'Required key "PracticeTrend[totalCorrect]" has a null value in JSON.');
        return true;
      }());

      return PracticeTrend(
        weeks: PracticeTrendWeeksInner.listFromJson(json[r'weeks']),
        totalAnswered: mapValueOfType<int>(json, r'totalAnswered')!,
        totalCorrect: mapValueOfType<int>(json, r'totalCorrect')!,
        limitedToWeeks: mapValueOfType<int>(json, r'limitedToWeeks'),
      );
    }
    return null;
  }

  static List<PracticeTrend> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PracticeTrend>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PracticeTrend.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PracticeTrend> mapFromJson(dynamic json) {
    final map = <String, PracticeTrend>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PracticeTrend.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PracticeTrend-objects as value to a dart map
  static Map<String, List<PracticeTrend>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PracticeTrend>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PracticeTrend.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'weeks',
    'totalAnswered',
    'totalCorrect',
  };
}

