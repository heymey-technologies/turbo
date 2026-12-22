//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NoticeOpened {
  /// Returns a new [NoticeOpened] instance.
  NoticeOpened({
    required this.opened,
    required this.route,
  });

  bool opened;

  String? route;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NoticeOpened &&
    other.opened == opened &&
    other.route == route;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (opened.hashCode) +
    (route == null ? 0 : route!.hashCode);

  @override
  String toString() => 'NoticeOpened[opened=$opened, route=$route]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'opened'] = this.opened;
    if (this.route != null) {
      json[r'route'] = this.route;
    } else {
      json[r'route'] = null;
    }
    return json;
  }

  /// Returns a new [NoticeOpened] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NoticeOpened? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "NoticeOpened[$key]" is missing from JSON.');
        });
        assert(json[r'opened'] != null, 'Required key "NoticeOpened[opened]" has a null value in JSON.');
        return true;
      }());

      return NoticeOpened(
        opened: mapValueOfType<bool>(json, r'opened')!,
        route: mapValueOfType<String>(json, r'route'),
      );
    }
    return null;
  }

  static List<NoticeOpened> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NoticeOpened>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NoticeOpened.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NoticeOpened> mapFromJson(dynamic json) {
    final map = <String, NoticeOpened>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NoticeOpened.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NoticeOpened-objects as value to a dart map
  static Map<String, List<NoticeOpened>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NoticeOpened>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NoticeOpened.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'opened',
    'route',
  };
}

