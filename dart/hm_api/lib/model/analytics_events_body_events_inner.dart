//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AnalyticsEventsBodyEventsInner {
  /// Returns a new [AnalyticsEventsBodyEventsInner] instance.
  AnalyticsEventsBodyEventsInner({
    required this.name,
    required this.at,
    this.props = const {},
  });

  String name;

  DateTime at;

  Map<String, Object> props;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AnalyticsEventsBodyEventsInner &&
    other.name == name &&
    other.at == at &&
    _deepEquality.equals(other.props, props);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (at.hashCode) +
    (props.hashCode);

  @override
  String toString() => 'AnalyticsEventsBodyEventsInner[name=$name, at=$at, props=$props]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
      json[r'at'] = this.at.toUtc().toIso8601String();
      json[r'props'] = this.props;
    return json;
  }

  /// Returns a new [AnalyticsEventsBodyEventsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AnalyticsEventsBodyEventsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AnalyticsEventsBodyEventsInner[$key]" is missing from JSON.');
        });
        assert(json[r'name'] != null, 'Required key "AnalyticsEventsBodyEventsInner[name]" has a null value in JSON.');
        assert(json[r'at'] != null, 'Required key "AnalyticsEventsBodyEventsInner[at]" has a null value in JSON.');
        return true;
      }());

      return AnalyticsEventsBodyEventsInner(
        name: mapValueOfType<String>(json, r'name')!,
        at: mapDateTime(json, r'at', r'')!,
        props: mapCastOfType<String, Object>(json, r'props') ?? const {},
      );
    }
    return null;
  }

  static List<AnalyticsEventsBodyEventsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AnalyticsEventsBodyEventsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AnalyticsEventsBodyEventsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AnalyticsEventsBodyEventsInner> mapFromJson(dynamic json) {
    final map = <String, AnalyticsEventsBodyEventsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AnalyticsEventsBodyEventsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AnalyticsEventsBodyEventsInner-objects as value to a dart map
  static Map<String, List<AnalyticsEventsBodyEventsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AnalyticsEventsBodyEventsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AnalyticsEventsBodyEventsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'at',
  };
}

