//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QuestionForReviewSource {
  /// Returns a new [QuestionForReviewSource] instance.
  QuestionForReviewSource({
    required this.citation,
    required this.url,
    required this.kind,
    required this.answerKeySource,
  });

  String citation;

  String? url;

  String kind;

  String? answerKeySource;

  @override
  bool operator ==(Object other) => identical(this, other) || other is QuestionForReviewSource &&
    other.citation == citation &&
    other.url == url &&
    other.kind == kind &&
    other.answerKeySource == answerKeySource;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (citation.hashCode) +
    (url == null ? 0 : url!.hashCode) +
    (kind.hashCode) +
    (answerKeySource == null ? 0 : answerKeySource!.hashCode);

  @override
  String toString() => 'QuestionForReviewSource[citation=$citation, url=$url, kind=$kind, answerKeySource=$answerKeySource]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'citation'] = this.citation;
    if (this.url != null) {
      json[r'url'] = this.url;
    } else {
      json[r'url'] = null;
    }
      json[r'kind'] = this.kind;
    if (this.answerKeySource != null) {
      json[r'answerKeySource'] = this.answerKeySource;
    } else {
      json[r'answerKeySource'] = null;
    }
    return json;
  }

  /// Returns a new [QuestionForReviewSource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static QuestionForReviewSource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "QuestionForReviewSource[$key]" is missing from JSON.');
        });
        assert(json[r'citation'] != null, 'Required key "QuestionForReviewSource[citation]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "QuestionForReviewSource[kind]" has a null value in JSON.');
        return true;
      }());

      return QuestionForReviewSource(
        citation: mapValueOfType<String>(json, r'citation')!,
        url: mapValueOfType<String>(json, r'url'),
        kind: mapValueOfType<String>(json, r'kind')!,
        answerKeySource: mapValueOfType<String>(json, r'answerKeySource'),
      );
    }
    return null;
  }

  static List<QuestionForReviewSource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionForReviewSource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionForReviewSource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, QuestionForReviewSource> mapFromJson(dynamic json) {
    final map = <String, QuestionForReviewSource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = QuestionForReviewSource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of QuestionForReviewSource-objects as value to a dart map
  static Map<String, List<QuestionForReviewSource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<QuestionForReviewSource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = QuestionForReviewSource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'citation',
    'url',
    'kind',
    'answerKeySource',
  };
}

