//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CalendarFeedLink {
  /// Returns a new [CalendarFeedLink] instance.
  CalendarFeedLink({
    required this.path,
    required this.createdAt,
  });

  String path;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CalendarFeedLink &&
    other.path == path &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (path.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'CalendarFeedLink[path=$path, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'path'] = this.path;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [CalendarFeedLink] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CalendarFeedLink? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CalendarFeedLink[$key]" is missing from JSON.');
        });
        assert(json[r'path'] != null, 'Required key "CalendarFeedLink[path]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "CalendarFeedLink[createdAt]" has a null value in JSON.');
        return true;
      }());

      return CalendarFeedLink(
        path: mapValueOfType<String>(json, r'path')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<CalendarFeedLink> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CalendarFeedLink>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CalendarFeedLink.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CalendarFeedLink> mapFromJson(dynamic json) {
    final map = <String, CalendarFeedLink>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CalendarFeedLink.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CalendarFeedLink-objects as value to a dart map
  static Map<String, List<CalendarFeedLink>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CalendarFeedLink>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CalendarFeedLink.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'path',
    'createdAt',
  };
}

