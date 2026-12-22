//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockBriefSectionsInner {
  /// Returns a new [MockBriefSectionsInner] instance.
  MockBriefSectionsInner({
    required this.code,
    required this.name,
    required this.questionCount,
    required this.minutes,
    required this.attemptLimit,
  });

  String code;

  String name;

  /// Minimum value: 0
  int questionCount;

  int? minutes;

  int? attemptLimit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockBriefSectionsInner &&
    other.code == code &&
    other.name == name &&
    other.questionCount == questionCount &&
    other.minutes == minutes &&
    other.attemptLimit == attemptLimit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (name.hashCode) +
    (questionCount.hashCode) +
    (minutes == null ? 0 : minutes!.hashCode) +
    (attemptLimit == null ? 0 : attemptLimit!.hashCode);

  @override
  String toString() => 'MockBriefSectionsInner[code=$code, name=$name, questionCount=$questionCount, minutes=$minutes, attemptLimit=$attemptLimit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'name'] = this.name;
      json[r'questionCount'] = this.questionCount;
    if (this.minutes != null) {
      json[r'minutes'] = this.minutes;
    } else {
      json[r'minutes'] = null;
    }
    if (this.attemptLimit != null) {
      json[r'attemptLimit'] = this.attemptLimit;
    } else {
      json[r'attemptLimit'] = null;
    }
    return json;
  }

  /// Returns a new [MockBriefSectionsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockBriefSectionsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockBriefSectionsInner[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "MockBriefSectionsInner[code]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "MockBriefSectionsInner[name]" has a null value in JSON.');
        assert(json[r'questionCount'] != null, 'Required key "MockBriefSectionsInner[questionCount]" has a null value in JSON.');
        return true;
      }());

      return MockBriefSectionsInner(
        code: mapValueOfType<String>(json, r'code')!,
        name: mapValueOfType<String>(json, r'name')!,
        questionCount: mapValueOfType<int>(json, r'questionCount')!,
        minutes: mapValueOfType<int>(json, r'minutes'),
        attemptLimit: mapValueOfType<int>(json, r'attemptLimit'),
      );
    }
    return null;
  }

  static List<MockBriefSectionsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockBriefSectionsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockBriefSectionsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockBriefSectionsInner> mapFromJson(dynamic json) {
    final map = <String, MockBriefSectionsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockBriefSectionsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockBriefSectionsInner-objects as value to a dart map
  static Map<String, List<MockBriefSectionsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockBriefSectionsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockBriefSectionsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'name',
    'questionCount',
    'minutes',
    'attemptLimit',
  };
}

