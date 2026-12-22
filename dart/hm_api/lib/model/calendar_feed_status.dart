//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CalendarFeedStatus {
  /// Returns a new [CalendarFeedStatus] instance.
  CalendarFeedStatus({
    required this.active,
    required this.createdAt,
  });

  bool active;

  DateTime? createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CalendarFeedStatus &&
    other.active == active &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (createdAt == null ? 0 : createdAt!.hashCode);

  @override
  String toString() => 'CalendarFeedStatus[active=$active, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
    if (this.createdAt != null) {
      json[r'createdAt'] = this.createdAt!.toUtc().toIso8601String();
    } else {
      json[r'createdAt'] = null;
    }
    return json;
  }

  /// Returns a new [CalendarFeedStatus] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CalendarFeedStatus? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CalendarFeedStatus[$key]" is missing from JSON.');
        });
        assert(json[r'active'] != null, 'Required key "CalendarFeedStatus[active]" has a null value in JSON.');
        return true;
      }());

      return CalendarFeedStatus(
        active: mapValueOfType<bool>(json, r'active')!,
        createdAt: mapDateTime(json, r'createdAt', r''),
      );
    }
    return null;
  }

  static List<CalendarFeedStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CalendarFeedStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CalendarFeedStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CalendarFeedStatus> mapFromJson(dynamic json) {
    final map = <String, CalendarFeedStatus>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CalendarFeedStatus.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CalendarFeedStatus-objects as value to a dart map
  static Map<String, List<CalendarFeedStatus>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CalendarFeedStatus>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CalendarFeedStatus.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'createdAt',
  };
}

