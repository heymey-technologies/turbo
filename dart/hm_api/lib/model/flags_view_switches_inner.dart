//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlagsViewSwitchesInner {
  /// Returns a new [FlagsViewSwitchesInner] instance.
  FlagsViewSwitchesInner({
    required this.key,
    required this.description,
    required this.effect,
    required this.group,
    required this.on_,
    required this.enforced,
    required this.reason,
    required this.updatedBy,
    required this.updatedAt,
  });

  String key;

  String description;

  String effect;

  String group;

  bool on_;

  bool enforced;

  String? reason;

  String? updatedBy;

  DateTime? updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlagsViewSwitchesInner &&
    other.key == key &&
    other.description == description &&
    other.effect == effect &&
    other.group == group &&
    other.on_ == on_ &&
    other.enforced == enforced &&
    other.reason == reason &&
    other.updatedBy == updatedBy &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (description.hashCode) +
    (effect.hashCode) +
    (group.hashCode) +
    (on_.hashCode) +
    (enforced.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (updatedBy == null ? 0 : updatedBy!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'FlagsViewSwitchesInner[key=$key, description=$description, effect=$effect, group=$group, on_=$on_, enforced=$enforced, reason=$reason, updatedBy=$updatedBy, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'description'] = this.description;
      json[r'effect'] = this.effect;
      json[r'group'] = this.group;
      json[r'on'] = this.on_;
      json[r'enforced'] = this.enforced;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
    if (this.updatedBy != null) {
      json[r'updatedBy'] = this.updatedBy;
    } else {
      json[r'updatedBy'] = null;
    }
    if (this.updatedAt != null) {
      json[r'updatedAt'] = this.updatedAt!.toUtc().toIso8601String();
    } else {
      json[r'updatedAt'] = null;
    }
    return json;
  }

  /// Returns a new [FlagsViewSwitchesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlagsViewSwitchesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlagsViewSwitchesInner[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "FlagsViewSwitchesInner[key]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "FlagsViewSwitchesInner[description]" has a null value in JSON.');
        assert(json[r'effect'] != null, 'Required key "FlagsViewSwitchesInner[effect]" has a null value in JSON.');
        assert(json[r'group'] != null, 'Required key "FlagsViewSwitchesInner[group]" has a null value in JSON.');
        assert(json[r'on'] != null, 'Required key "FlagsViewSwitchesInner[on]" has a null value in JSON.');
        assert(json[r'enforced'] != null, 'Required key "FlagsViewSwitchesInner[enforced]" has a null value in JSON.');
        return true;
      }());

      return FlagsViewSwitchesInner(
        key: mapValueOfType<String>(json, r'key')!,
        description: mapValueOfType<String>(json, r'description')!,
        effect: mapValueOfType<String>(json, r'effect')!,
        group: mapValueOfType<String>(json, r'group')!,
        on_: mapValueOfType<bool>(json, r'on')!,
        enforced: mapValueOfType<bool>(json, r'enforced')!,
        reason: mapValueOfType<String>(json, r'reason'),
        updatedBy: mapValueOfType<String>(json, r'updatedBy'),
        updatedAt: mapDateTime(json, r'updatedAt', r''),
      );
    }
    return null;
  }

  static List<FlagsViewSwitchesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlagsViewSwitchesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlagsViewSwitchesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlagsViewSwitchesInner> mapFromJson(dynamic json) {
    final map = <String, FlagsViewSwitchesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlagsViewSwitchesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlagsViewSwitchesInner-objects as value to a dart map
  static Map<String, List<FlagsViewSwitchesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlagsViewSwitchesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlagsViewSwitchesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'description',
    'effect',
    'group',
    'on',
    'enforced',
    'reason',
    'updatedBy',
    'updatedAt',
  };
}

