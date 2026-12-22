//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class LessonDraft {
  /// Returns a new [LessonDraft] instance.
  LessonDraft({
    required this.topicId,
    required this.title,
    required this.bodyMarkdown,
    required this.sourceCitation,
    this.sourceUrl,
  });

  String topicId;

  String title;

  String bodyMarkdown;

  String sourceCitation;

  String? sourceUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is LessonDraft &&
    other.topicId == topicId &&
    other.title == title &&
    other.bodyMarkdown == bodyMarkdown &&
    other.sourceCitation == sourceCitation &&
    other.sourceUrl == sourceUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (topicId.hashCode) +
    (title.hashCode) +
    (bodyMarkdown.hashCode) +
    (sourceCitation.hashCode) +
    (sourceUrl == null ? 0 : sourceUrl!.hashCode);

  @override
  String toString() => 'LessonDraft[topicId=$topicId, title=$title, bodyMarkdown=$bodyMarkdown, sourceCitation=$sourceCitation, sourceUrl=$sourceUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'topicId'] = this.topicId;
      json[r'title'] = this.title;
      json[r'bodyMarkdown'] = this.bodyMarkdown;
      json[r'sourceCitation'] = this.sourceCitation;
    if (this.sourceUrl != null) {
      json[r'sourceUrl'] = this.sourceUrl;
    } else {
      json[r'sourceUrl'] = null;
    }
    return json;
  }

  /// Returns a new [LessonDraft] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static LessonDraft? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "LessonDraft[$key]" is missing from JSON.');
        });
        assert(json[r'topicId'] != null, 'Required key "LessonDraft[topicId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "LessonDraft[title]" has a null value in JSON.');
        assert(json[r'bodyMarkdown'] != null, 'Required key "LessonDraft[bodyMarkdown]" has a null value in JSON.');
        assert(json[r'sourceCitation'] != null, 'Required key "LessonDraft[sourceCitation]" has a null value in JSON.');
        return true;
      }());

      return LessonDraft(
        topicId: mapValueOfType<String>(json, r'topicId')!,
        title: mapValueOfType<String>(json, r'title')!,
        bodyMarkdown: mapValueOfType<String>(json, r'bodyMarkdown')!,
        sourceCitation: mapValueOfType<String>(json, r'sourceCitation')!,
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl'),
      );
    }
    return null;
  }

  static List<LessonDraft> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <LessonDraft>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = LessonDraft.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, LessonDraft> mapFromJson(dynamic json) {
    final map = <String, LessonDraft>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = LessonDraft.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of LessonDraft-objects as value to a dart map
  static Map<String, List<LessonDraft>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<LessonDraft>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = LessonDraft.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'topicId',
    'title',
    'bodyMarkdown',
    'sourceCitation',
  };
}

