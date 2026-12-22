//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JoinInstituteBody {
  /// Returns a new [JoinInstituteBody] instance.
  JoinInstituteBody({
    required this.code,
    required this.consent,
    required this.noticeVersion,
  });

  String code;

  bool consent;

  String noticeVersion;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JoinInstituteBody &&
    other.code == code &&
    other.consent == consent &&
    other.noticeVersion == noticeVersion;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (consent.hashCode) +
    (noticeVersion.hashCode);

  @override
  String toString() => 'JoinInstituteBody[code=$code, consent=$consent, noticeVersion=$noticeVersion]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'consent'] = this.consent;
      json[r'noticeVersion'] = this.noticeVersion;
    return json;
  }

  /// Returns a new [JoinInstituteBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JoinInstituteBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "JoinInstituteBody[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "JoinInstituteBody[code]" has a null value in JSON.');
        assert(json[r'consent'] != null, 'Required key "JoinInstituteBody[consent]" has a null value in JSON.');
        assert(json[r'noticeVersion'] != null, 'Required key "JoinInstituteBody[noticeVersion]" has a null value in JSON.');
        return true;
      }());

      return JoinInstituteBody(
        code: mapValueOfType<String>(json, r'code')!,
        consent: mapValueOfType<bool>(json, r'consent')!,
        noticeVersion: mapValueOfType<String>(json, r'noticeVersion')!,
      );
    }
    return null;
  }

  static List<JoinInstituteBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JoinInstituteBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JoinInstituteBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JoinInstituteBody> mapFromJson(dynamic json) {
    final map = <String, JoinInstituteBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JoinInstituteBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JoinInstituteBody-objects as value to a dart map
  static Map<String, List<JoinInstituteBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JoinInstituteBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JoinInstituteBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'consent',
    'noticeVersion',
  };
}

