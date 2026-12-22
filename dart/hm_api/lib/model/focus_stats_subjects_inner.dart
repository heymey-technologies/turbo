//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FocusStatsSubjectsInner {
  /// Returns a new [FocusStatsSubjectsInner] instance.
  FocusStatsSubjectsInner({
    required this.subject,
    required this.focusSeconds,
  });

  String subject;

  int focusSeconds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FocusStatsSubjectsInner &&
    other.subject == subject &&
    other.focusSeconds == focusSeconds;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (subject.hashCode) +
    (focusSeconds.hashCode);

  @override
  String toString() => 'FocusStatsSubjectsInner[subject=$subject, focusSeconds=$focusSeconds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'subject'] = this.subject;
      json[r'focusSeconds'] = this.focusSeconds;
    return json;
  }

  /// Returns a new [FocusStatsSubjectsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FocusStatsSubjectsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FocusStatsSubjectsInner[$key]" is missing from JSON.');
        });
        assert(json[r'subject'] != null, 'Required key "FocusStatsSubjectsInner[subject]" has a null value in JSON.');
        assert(json[r'focusSeconds'] != null, 'Required key "FocusStatsSubjectsInner[focusSeconds]" has a null value in JSON.');
        return true;
      }());

      return FocusStatsSubjectsInner(
        subject: mapValueOfType<String>(json, r'subject')!,
        focusSeconds: mapValueOfType<int>(json, r'focusSeconds')!,
      );
    }
    return null;
  }

  static List<FocusStatsSubjectsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FocusStatsSubjectsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FocusStatsSubjectsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FocusStatsSubjectsInner> mapFromJson(dynamic json) {
    final map = <String, FocusStatsSubjectsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FocusStatsSubjectsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FocusStatsSubjectsInner-objects as value to a dart map
  static Map<String, List<FocusStatsSubjectsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FocusStatsSubjectsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FocusStatsSubjectsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'subject',
    'focusSeconds',
  };
}

