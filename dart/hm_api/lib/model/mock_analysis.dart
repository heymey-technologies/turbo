//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockAnalysis {
  /// Returns a new [MockAnalysis] instance.
  MockAnalysis({
    this.timePerQuestion = const [],
    this.accuracyTrend = const [],
  });

  List<QuestionTime> timePerQuestion;

  List<AccuracyPoint> accuracyTrend;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockAnalysis &&
    _deepEquality.equals(other.timePerQuestion, timePerQuestion) &&
    _deepEquality.equals(other.accuracyTrend, accuracyTrend);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (timePerQuestion.hashCode) +
    (accuracyTrend.hashCode);

  @override
  String toString() => 'MockAnalysis[timePerQuestion=$timePerQuestion, accuracyTrend=$accuracyTrend]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'timePerQuestion'] = this.timePerQuestion;
      json[r'accuracyTrend'] = this.accuracyTrend;
    return json;
  }

  /// Returns a new [MockAnalysis] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockAnalysis? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockAnalysis[$key]" is missing from JSON.');
        });
        assert(json[r'timePerQuestion'] != null, 'Required key "MockAnalysis[timePerQuestion]" has a null value in JSON.');
        assert(json[r'accuracyTrend'] != null, 'Required key "MockAnalysis[accuracyTrend]" has a null value in JSON.');
        return true;
      }());

      return MockAnalysis(
        timePerQuestion: QuestionTime.listFromJson(json[r'timePerQuestion']),
        accuracyTrend: AccuracyPoint.listFromJson(json[r'accuracyTrend']),
      );
    }
    return null;
  }

  static List<MockAnalysis> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockAnalysis>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockAnalysis.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockAnalysis> mapFromJson(dynamic json) {
    final map = <String, MockAnalysis>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockAnalysis.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockAnalysis-objects as value to a dart map
  static Map<String, List<MockAnalysis>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockAnalysis>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockAnalysis.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'timePerQuestion',
    'accuracyTrend',
  };
}

