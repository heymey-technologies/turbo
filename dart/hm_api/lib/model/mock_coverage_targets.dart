//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockCoverageTargets {
  /// Returns a new [MockCoverageTargets] instance.
  MockCoverageTargets({
    required this.full,
    required this.sectional,
    required this.freeFull,
    required this.mix,
    required this.mixValid,
  });

  int full;

  int sectional;

  int freeFull;

  MockCoverageTargetsMix mix;

  /// False when the Desk settings do not add up to 100 and the default mix is used.
  bool mixValid;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockCoverageTargets &&
    other.full == full &&
    other.sectional == sectional &&
    other.freeFull == freeFull &&
    other.mix == mix &&
    other.mixValid == mixValid;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (full.hashCode) +
    (sectional.hashCode) +
    (freeFull.hashCode) +
    (mix.hashCode) +
    (mixValid.hashCode);

  @override
  String toString() => 'MockCoverageTargets[full=$full, sectional=$sectional, freeFull=$freeFull, mix=$mix, mixValid=$mixValid]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'full'] = this.full;
      json[r'sectional'] = this.sectional;
      json[r'freeFull'] = this.freeFull;
      json[r'mix'] = this.mix;
      json[r'mixValid'] = this.mixValid;
    return json;
  }

  /// Returns a new [MockCoverageTargets] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockCoverageTargets? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockCoverageTargets[$key]" is missing from JSON.');
        });
        assert(json[r'full'] != null, 'Required key "MockCoverageTargets[full]" has a null value in JSON.');
        assert(json[r'sectional'] != null, 'Required key "MockCoverageTargets[sectional]" has a null value in JSON.');
        assert(json[r'freeFull'] != null, 'Required key "MockCoverageTargets[freeFull]" has a null value in JSON.');
        assert(json[r'mix'] != null, 'Required key "MockCoverageTargets[mix]" has a null value in JSON.');
        assert(json[r'mixValid'] != null, 'Required key "MockCoverageTargets[mixValid]" has a null value in JSON.');
        return true;
      }());

      return MockCoverageTargets(
        full: mapValueOfType<int>(json, r'full')!,
        sectional: mapValueOfType<int>(json, r'sectional')!,
        freeFull: mapValueOfType<int>(json, r'freeFull')!,
        mix: MockCoverageTargetsMix.fromJson(json[r'mix'])!,
        mixValid: mapValueOfType<bool>(json, r'mixValid')!,
      );
    }
    return null;
  }

  static List<MockCoverageTargets> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockCoverageTargets>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockCoverageTargets.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockCoverageTargets> mapFromJson(dynamic json) {
    final map = <String, MockCoverageTargets>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockCoverageTargets.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockCoverageTargets-objects as value to a dart map
  static Map<String, List<MockCoverageTargets>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockCoverageTargets>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockCoverageTargets.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'full',
    'sectional',
    'freeFull',
    'mix',
    'mixValid',
  };
}

