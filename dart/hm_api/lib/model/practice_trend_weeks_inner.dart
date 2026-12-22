//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PracticeTrendWeeksInner {
  /// Returns a new [PracticeTrendWeeksInner] instance.
  PracticeTrendWeeksInner({
    required this.weekStart,
    required this.answered,
    required this.correct,
    required this.accuracyPct,
  });

  DateTime weekStart;

  /// Minimum value: 0
  int answered;

  /// Minimum value: 0
  int correct;

  /// Minimum value: 0
  /// Maximum value: 100
  int? accuracyPct;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PracticeTrendWeeksInner &&
    other.weekStart == weekStart &&
    other.answered == answered &&
    other.correct == correct &&
    other.accuracyPct == accuracyPct;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (weekStart.hashCode) +
    (answered.hashCode) +
    (correct.hashCode) +
    (accuracyPct == null ? 0 : accuracyPct!.hashCode);

  @override
  String toString() => 'PracticeTrendWeeksInner[weekStart=$weekStart, answered=$answered, correct=$correct, accuracyPct=$accuracyPct]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'weekStart'] = _dateFormatter.format(this.weekStart.toUtc());
      json[r'answered'] = this.answered;
      json[r'correct'] = this.correct;
    if (this.accuracyPct != null) {
      json[r'accuracyPct'] = this.accuracyPct;
    } else {
      json[r'accuracyPct'] = null;
    }
    return json;
  }

  /// Returns a new [PracticeTrendWeeksInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PracticeTrendWeeksInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PracticeTrendWeeksInner[$key]" is missing from JSON.');
        });
        assert(json[r'weekStart'] != null, 'Required key "PracticeTrendWeeksInner[weekStart]" has a null value in JSON.');
        assert(json[r'answered'] != null, 'Required key "PracticeTrendWeeksInner[answered]" has a null value in JSON.');
        assert(json[r'correct'] != null, 'Required key "PracticeTrendWeeksInner[correct]" has a null value in JSON.');
        return true;
      }());

      return PracticeTrendWeeksInner(
        weekStart: mapDateTime(json, r'weekStart', r'')!,
        answered: mapValueOfType<int>(json, r'answered')!,
        correct: mapValueOfType<int>(json, r'correct')!,
        accuracyPct: mapValueOfType<int>(json, r'accuracyPct'),
      );
    }
    return null;
  }

  static List<PracticeTrendWeeksInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PracticeTrendWeeksInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PracticeTrendWeeksInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PracticeTrendWeeksInner> mapFromJson(dynamic json) {
    final map = <String, PracticeTrendWeeksInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PracticeTrendWeeksInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PracticeTrendWeeksInner-objects as value to a dart map
  static Map<String, List<PracticeTrendWeeksInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PracticeTrendWeeksInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PracticeTrendWeeksInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'weekStart',
    'answered',
    'correct',
    'accuracyPct',
  };
}

