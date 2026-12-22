//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ExpoChecklistChallenge {
  /// Returns a new [ExpoChecklistChallenge] instance.
  ExpoChecklistChallenge({
    required this.score,
    required this.total,
    required this.passMark,
  });

  /// Minimum value: 0
  int score;

  /// Minimum value: 0
  int total;

  /// Minimum value: 0
  int passMark;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ExpoChecklistChallenge &&
    other.score == score &&
    other.total == total &&
    other.passMark == passMark;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (score.hashCode) +
    (total.hashCode) +
    (passMark.hashCode);

  @override
  String toString() => 'ExpoChecklistChallenge[score=$score, total=$total, passMark=$passMark]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'score'] = this.score;
      json[r'total'] = this.total;
      json[r'passMark'] = this.passMark;
    return json;
  }

  /// Returns a new [ExpoChecklistChallenge] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ExpoChecklistChallenge? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ExpoChecklistChallenge[$key]" is missing from JSON.');
        });
        assert(json[r'score'] != null, 'Required key "ExpoChecklistChallenge[score]" has a null value in JSON.');
        assert(json[r'total'] != null, 'Required key "ExpoChecklistChallenge[total]" has a null value in JSON.');
        assert(json[r'passMark'] != null, 'Required key "ExpoChecklistChallenge[passMark]" has a null value in JSON.');
        return true;
      }());

      return ExpoChecklistChallenge(
        score: mapValueOfType<int>(json, r'score')!,
        total: mapValueOfType<int>(json, r'total')!,
        passMark: mapValueOfType<int>(json, r'passMark')!,
      );
    }
    return null;
  }

  static List<ExpoChecklistChallenge> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoChecklistChallenge>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoChecklistChallenge.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ExpoChecklistChallenge> mapFromJson(dynamic json) {
    final map = <String, ExpoChecklistChallenge>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ExpoChecklistChallenge.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ExpoChecklistChallenge-objects as value to a dart map
  static Map<String, List<ExpoChecklistChallenge>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ExpoChecklistChallenge>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ExpoChecklistChallenge.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'score',
    'total',
    'passMark',
  };
}

