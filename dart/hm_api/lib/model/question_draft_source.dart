//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QuestionDraftSource {
  /// Returns a new [QuestionDraftSource] instance.
  QuestionDraftSource({
    required this.citation,
    this.url,
    required this.kind,
    this.answerKeySource,
  });

  String citation;

  String? url;

  StudioSourceKind kind;

  String? answerKeySource;

  @override
  bool operator ==(Object other) => identical(this, other) || other is QuestionDraftSource &&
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
  String toString() => 'QuestionDraftSource[citation=$citation, url=$url, kind=$kind, answerKeySource=$answerKeySource]';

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

  /// Returns a new [QuestionDraftSource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static QuestionDraftSource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "QuestionDraftSource[$key]" is missing from JSON.');
        });
        assert(json[r'citation'] != null, 'Required key "QuestionDraftSource[citation]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "QuestionDraftSource[kind]" has a null value in JSON.');
        return true;
      }());

      return QuestionDraftSource(
        citation: mapValueOfType<String>(json, r'citation')!,
        url: mapValueOfType<String>(json, r'url'),
        kind: StudioSourceKind.fromJson(json[r'kind'])!,
        answerKeySource: mapValueOfType<String>(json, r'answerKeySource'),
      );
    }
    return null;
  }

  static List<QuestionDraftSource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionDraftSource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionDraftSource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, QuestionDraftSource> mapFromJson(dynamic json) {
    final map = <String, QuestionDraftSource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = QuestionDraftSource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of QuestionDraftSource-objects as value to a dart map
  static Map<String, List<QuestionDraftSource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<QuestionDraftSource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = QuestionDraftSource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'citation',
    'kind',
  };
}

