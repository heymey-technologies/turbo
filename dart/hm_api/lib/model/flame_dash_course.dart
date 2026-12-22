//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashCourse {
  /// Returns a new [FlameDashCourse] instance.
  FlameDashCourse({
    required this.digest,
    required this.practice,
    required this.startedAt,
    required this.durationMs,
    this.gates = const [],
  });

  String digest;

  bool practice;

  DateTime startedAt;

  int durationMs;

  List<FlameDashGate> gates;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashCourse &&
    other.digest == digest &&
    other.practice == practice &&
    other.startedAt == startedAt &&
    other.durationMs == durationMs &&
    _deepEquality.equals(other.gates, gates);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (digest.hashCode) +
    (practice.hashCode) +
    (startedAt.hashCode) +
    (durationMs.hashCode) +
    (gates.hashCode);

  @override
  String toString() => 'FlameDashCourse[digest=$digest, practice=$practice, startedAt=$startedAt, durationMs=$durationMs, gates=$gates]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'digest'] = this.digest;
      json[r'practice'] = this.practice;
      json[r'startedAt'] = this.startedAt.toUtc().toIso8601String();
      json[r'durationMs'] = this.durationMs;
      json[r'gates'] = this.gates;
    return json;
  }

  /// Returns a new [FlameDashCourse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashCourse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashCourse[$key]" is missing from JSON.');
        });
        assert(json[r'digest'] != null, 'Required key "FlameDashCourse[digest]" has a null value in JSON.');
        assert(json[r'practice'] != null, 'Required key "FlameDashCourse[practice]" has a null value in JSON.');
        assert(json[r'startedAt'] != null, 'Required key "FlameDashCourse[startedAt]" has a null value in JSON.');
        assert(json[r'durationMs'] != null, 'Required key "FlameDashCourse[durationMs]" has a null value in JSON.');
        assert(json[r'gates'] != null, 'Required key "FlameDashCourse[gates]" has a null value in JSON.');
        return true;
      }());

      return FlameDashCourse(
        digest: mapValueOfType<String>(json, r'digest')!,
        practice: mapValueOfType<bool>(json, r'practice')!,
        startedAt: mapDateTime(json, r'startedAt', r'')!,
        durationMs: mapValueOfType<int>(json, r'durationMs')!,
        gates: FlameDashGate.listFromJson(json[r'gates']),
      );
    }
    return null;
  }

  static List<FlameDashCourse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashCourse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashCourse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashCourse> mapFromJson(dynamic json) {
    final map = <String, FlameDashCourse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashCourse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashCourse-objects as value to a dart map
  static Map<String, List<FlameDashCourse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashCourse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashCourse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'digest',
    'practice',
    'startedAt',
    'durationMs',
    'gates',
  };
}

