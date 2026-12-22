//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashStartBody {
  /// Returns a new [FlameDashStartBody] instance.
  FlameDashStartBody({
    required this.examCode,
    this.practice,
  });

  String examCode;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? practice;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashStartBody &&
    other.examCode == examCode &&
    other.practice == practice;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (practice == null ? 0 : practice!.hashCode);

  @override
  String toString() => 'FlameDashStartBody[examCode=$examCode, practice=$practice]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
    if (this.practice != null) {
      json[r'practice'] = this.practice;
    } else {
      json[r'practice'] = null;
    }
    return json;
  }

  /// Returns a new [FlameDashStartBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashStartBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashStartBody[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "FlameDashStartBody[examCode]" has a null value in JSON.');
        return true;
      }());

      return FlameDashStartBody(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        practice: mapValueOfType<bool>(json, r'practice'),
      );
    }
    return null;
  }

  static List<FlameDashStartBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashStartBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashStartBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashStartBody> mapFromJson(dynamic json) {
    final map = <String, FlameDashStartBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashStartBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashStartBody-objects as value to a dart map
  static Map<String, List<FlameDashStartBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashStartBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashStartBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
  };
}

