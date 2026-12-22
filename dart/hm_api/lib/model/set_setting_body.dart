//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SetSettingBody {
  /// Returns a new [SetSettingBody] instance.
  SetSettingBody({
    required this.key,
    this.value,
  });

  String key;

  Object? value;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetSettingBody &&
    other.key == key &&
    other.value == value;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (value == null ? 0 : value!.hashCode);

  @override
  String toString() => 'SetSettingBody[key=$key, value=$value]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
    if (this.value != null) {
      json[r'value'] = this.value;
    } else {
      json[r'value'] = null;
    }
    return json;
  }

  /// Returns a new [SetSettingBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetSettingBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SetSettingBody[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "SetSettingBody[key]" has a null value in JSON.');
        return true;
      }());

      return SetSettingBody(
        key: mapValueOfType<String>(json, r'key')!,
        value: mapValueOfType<Object>(json, r'value'),
      );
    }
    return null;
  }

  static List<SetSettingBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetSettingBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetSettingBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetSettingBody> mapFromJson(dynamic json) {
    final map = <String, SetSettingBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetSettingBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetSettingBody-objects as value to a dart map
  static Map<String, List<SetSettingBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetSettingBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetSettingBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
  };
}

