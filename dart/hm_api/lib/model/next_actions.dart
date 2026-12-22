//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NextActions {
  /// Returns a new [NextActions] instance.
  NextActions({
    required this.best,
    this.alternatives = const [],
    required this.quick,
    required this.generatedAt,
  });

  NextAction best;

  List<NextAction> alternatives;

  NextAction quick;

  DateTime generatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NextActions &&
    other.best == best &&
    _deepEquality.equals(other.alternatives, alternatives) &&
    other.quick == quick &&
    other.generatedAt == generatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (best.hashCode) +
    (alternatives.hashCode) +
    (quick.hashCode) +
    (generatedAt.hashCode);

  @override
  String toString() => 'NextActions[best=$best, alternatives=$alternatives, quick=$quick, generatedAt=$generatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'best'] = this.best;
      json[r'alternatives'] = this.alternatives;
      json[r'quick'] = this.quick;
      json[r'generatedAt'] = this.generatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [NextActions] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NextActions? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "NextActions[$key]" is missing from JSON.');
        });
        assert(json[r'best'] != null, 'Required key "NextActions[best]" has a null value in JSON.');
        assert(json[r'alternatives'] != null, 'Required key "NextActions[alternatives]" has a null value in JSON.');
        assert(json[r'quick'] != null, 'Required key "NextActions[quick]" has a null value in JSON.');
        assert(json[r'generatedAt'] != null, 'Required key "NextActions[generatedAt]" has a null value in JSON.');
        return true;
      }());

      return NextActions(
        best: NextAction.fromJson(json[r'best'])!,
        alternatives: NextAction.listFromJson(json[r'alternatives']),
        quick: NextAction.fromJson(json[r'quick'])!,
        generatedAt: mapDateTime(json, r'generatedAt', r'')!,
      );
    }
    return null;
  }

  static List<NextActions> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NextActions>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NextActions.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NextActions> mapFromJson(dynamic json) {
    final map = <String, NextActions>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NextActions.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NextActions-objects as value to a dart map
  static Map<String, List<NextActions>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NextActions>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NextActions.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'best',
    'alternatives',
    'quick',
    'generatedAt',
  };
}

