//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashReview {
  /// Returns a new [FlameDashReview] instance.
  FlameDashReview({
    required this.gate,
    required this.prompt,
    required this.chosenLane,
    required this.correct,
    required this.correctText,
    required this.explanationMarkdown,
  });

  int gate;

  String prompt;

  String? chosenLane;

  bool correct;

  String correctText;

  String explanationMarkdown;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashReview &&
    other.gate == gate &&
    other.prompt == prompt &&
    other.chosenLane == chosenLane &&
    other.correct == correct &&
    other.correctText == correctText &&
    other.explanationMarkdown == explanationMarkdown;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (gate.hashCode) +
    (prompt.hashCode) +
    (chosenLane == null ? 0 : chosenLane!.hashCode) +
    (correct.hashCode) +
    (correctText.hashCode) +
    (explanationMarkdown.hashCode);

  @override
  String toString() => 'FlameDashReview[gate=$gate, prompt=$prompt, chosenLane=$chosenLane, correct=$correct, correctText=$correctText, explanationMarkdown=$explanationMarkdown]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'gate'] = this.gate;
      json[r'prompt'] = this.prompt;
    if (this.chosenLane != null) {
      json[r'chosenLane'] = this.chosenLane;
    } else {
      json[r'chosenLane'] = null;
    }
      json[r'correct'] = this.correct;
      json[r'correctText'] = this.correctText;
      json[r'explanationMarkdown'] = this.explanationMarkdown;
    return json;
  }

  /// Returns a new [FlameDashReview] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashReview? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashReview[$key]" is missing from JSON.');
        });
        assert(json[r'gate'] != null, 'Required key "FlameDashReview[gate]" has a null value in JSON.');
        assert(json[r'prompt'] != null, 'Required key "FlameDashReview[prompt]" has a null value in JSON.');
        assert(json[r'correct'] != null, 'Required key "FlameDashReview[correct]" has a null value in JSON.');
        assert(json[r'correctText'] != null, 'Required key "FlameDashReview[correctText]" has a null value in JSON.');
        assert(json[r'explanationMarkdown'] != null, 'Required key "FlameDashReview[explanationMarkdown]" has a null value in JSON.');
        return true;
      }());

      return FlameDashReview(
        gate: mapValueOfType<int>(json, r'gate')!,
        prompt: mapValueOfType<String>(json, r'prompt')!,
        chosenLane: mapValueOfType<String>(json, r'chosenLane'),
        correct: mapValueOfType<bool>(json, r'correct')!,
        correctText: mapValueOfType<String>(json, r'correctText')!,
        explanationMarkdown: mapValueOfType<String>(json, r'explanationMarkdown')!,
      );
    }
    return null;
  }

  static List<FlameDashReview> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashReview>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashReview.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashReview> mapFromJson(dynamic json) {
    final map = <String, FlameDashReview>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashReview.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashReview-objects as value to a dart map
  static Map<String, List<FlameDashReview>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashReview>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashReview.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'gate',
    'prompt',
    'chosenLane',
    'correct',
    'correctText',
    'explanationMarkdown',
  };
}

