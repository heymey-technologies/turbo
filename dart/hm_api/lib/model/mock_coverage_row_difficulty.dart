//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockCoverageRowDifficulty {
  /// Returns a new [MockCoverageRowDifficulty] instance.
  MockCoverageRowDifficulty({
    required this.easy,
    required this.medium,
    required this.hard,
  });

  int easy;

  int medium;

  int hard;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockCoverageRowDifficulty &&
    other.easy == easy &&
    other.medium == medium &&
    other.hard == hard;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (easy.hashCode) +
    (medium.hashCode) +
    (hard.hashCode);

  @override
  String toString() => 'MockCoverageRowDifficulty[easy=$easy, medium=$medium, hard=$hard]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'easy'] = this.easy;
      json[r'medium'] = this.medium;
      json[r'hard'] = this.hard;
    return json;
  }

  /// Returns a new [MockCoverageRowDifficulty] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockCoverageRowDifficulty? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockCoverageRowDifficulty[$key]" is missing from JSON.');
        });
        assert(json[r'easy'] != null, 'Required key "MockCoverageRowDifficulty[easy]" has a null value in JSON.');
        assert(json[r'medium'] != null, 'Required key "MockCoverageRowDifficulty[medium]" has a null value in JSON.');
        assert(json[r'hard'] != null, 'Required key "MockCoverageRowDifficulty[hard]" has a null value in JSON.');
        return true;
      }());

      return MockCoverageRowDifficulty(
        easy: mapValueOfType<int>(json, r'easy')!,
        medium: mapValueOfType<int>(json, r'medium')!,
        hard: mapValueOfType<int>(json, r'hard')!,
      );
    }
    return null;
  }

  static List<MockCoverageRowDifficulty> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockCoverageRowDifficulty>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockCoverageRowDifficulty.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockCoverageRowDifficulty> mapFromJson(dynamic json) {
    final map = <String, MockCoverageRowDifficulty>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockCoverageRowDifficulty.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockCoverageRowDifficulty-objects as value to a dart map
  static Map<String, List<MockCoverageRowDifficulty>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockCoverageRowDifficulty>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockCoverageRowDifficulty.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'easy',
    'medium',
    'hard',
  };
}

