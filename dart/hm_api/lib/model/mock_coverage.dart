//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockCoverage {
  /// Returns a new [MockCoverage] instance.
  MockCoverage({
    this.items = const [],
    required this.targets,
  });

  List<MockCoverageRow> items;

  MockCoverageTargets targets;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockCoverage &&
    _deepEquality.equals(other.items, items) &&
    other.targets == targets;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (targets.hashCode);

  @override
  String toString() => 'MockCoverage[items=$items, targets=$targets]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'targets'] = this.targets;
    return json;
  }

  /// Returns a new [MockCoverage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockCoverage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockCoverage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "MockCoverage[items]" has a null value in JSON.');
        assert(json[r'targets'] != null, 'Required key "MockCoverage[targets]" has a null value in JSON.');
        return true;
      }());

      return MockCoverage(
        items: MockCoverageRow.listFromJson(json[r'items']),
        targets: MockCoverageTargets.fromJson(json[r'targets'])!,
      );
    }
    return null;
  }

  static List<MockCoverage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockCoverage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockCoverage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockCoverage> mapFromJson(dynamic json) {
    final map = <String, MockCoverage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockCoverage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockCoverage-objects as value to a dart map
  static Map<String, List<MockCoverage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockCoverage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockCoverage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'targets',
  };
}

