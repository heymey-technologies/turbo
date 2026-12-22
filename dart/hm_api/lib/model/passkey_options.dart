//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PasskeyOptions {
  /// Returns a new [PasskeyOptions] instance.
  PasskeyOptions({
    required this.ceremonyId,
    this.options = const {},
  });

  String ceremonyId;

  Map<String, Object> options;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PasskeyOptions &&
    other.ceremonyId == ceremonyId &&
    _deepEquality.equals(other.options, options);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ceremonyId.hashCode) +
    (options.hashCode);

  @override
  String toString() => 'PasskeyOptions[ceremonyId=$ceremonyId, options=$options]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ceremonyId'] = this.ceremonyId;
      json[r'options'] = this.options;
    return json;
  }

  /// Returns a new [PasskeyOptions] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PasskeyOptions? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PasskeyOptions[$key]" is missing from JSON.');
        });
        assert(json[r'ceremonyId'] != null, 'Required key "PasskeyOptions[ceremonyId]" has a null value in JSON.');
        assert(json[r'options'] != null, 'Required key "PasskeyOptions[options]" has a null value in JSON.');
        return true;
      }());

      return PasskeyOptions(
        ceremonyId: mapValueOfType<String>(json, r'ceremonyId')!,
        options: mapCastOfType<String, Object>(json, r'options')!,
      );
    }
    return null;
  }

  static List<PasskeyOptions> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PasskeyOptions>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PasskeyOptions.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PasskeyOptions> mapFromJson(dynamic json) {
    final map = <String, PasskeyOptions>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PasskeyOptions.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PasskeyOptions-objects as value to a dart map
  static Map<String, List<PasskeyOptions>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PasskeyOptions>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PasskeyOptions.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ceremonyId',
    'options',
  };
}

