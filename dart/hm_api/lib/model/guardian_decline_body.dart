//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianDeclineBody {
  /// Returns a new [GuardianDeclineBody] instance.
  GuardianDeclineBody({
    required this.code,
  });

  String code;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianDeclineBody &&
    other.code == code;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode);

  @override
  String toString() => 'GuardianDeclineBody[code=$code]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
    return json;
  }

  /// Returns a new [GuardianDeclineBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianDeclineBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianDeclineBody[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "GuardianDeclineBody[code]" has a null value in JSON.');
        return true;
      }());

      return GuardianDeclineBody(
        code: mapValueOfType<String>(json, r'code')!,
      );
    }
    return null;
  }

  static List<GuardianDeclineBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianDeclineBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianDeclineBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianDeclineBody> mapFromJson(dynamic json) {
    final map = <String, GuardianDeclineBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianDeclineBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianDeclineBody-objects as value to a dart map
  static Map<String, List<GuardianDeclineBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianDeclineBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianDeclineBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
  };
}

