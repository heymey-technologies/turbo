//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MeBadges {
  /// Returns a new [MeBadges] instance.
  MeBadges({
    required this.alerts,
    required this.chats,
    required this.notifications,
  });

  int alerts;

  int chats;

  int notifications;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MeBadges &&
    other.alerts == alerts &&
    other.chats == chats &&
    other.notifications == notifications;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (alerts.hashCode) +
    (chats.hashCode) +
    (notifications.hashCode);

  @override
  String toString() => 'MeBadges[alerts=$alerts, chats=$chats, notifications=$notifications]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'alerts'] = this.alerts;
      json[r'chats'] = this.chats;
      json[r'notifications'] = this.notifications;
    return json;
  }

  /// Returns a new [MeBadges] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MeBadges? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MeBadges[$key]" is missing from JSON.');
        });
        assert(json[r'alerts'] != null, 'Required key "MeBadges[alerts]" has a null value in JSON.');
        assert(json[r'chats'] != null, 'Required key "MeBadges[chats]" has a null value in JSON.');
        assert(json[r'notifications'] != null, 'Required key "MeBadges[notifications]" has a null value in JSON.');
        return true;
      }());

      return MeBadges(
        alerts: mapValueOfType<int>(json, r'alerts')!,
        chats: mapValueOfType<int>(json, r'chats')!,
        notifications: mapValueOfType<int>(json, r'notifications')!,
      );
    }
    return null;
  }

  static List<MeBadges> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MeBadges>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MeBadges.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MeBadges> mapFromJson(dynamic json) {
    final map = <String, MeBadges>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MeBadges.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MeBadges-objects as value to a dart map
  static Map<String, List<MeBadges>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MeBadges>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MeBadges.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'alerts',
    'chats',
    'notifications',
  };
}

