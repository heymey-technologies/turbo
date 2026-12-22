//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SurpriseOdds {
  /// Returns a new [SurpriseOdds] instance.
  SurpriseOdds({
    required this.chancePercent,
    this.points = const [],
    required this.rules,
  });

  /// Minimum value: 0
  /// Maximum value: 100
  int chancePercent;

  List<int> points;

  String rules;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SurpriseOdds &&
    other.chancePercent == chancePercent &&
    _deepEquality.equals(other.points, points) &&
    other.rules == rules;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (chancePercent.hashCode) +
    (points.hashCode) +
    (rules.hashCode);

  @override
  String toString() => 'SurpriseOdds[chancePercent=$chancePercent, points=$points, rules=$rules]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'chancePercent'] = this.chancePercent;
      json[r'points'] = this.points;
      json[r'rules'] = this.rules;
    return json;
  }

  /// Returns a new [SurpriseOdds] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SurpriseOdds? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SurpriseOdds[$key]" is missing from JSON.');
        });
        assert(json[r'chancePercent'] != null, 'Required key "SurpriseOdds[chancePercent]" has a null value in JSON.');
        assert(json[r'points'] != null, 'Required key "SurpriseOdds[points]" has a null value in JSON.');
        assert(json[r'rules'] != null, 'Required key "SurpriseOdds[rules]" has a null value in JSON.');
        return true;
      }());

      return SurpriseOdds(
        chancePercent: mapValueOfType<int>(json, r'chancePercent')!,
        points: json[r'points'] is Iterable
            ? (json[r'points'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        rules: mapValueOfType<String>(json, r'rules')!,
      );
    }
    return null;
  }

  static List<SurpriseOdds> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SurpriseOdds>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SurpriseOdds.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SurpriseOdds> mapFromJson(dynamic json) {
    final map = <String, SurpriseOdds>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SurpriseOdds.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SurpriseOdds-objects as value to a dart map
  static Map<String, List<SurpriseOdds>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SurpriseOdds>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SurpriseOdds.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'chancePercent',
    'points',
    'rules',
  };
}

