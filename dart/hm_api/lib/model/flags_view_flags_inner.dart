//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlagsViewFlagsInner {
  /// Returns a new [FlagsViewFlagsInner] instance.
  FlagsViewFlagsInner({
    required this.key,
    required this.description,
    required this.effect,
    required this.group,
    required this.enabled,
    required this.default_,
    required this.locked,
    required this.enforced,
    required this.updatedBy,
    required this.updatedAt,
  });

  String key;

  String description;

  String effect;

  String group;

  bool enabled;

  bool default_;

  bool locked;

  bool enforced;

  String? updatedBy;

  DateTime? updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlagsViewFlagsInner &&
    other.key == key &&
    other.description == description &&
    other.effect == effect &&
    other.group == group &&
    other.enabled == enabled &&
    other.default_ == default_ &&
    other.locked == locked &&
    other.enforced == enforced &&
    other.updatedBy == updatedBy &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (description.hashCode) +
    (effect.hashCode) +
    (group.hashCode) +
    (enabled.hashCode) +
    (default_.hashCode) +
    (locked.hashCode) +
    (enforced.hashCode) +
    (updatedBy == null ? 0 : updatedBy!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'FlagsViewFlagsInner[key=$key, description=$description, effect=$effect, group=$group, enabled=$enabled, default_=$default_, locked=$locked, enforced=$enforced, updatedBy=$updatedBy, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'description'] = this.description;
      json[r'effect'] = this.effect;
      json[r'group'] = this.group;
      json[r'enabled'] = this.enabled;
      json[r'default'] = this.default_;
      json[r'locked'] = this.locked;
      json[r'enforced'] = this.enforced;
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

  /// Returns a new [FlagsViewFlagsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlagsViewFlagsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlagsViewFlagsInner[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "FlagsViewFlagsInner[key]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "FlagsViewFlagsInner[description]" has a null value in JSON.');
        assert(json[r'effect'] != null, 'Required key "FlagsViewFlagsInner[effect]" has a null value in JSON.');
        assert(json[r'group'] != null, 'Required key "FlagsViewFlagsInner[group]" has a null value in JSON.');
        assert(json[r'enabled'] != null, 'Required key "FlagsViewFlagsInner[enabled]" has a null value in JSON.');
        assert(json[r'default'] != null, 'Required key "FlagsViewFlagsInner[default]" has a null value in JSON.');
        assert(json[r'locked'] != null, 'Required key "FlagsViewFlagsInner[locked]" has a null value in JSON.');
        assert(json[r'enforced'] != null, 'Required key "FlagsViewFlagsInner[enforced]" has a null value in JSON.');
        return true;
      }());

      return FlagsViewFlagsInner(
        key: mapValueOfType<String>(json, r'key')!,
        description: mapValueOfType<String>(json, r'description')!,
        effect: mapValueOfType<String>(json, r'effect')!,
        group: mapValueOfType<String>(json, r'group')!,
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        default_: mapValueOfType<bool>(json, r'default')!,
        locked: mapValueOfType<bool>(json, r'locked')!,
        enforced: mapValueOfType<bool>(json, r'enforced')!,
        updatedBy: mapValueOfType<String>(json, r'updatedBy'),
        updatedAt: mapDateTime(json, r'updatedAt', r''),
      );
    }
    return null;
  }

  static List<FlagsViewFlagsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlagsViewFlagsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlagsViewFlagsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlagsViewFlagsInner> mapFromJson(dynamic json) {
    final map = <String, FlagsViewFlagsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlagsViewFlagsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlagsViewFlagsInner-objects as value to a dart map
  static Map<String, List<FlagsViewFlagsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlagsViewFlagsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlagsViewFlagsInner.listFromJson(entry.value, growable: growable,);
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
    'enabled',
    'default',
    'locked',
    'enforced',
    'updatedBy',
    'updatedAt',
  };
}

