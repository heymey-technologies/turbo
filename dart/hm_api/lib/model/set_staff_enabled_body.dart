//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SetStaffEnabledBody {
  /// Returns a new [SetStaffEnabledBody] instance.
  SetStaffEnabledBody({
    required this.userId,
    required this.enabled,
    this.reason,
  });

  String userId;

  bool enabled;

  String? reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetStaffEnabledBody &&
    other.userId == userId &&
    other.enabled == enabled &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (enabled.hashCode) +
    (reason == null ? 0 : reason!.hashCode);

  @override
  String toString() => 'SetStaffEnabledBody[userId=$userId, enabled=$enabled, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
      json[r'enabled'] = this.enabled;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
    return json;
  }

  /// Returns a new [SetStaffEnabledBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetStaffEnabledBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SetStaffEnabledBody[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "SetStaffEnabledBody[userId]" has a null value in JSON.');
        assert(json[r'enabled'] != null, 'Required key "SetStaffEnabledBody[enabled]" has a null value in JSON.');
        return true;
      }());

      return SetStaffEnabledBody(
        userId: mapValueOfType<String>(json, r'userId')!,
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        reason: mapValueOfType<String>(json, r'reason'),
      );
    }
    return null;
  }

  static List<SetStaffEnabledBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetStaffEnabledBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetStaffEnabledBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetStaffEnabledBody> mapFromJson(dynamic json) {
    final map = <String, SetStaffEnabledBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetStaffEnabledBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetStaffEnabledBody-objects as value to a dart map
  static Map<String, List<SetStaffEnabledBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetStaffEnabledBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetStaffEnabledBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'enabled',
  };
}

