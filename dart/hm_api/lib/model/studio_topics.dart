//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudioTopics {
  /// Returns a new [StudioTopics] instance.
  StudioTopics({
    this.topics = const [],
  });

  List<StudioTopicsTopicsInner> topics;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudioTopics &&
    _deepEquality.equals(other.topics, topics);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (topics.hashCode);

  @override
  String toString() => 'StudioTopics[topics=$topics]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'topics'] = this.topics;
    return json;
  }

  /// Returns a new [StudioTopics] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudioTopics? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudioTopics[$key]" is missing from JSON.');
        });
        assert(json[r'topics'] != null, 'Required key "StudioTopics[topics]" has a null value in JSON.');
        return true;
      }());

      return StudioTopics(
        topics: StudioTopicsTopicsInner.listFromJson(json[r'topics']),
      );
    }
    return null;
  }

  static List<StudioTopics> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioTopics>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioTopics.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudioTopics> mapFromJson(dynamic json) {
    final map = <String, StudioTopics>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudioTopics.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudioTopics-objects as value to a dart map
  static Map<String, List<StudioTopics>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudioTopics>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudioTopics.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'topics',
  };
}

