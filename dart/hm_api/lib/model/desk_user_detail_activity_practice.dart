//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailActivityPractice {
  /// Returns a new [DeskUserDetailActivityPractice] instance.
  DeskUserDetailActivityPractice({
    required this.answered,
    required this.correct,
    required this.accuracyPct,
  });

  int answered;

  int correct;

  int? accuracyPct;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailActivityPractice &&
    other.answered == answered &&
    other.correct == correct &&
    other.accuracyPct == accuracyPct;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (answered.hashCode) +
    (correct.hashCode) +
    (accuracyPct == null ? 0 : accuracyPct!.hashCode);

  @override
  String toString() => 'DeskUserDetailActivityPractice[answered=$answered, correct=$correct, accuracyPct=$accuracyPct]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'answered'] = this.answered;
      json[r'correct'] = this.correct;
    if (this.accuracyPct != null) {
      json[r'accuracyPct'] = this.accuracyPct;
    } else {
      json[r'accuracyPct'] = null;
    }
    return json;
  }

  /// Returns a new [DeskUserDetailActivityPractice] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailActivityPractice? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailActivityPractice[$key]" is missing from JSON.');
        });
        assert(json[r'answered'] != null, 'Required key "DeskUserDetailActivityPractice[answered]" has a null value in JSON.');
        assert(json[r'correct'] != null, 'Required key "DeskUserDetailActivityPractice[correct]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailActivityPractice(
        answered: mapValueOfType<int>(json, r'answered')!,
        correct: mapValueOfType<int>(json, r'correct')!,
        accuracyPct: mapValueOfType<int>(json, r'accuracyPct'),
      );
    }
    return null;
  }

  static List<DeskUserDetailActivityPractice> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailActivityPractice>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailActivityPractice.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailActivityPractice> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailActivityPractice>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailActivityPractice.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailActivityPractice-objects as value to a dart map
  static Map<String, List<DeskUserDetailActivityPractice>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailActivityPractice>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailActivityPractice.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'answered',
    'correct',
    'accuracyPct',
  };
}

