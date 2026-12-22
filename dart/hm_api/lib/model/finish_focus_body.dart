//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinishFocusBody {
  /// Returns a new [FinishFocusBody] instance.
  FinishFocusBody({
    required this.focusSeconds,
    required this.breakSeconds,
    required this.interruptions,
    required this.completed,
  });

  /// Minimum value: 0
  /// Maximum value: 86400
  int focusSeconds;

  /// Minimum value: 0
  /// Maximum value: 86400
  int breakSeconds;

  /// Minimum value: 0
  /// Maximum value: 999
  int interruptions;

  bool completed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinishFocusBody &&
    other.focusSeconds == focusSeconds &&
    other.breakSeconds == breakSeconds &&
    other.interruptions == interruptions &&
    other.completed == completed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (focusSeconds.hashCode) +
    (breakSeconds.hashCode) +
    (interruptions.hashCode) +
    (completed.hashCode);

  @override
  String toString() => 'FinishFocusBody[focusSeconds=$focusSeconds, breakSeconds=$breakSeconds, interruptions=$interruptions, completed=$completed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'focusSeconds'] = this.focusSeconds;
      json[r'breakSeconds'] = this.breakSeconds;
      json[r'interruptions'] = this.interruptions;
      json[r'completed'] = this.completed;
    return json;
  }

  /// Returns a new [FinishFocusBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinishFocusBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinishFocusBody[$key]" is missing from JSON.');
        });
        assert(json[r'focusSeconds'] != null, 'Required key "FinishFocusBody[focusSeconds]" has a null value in JSON.');
        assert(json[r'breakSeconds'] != null, 'Required key "FinishFocusBody[breakSeconds]" has a null value in JSON.');
        assert(json[r'interruptions'] != null, 'Required key "FinishFocusBody[interruptions]" has a null value in JSON.');
        assert(json[r'completed'] != null, 'Required key "FinishFocusBody[completed]" has a null value in JSON.');
        return true;
      }());

      return FinishFocusBody(
        focusSeconds: mapValueOfType<int>(json, r'focusSeconds')!,
        breakSeconds: mapValueOfType<int>(json, r'breakSeconds')!,
        interruptions: mapValueOfType<int>(json, r'interruptions')!,
        completed: mapValueOfType<bool>(json, r'completed')!,
      );
    }
    return null;
  }

  static List<FinishFocusBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinishFocusBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinishFocusBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinishFocusBody> mapFromJson(dynamic json) {
    final map = <String, FinishFocusBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinishFocusBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinishFocusBody-objects as value to a dart map
  static Map<String, List<FinishFocusBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinishFocusBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinishFocusBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'focusSeconds',
    'breakSeconds',
    'interruptions',
    'completed',
  };
}

