//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SubmitExpoChallengeBody {
  /// Returns a new [SubmitExpoChallengeBody] instance.
  SubmitExpoChallengeBody({
    this.answers = const [],
    this.leftApp,
    this.screenCaptures,
  });

  List<SubmitExpoChallengeBodyAnswersInner> answers;

  /// Minimum value: 0
  /// Maximum value: 100
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? leftApp;

  /// Minimum value: 0
  /// Maximum value: 100
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? screenCaptures;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SubmitExpoChallengeBody &&
    _deepEquality.equals(other.answers, answers) &&
    other.leftApp == leftApp &&
    other.screenCaptures == screenCaptures;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (answers.hashCode) +
    (leftApp == null ? 0 : leftApp!.hashCode) +
    (screenCaptures == null ? 0 : screenCaptures!.hashCode);

  @override
  String toString() => 'SubmitExpoChallengeBody[answers=$answers, leftApp=$leftApp, screenCaptures=$screenCaptures]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'answers'] = this.answers;
    if (this.leftApp != null) {
      json[r'leftApp'] = this.leftApp;
    } else {
      json[r'leftApp'] = null;
    }
    if (this.screenCaptures != null) {
      json[r'screenCaptures'] = this.screenCaptures;
    } else {
      json[r'screenCaptures'] = null;
    }
    return json;
  }

  /// Returns a new [SubmitExpoChallengeBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SubmitExpoChallengeBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SubmitExpoChallengeBody[$key]" is missing from JSON.');
        });
        assert(json[r'answers'] != null, 'Required key "SubmitExpoChallengeBody[answers]" has a null value in JSON.');
        return true;
      }());

      return SubmitExpoChallengeBody(
        answers: SubmitExpoChallengeBodyAnswersInner.listFromJson(json[r'answers']),
        leftApp: mapValueOfType<int>(json, r'leftApp'),
        screenCaptures: mapValueOfType<int>(json, r'screenCaptures'),
      );
    }
    return null;
  }

  static List<SubmitExpoChallengeBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SubmitExpoChallengeBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SubmitExpoChallengeBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SubmitExpoChallengeBody> mapFromJson(dynamic json) {
    final map = <String, SubmitExpoChallengeBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SubmitExpoChallengeBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SubmitExpoChallengeBody-objects as value to a dart map
  static Map<String, List<SubmitExpoChallengeBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SubmitExpoChallengeBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SubmitExpoChallengeBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'answers',
  };
}

