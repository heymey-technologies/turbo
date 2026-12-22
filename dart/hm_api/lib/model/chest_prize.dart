//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChestPrize {
  /// Returns a new [ChestPrize] instance.
  ChestPrize({
    required this.points,
    required this.chancePercent,
  });

  /// Minimum value: 1
  int points;

  /// Minimum value: 0
  /// Maximum value: 100
  num chancePercent;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChestPrize &&
    other.points == points &&
    other.chancePercent == chancePercent;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (points.hashCode) +
    (chancePercent.hashCode);

  @override
  String toString() => 'ChestPrize[points=$points, chancePercent=$chancePercent]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'points'] = this.points;
      json[r'chancePercent'] = this.chancePercent;
    return json;
  }

  /// Returns a new [ChestPrize] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChestPrize? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChestPrize[$key]" is missing from JSON.');
        });
        assert(json[r'points'] != null, 'Required key "ChestPrize[points]" has a null value in JSON.');
        assert(json[r'chancePercent'] != null, 'Required key "ChestPrize[chancePercent]" has a null value in JSON.');
        return true;
      }());

      return ChestPrize(
        points: mapValueOfType<int>(json, r'points')!,
        chancePercent: num.parse('${json[r'chancePercent']}'),
      );
    }
    return null;
  }

  static List<ChestPrize> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChestPrize>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChestPrize.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChestPrize> mapFromJson(dynamic json) {
    final map = <String, ChestPrize>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChestPrize.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChestPrize-objects as value to a dart map
  static Map<String, List<ChestPrize>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChestPrize>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChestPrize.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'points',
    'chancePercent',
  };
}

