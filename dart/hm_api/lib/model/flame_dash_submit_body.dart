//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashSubmitBody {
  /// Returns a new [FlameDashSubmitBody] instance.
  FlameDashSubmitBody({
    required this.examCode,
    required this.digest,
    this.choices = const [],
  });

  String examCode;

  String digest;

  List<FlameDashSubmitBodyChoicesInner> choices;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashSubmitBody &&
    other.examCode == examCode &&
    other.digest == digest &&
    _deepEquality.equals(other.choices, choices);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (digest.hashCode) +
    (choices.hashCode);

  @override
  String toString() => 'FlameDashSubmitBody[examCode=$examCode, digest=$digest, choices=$choices]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'digest'] = this.digest;
      json[r'choices'] = this.choices;
    return json;
  }

  /// Returns a new [FlameDashSubmitBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashSubmitBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashSubmitBody[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "FlameDashSubmitBody[examCode]" has a null value in JSON.');
        assert(json[r'digest'] != null, 'Required key "FlameDashSubmitBody[digest]" has a null value in JSON.');
        assert(json[r'choices'] != null, 'Required key "FlameDashSubmitBody[choices]" has a null value in JSON.');
        return true;
      }());

      return FlameDashSubmitBody(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        digest: mapValueOfType<String>(json, r'digest')!,
        choices: FlameDashSubmitBodyChoicesInner.listFromJson(json[r'choices']),
      );
    }
    return null;
  }

  static List<FlameDashSubmitBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashSubmitBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashSubmitBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashSubmitBody> mapFromJson(dynamic json) {
    final map = <String, FlameDashSubmitBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashSubmitBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashSubmitBody-objects as value to a dart map
  static Map<String, List<FlameDashSubmitBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashSubmitBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashSubmitBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'digest',
    'choices',
  };
}

