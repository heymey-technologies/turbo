//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianApproveBody {
  /// Returns a new [GuardianApproveBody] instance.
  GuardianApproveBody({
    required this.code,
    required this.noticeVersion,
    required this.confirmAdultGuardian,
  });

  String code;

  String noticeVersion;

  bool confirmAdultGuardian;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianApproveBody &&
    other.code == code &&
    other.noticeVersion == noticeVersion &&
    other.confirmAdultGuardian == confirmAdultGuardian;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (noticeVersion.hashCode) +
    (confirmAdultGuardian.hashCode);

  @override
  String toString() => 'GuardianApproveBody[code=$code, noticeVersion=$noticeVersion, confirmAdultGuardian=$confirmAdultGuardian]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'noticeVersion'] = this.noticeVersion;
      json[r'confirmAdultGuardian'] = this.confirmAdultGuardian;
    return json;
  }

  /// Returns a new [GuardianApproveBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianApproveBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianApproveBody[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "GuardianApproveBody[code]" has a null value in JSON.');
        assert(json[r'noticeVersion'] != null, 'Required key "GuardianApproveBody[noticeVersion]" has a null value in JSON.');
        assert(json[r'confirmAdultGuardian'] != null, 'Required key "GuardianApproveBody[confirmAdultGuardian]" has a null value in JSON.');
        return true;
      }());

      return GuardianApproveBody(
        code: mapValueOfType<String>(json, r'code')!,
        noticeVersion: mapValueOfType<String>(json, r'noticeVersion')!,
        confirmAdultGuardian: mapValueOfType<bool>(json, r'confirmAdultGuardian')!,
      );
    }
    return null;
  }

  static List<GuardianApproveBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianApproveBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianApproveBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianApproveBody> mapFromJson(dynamic json) {
    final map = <String, GuardianApproveBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianApproveBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianApproveBody-objects as value to a dart map
  static Map<String, List<GuardianApproveBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianApproveBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianApproveBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'noticeVersion',
    'confirmAdultGuardian',
  };
}

