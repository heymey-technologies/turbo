//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ExpoChallenge {
  /// Returns a new [ExpoChallenge] instance.
  ExpoChallenge({
    required this.challengeId,
    this.questions = const [],
    required this.secondsPerQuestion,
    this.examCode,
    this.title,
    this.venueTag,
    this.blockScreenshots,
    this.maxLeaves,
    this.timeLimitSeconds,
  });

  String challengeId;

  List<ExpoChallengeQuestionsInner> questions;

  int secondsPerQuestion;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? examCode;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? title;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? venueTag;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? blockScreenshots;

  /// Minimum value: 0
  /// Maximum value: 10
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? maxLeaves;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? timeLimitSeconds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ExpoChallenge &&
    other.challengeId == challengeId &&
    _deepEquality.equals(other.questions, questions) &&
    other.secondsPerQuestion == secondsPerQuestion &&
    other.examCode == examCode &&
    other.title == title &&
    other.venueTag == venueTag &&
    other.blockScreenshots == blockScreenshots &&
    other.maxLeaves == maxLeaves &&
    other.timeLimitSeconds == timeLimitSeconds;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (challengeId.hashCode) +
    (questions.hashCode) +
    (secondsPerQuestion.hashCode) +
    (examCode == null ? 0 : examCode!.hashCode) +
    (title == null ? 0 : title!.hashCode) +
    (venueTag == null ? 0 : venueTag!.hashCode) +
    (blockScreenshots == null ? 0 : blockScreenshots!.hashCode) +
    (maxLeaves == null ? 0 : maxLeaves!.hashCode) +
    (timeLimitSeconds == null ? 0 : timeLimitSeconds!.hashCode);

  @override
  String toString() => 'ExpoChallenge[challengeId=$challengeId, questions=$questions, secondsPerQuestion=$secondsPerQuestion, examCode=$examCode, title=$title, venueTag=$venueTag, blockScreenshots=$blockScreenshots, maxLeaves=$maxLeaves, timeLimitSeconds=$timeLimitSeconds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'challengeId'] = this.challengeId;
      json[r'questions'] = this.questions;
      json[r'secondsPerQuestion'] = this.secondsPerQuestion;
    if (this.examCode != null) {
      json[r'examCode'] = this.examCode;
    } else {
      json[r'examCode'] = null;
    }
    if (this.title != null) {
      json[r'title'] = this.title;
    } else {
      json[r'title'] = null;
    }
    if (this.venueTag != null) {
      json[r'venueTag'] = this.venueTag;
    } else {
      json[r'venueTag'] = null;
    }
    if (this.blockScreenshots != null) {
      json[r'blockScreenshots'] = this.blockScreenshots;
    } else {
      json[r'blockScreenshots'] = null;
    }
    if (this.maxLeaves != null) {
      json[r'maxLeaves'] = this.maxLeaves;
    } else {
      json[r'maxLeaves'] = null;
    }
    if (this.timeLimitSeconds != null) {
      json[r'timeLimitSeconds'] = this.timeLimitSeconds;
    } else {
      json[r'timeLimitSeconds'] = null;
    }
    return json;
  }

  /// Returns a new [ExpoChallenge] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ExpoChallenge? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ExpoChallenge[$key]" is missing from JSON.');
        });
        assert(json[r'challengeId'] != null, 'Required key "ExpoChallenge[challengeId]" has a null value in JSON.');
        assert(json[r'questions'] != null, 'Required key "ExpoChallenge[questions]" has a null value in JSON.');
        assert(json[r'secondsPerQuestion'] != null, 'Required key "ExpoChallenge[secondsPerQuestion]" has a null value in JSON.');
        return true;
      }());

      return ExpoChallenge(
        challengeId: mapValueOfType<String>(json, r'challengeId')!,
        questions: ExpoChallengeQuestionsInner.listFromJson(json[r'questions']),
        secondsPerQuestion: mapValueOfType<int>(json, r'secondsPerQuestion')!,
        examCode: mapValueOfType<String>(json, r'examCode'),
        title: mapValueOfType<String>(json, r'title'),
        venueTag: mapValueOfType<String>(json, r'venueTag'),
        blockScreenshots: mapValueOfType<bool>(json, r'blockScreenshots'),
        maxLeaves: mapValueOfType<int>(json, r'maxLeaves'),
        timeLimitSeconds: mapValueOfType<int>(json, r'timeLimitSeconds'),
      );
    }
    return null;
  }

  static List<ExpoChallenge> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoChallenge>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoChallenge.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ExpoChallenge> mapFromJson(dynamic json) {
    final map = <String, ExpoChallenge>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ExpoChallenge.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ExpoChallenge-objects as value to a dart map
  static Map<String, List<ExpoChallenge>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ExpoChallenge>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ExpoChallenge.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'challengeId',
    'questions',
    'secondsPerQuestion',
  };
}

