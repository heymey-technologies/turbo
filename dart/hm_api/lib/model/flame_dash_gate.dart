//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashGate {
  /// Returns a new [FlameDashGate] instance.
  FlameDashGate({
    required this.index,
    required this.prompt,
    this.lanes = const [],
    required this.opensAtMs,
    required this.closesAtMs,
  });

  /// Minimum value: 0
  int index;

  String prompt;

  List<FlameDashLane> lanes;

  int opensAtMs;

  int closesAtMs;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashGate &&
    other.index == index &&
    other.prompt == prompt &&
    _deepEquality.equals(other.lanes, lanes) &&
    other.opensAtMs == opensAtMs &&
    other.closesAtMs == closesAtMs;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (index.hashCode) +
    (prompt.hashCode) +
    (lanes.hashCode) +
    (opensAtMs.hashCode) +
    (closesAtMs.hashCode);

  @override
  String toString() => 'FlameDashGate[index=$index, prompt=$prompt, lanes=$lanes, opensAtMs=$opensAtMs, closesAtMs=$closesAtMs]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'index'] = this.index;
      json[r'prompt'] = this.prompt;
      json[r'lanes'] = this.lanes;
      json[r'opensAtMs'] = this.opensAtMs;
      json[r'closesAtMs'] = this.closesAtMs;
    return json;
  }

  /// Returns a new [FlameDashGate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashGate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashGate[$key]" is missing from JSON.');
        });
        assert(json[r'index'] != null, 'Required key "FlameDashGate[index]" has a null value in JSON.');
        assert(json[r'prompt'] != null, 'Required key "FlameDashGate[prompt]" has a null value in JSON.');
        assert(json[r'lanes'] != null, 'Required key "FlameDashGate[lanes]" has a null value in JSON.');
        assert(json[r'opensAtMs'] != null, 'Required key "FlameDashGate[opensAtMs]" has a null value in JSON.');
        assert(json[r'closesAtMs'] != null, 'Required key "FlameDashGate[closesAtMs]" has a null value in JSON.');
        return true;
      }());

      return FlameDashGate(
        index: mapValueOfType<int>(json, r'index')!,
        prompt: mapValueOfType<String>(json, r'prompt')!,
        lanes: FlameDashLane.listFromJson(json[r'lanes']),
        opensAtMs: mapValueOfType<int>(json, r'opensAtMs')!,
        closesAtMs: mapValueOfType<int>(json, r'closesAtMs')!,
      );
    }
    return null;
  }

  static List<FlameDashGate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashGate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashGate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashGate> mapFromJson(dynamic json) {
    final map = <String, FlameDashGate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashGate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashGate-objects as value to a dart map
  static Map<String, List<FlameDashGate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashGate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashGate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'index',
    'prompt',
    'lanes',
    'opensAtMs',
    'closesAtMs',
  };
}

