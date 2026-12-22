//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockCoverageRowSectionsInner {
  /// Returns a new [MockCoverageRowSectionsInner] instance.
  MockCoverageRowSectionsInner({
    required this.code,
    required this.name,
    required this.needed,
    required this.available,
    required this.easy,
    required this.medium,
    required this.hard,
    required this.hardWanted,
    required this.hardShort,
  });

  String code;

  String name;

  int needed;

  int available;

  int easy;

  int medium;

  int hard;

  int hardWanted;

  int hardShort;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockCoverageRowSectionsInner &&
    other.code == code &&
    other.name == name &&
    other.needed == needed &&
    other.available == available &&
    other.easy == easy &&
    other.medium == medium &&
    other.hard == hard &&
    other.hardWanted == hardWanted &&
    other.hardShort == hardShort;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (name.hashCode) +
    (needed.hashCode) +
    (available.hashCode) +
    (easy.hashCode) +
    (medium.hashCode) +
    (hard.hashCode) +
    (hardWanted.hashCode) +
    (hardShort.hashCode);

  @override
  String toString() => 'MockCoverageRowSectionsInner[code=$code, name=$name, needed=$needed, available=$available, easy=$easy, medium=$medium, hard=$hard, hardWanted=$hardWanted, hardShort=$hardShort]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'name'] = this.name;
      json[r'needed'] = this.needed;
      json[r'available'] = this.available;
      json[r'easy'] = this.easy;
      json[r'medium'] = this.medium;
      json[r'hard'] = this.hard;
      json[r'hardWanted'] = this.hardWanted;
      json[r'hardShort'] = this.hardShort;
    return json;
  }

  /// Returns a new [MockCoverageRowSectionsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockCoverageRowSectionsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockCoverageRowSectionsInner[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "MockCoverageRowSectionsInner[code]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "MockCoverageRowSectionsInner[name]" has a null value in JSON.');
        assert(json[r'needed'] != null, 'Required key "MockCoverageRowSectionsInner[needed]" has a null value in JSON.');
        assert(json[r'available'] != null, 'Required key "MockCoverageRowSectionsInner[available]" has a null value in JSON.');
        assert(json[r'easy'] != null, 'Required key "MockCoverageRowSectionsInner[easy]" has a null value in JSON.');
        assert(json[r'medium'] != null, 'Required key "MockCoverageRowSectionsInner[medium]" has a null value in JSON.');
        assert(json[r'hard'] != null, 'Required key "MockCoverageRowSectionsInner[hard]" has a null value in JSON.');
        assert(json[r'hardWanted'] != null, 'Required key "MockCoverageRowSectionsInner[hardWanted]" has a null value in JSON.');
        assert(json[r'hardShort'] != null, 'Required key "MockCoverageRowSectionsInner[hardShort]" has a null value in JSON.');
        return true;
      }());

      return MockCoverageRowSectionsInner(
        code: mapValueOfType<String>(json, r'code')!,
        name: mapValueOfType<String>(json, r'name')!,
        needed: mapValueOfType<int>(json, r'needed')!,
        available: mapValueOfType<int>(json, r'available')!,
        easy: mapValueOfType<int>(json, r'easy')!,
        medium: mapValueOfType<int>(json, r'medium')!,
        hard: mapValueOfType<int>(json, r'hard')!,
        hardWanted: mapValueOfType<int>(json, r'hardWanted')!,
        hardShort: mapValueOfType<int>(json, r'hardShort')!,
      );
    }
    return null;
  }

  static List<MockCoverageRowSectionsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockCoverageRowSectionsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockCoverageRowSectionsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockCoverageRowSectionsInner> mapFromJson(dynamic json) {
    final map = <String, MockCoverageRowSectionsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockCoverageRowSectionsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockCoverageRowSectionsInner-objects as value to a dart map
  static Map<String, List<MockCoverageRowSectionsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockCoverageRowSectionsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockCoverageRowSectionsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'name',
    'needed',
    'available',
    'easy',
    'medium',
    'hard',
    'hardWanted',
    'hardShort',
  };
}

