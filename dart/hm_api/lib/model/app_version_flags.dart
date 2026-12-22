//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AppVersionFlags {
  /// Returns a new [AppVersionFlags] instance.
  AppVersionFlags({
    required this.growthPeriodProNudges,
  });

  bool growthPeriodProNudges;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AppVersionFlags &&
    other.growthPeriodProNudges == growthPeriodProNudges;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (growthPeriodProNudges.hashCode);

  @override
  String toString() => 'AppVersionFlags[growthPeriodProNudges=$growthPeriodProNudges]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'growth.pro_nudges'] = this.growthPeriodProNudges;
    return json;
  }

  /// Returns a new [AppVersionFlags] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AppVersionFlags? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AppVersionFlags[$key]" is missing from JSON.');
        });
        assert(json[r'growth.pro_nudges'] != null, 'Required key "AppVersionFlags[growth.pro_nudges]" has a null value in JSON.');
        return true;
      }());

      return AppVersionFlags(
        growthPeriodProNudges: mapValueOfType<bool>(json, r'growth.pro_nudges')!,
      );
    }
    return null;
  }

  static List<AppVersionFlags> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AppVersionFlags>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppVersionFlags.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AppVersionFlags> mapFromJson(dynamic json) {
    final map = <String, AppVersionFlags>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AppVersionFlags.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AppVersionFlags-objects as value to a dart map
  static Map<String, List<AppVersionFlags>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AppVersionFlags>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AppVersionFlags.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'growth.pro_nudges',
  };
}

