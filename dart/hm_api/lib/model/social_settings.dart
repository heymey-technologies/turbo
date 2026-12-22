//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SocialSettings {
  /// Returns a new [SocialSettings] instance.
  SocialSettings({
    required this.bio,
    required this.isPrivate,
    required this.allowDmFromAnyone,
  });

  String bio;

  bool isPrivate;

  bool allowDmFromAnyone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SocialSettings &&
    other.bio == bio &&
    other.isPrivate == isPrivate &&
    other.allowDmFromAnyone == allowDmFromAnyone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (bio.hashCode) +
    (isPrivate.hashCode) +
    (allowDmFromAnyone.hashCode);

  @override
  String toString() => 'SocialSettings[bio=$bio, isPrivate=$isPrivate, allowDmFromAnyone=$allowDmFromAnyone]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'bio'] = this.bio;
      json[r'isPrivate'] = this.isPrivate;
      json[r'allowDmFromAnyone'] = this.allowDmFromAnyone;
    return json;
  }

  /// Returns a new [SocialSettings] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SocialSettings? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SocialSettings[$key]" is missing from JSON.');
        });
        assert(json[r'bio'] != null, 'Required key "SocialSettings[bio]" has a null value in JSON.');
        assert(json[r'isPrivate'] != null, 'Required key "SocialSettings[isPrivate]" has a null value in JSON.');
        assert(json[r'allowDmFromAnyone'] != null, 'Required key "SocialSettings[allowDmFromAnyone]" has a null value in JSON.');
        return true;
      }());

      return SocialSettings(
        bio: mapValueOfType<String>(json, r'bio')!,
        isPrivate: mapValueOfType<bool>(json, r'isPrivate')!,
        allowDmFromAnyone: mapValueOfType<bool>(json, r'allowDmFromAnyone')!,
      );
    }
    return null;
  }

  static List<SocialSettings> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SocialSettings>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SocialSettings.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SocialSettings> mapFromJson(dynamic json) {
    final map = <String, SocialSettings>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SocialSettings.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SocialSettings-objects as value to a dart map
  static Map<String, List<SocialSettings>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SocialSettings>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SocialSettings.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'bio',
    'isPrivate',
    'allowDmFromAnyone',
  };
}

