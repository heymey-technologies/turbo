//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TrophyItemProgress {
  /// Returns a new [TrophyItemProgress] instance.
  TrophyItemProgress({
    required this.current,
    required this.target,
  });

  /// Minimum value: 0
  int current;

  int target;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TrophyItemProgress &&
    other.current == current &&
    other.target == target;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (current.hashCode) +
    (target.hashCode);

  @override
  String toString() => 'TrophyItemProgress[current=$current, target=$target]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'current'] = this.current;
      json[r'target'] = this.target;
    return json;
  }

  /// Returns a new [TrophyItemProgress] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TrophyItemProgress? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TrophyItemProgress[$key]" is missing from JSON.');
        });
        assert(json[r'current'] != null, 'Required key "TrophyItemProgress[current]" has a null value in JSON.');
        assert(json[r'target'] != null, 'Required key "TrophyItemProgress[target]" has a null value in JSON.');
        return true;
      }());

      return TrophyItemProgress(
        current: mapValueOfType<int>(json, r'current')!,
        target: mapValueOfType<int>(json, r'target')!,
      );
    }
    return null;
  }

  static List<TrophyItemProgress> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TrophyItemProgress>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TrophyItemProgress.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TrophyItemProgress> mapFromJson(dynamic json) {
    final map = <String, TrophyItemProgress>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TrophyItemProgress.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TrophyItemProgress-objects as value to a dart map
  static Map<String, List<TrophyItemProgress>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TrophyItemProgress>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TrophyItemProgress.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'current',
    'target',
  };
}

