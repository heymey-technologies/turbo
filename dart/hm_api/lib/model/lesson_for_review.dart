//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class LessonForReview {
  /// Returns a new [LessonForReview] instance.
  LessonForReview({
    required this.id,
    required this.topicId,
    required this.topicLabel,
    required this.status,
    required this.version,
    required this.title,
    required this.bodyMarkdown,
    required this.readingMinutes,
    required this.sourceCitation,
    required this.sourceUrl,
    required this.createdAt,
  });

  String id;

  String topicId;

  String? topicLabel;

  String status;

  int version;

  String title;

  String bodyMarkdown;

  int readingMinutes;

  String sourceCitation;

  String? sourceUrl;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is LessonForReview &&
    other.id == id &&
    other.topicId == topicId &&
    other.topicLabel == topicLabel &&
    other.status == status &&
    other.version == version &&
    other.title == title &&
    other.bodyMarkdown == bodyMarkdown &&
    other.readingMinutes == readingMinutes &&
    other.sourceCitation == sourceCitation &&
    other.sourceUrl == sourceUrl &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (topicId.hashCode) +
    (topicLabel == null ? 0 : topicLabel!.hashCode) +
    (status.hashCode) +
    (version.hashCode) +
    (title.hashCode) +
    (bodyMarkdown.hashCode) +
    (readingMinutes.hashCode) +
    (sourceCitation.hashCode) +
    (sourceUrl == null ? 0 : sourceUrl!.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'LessonForReview[id=$id, topicId=$topicId, topicLabel=$topicLabel, status=$status, version=$version, title=$title, bodyMarkdown=$bodyMarkdown, readingMinutes=$readingMinutes, sourceCitation=$sourceCitation, sourceUrl=$sourceUrl, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'topicId'] = this.topicId;
    if (this.topicLabel != null) {
      json[r'topicLabel'] = this.topicLabel;
    } else {
      json[r'topicLabel'] = null;
    }
      json[r'status'] = this.status;
      json[r'version'] = this.version;
      json[r'title'] = this.title;
      json[r'bodyMarkdown'] = this.bodyMarkdown;
      json[r'readingMinutes'] = this.readingMinutes;
      json[r'sourceCitation'] = this.sourceCitation;
    if (this.sourceUrl != null) {
      json[r'sourceUrl'] = this.sourceUrl;
    } else {
      json[r'sourceUrl'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [LessonForReview] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static LessonForReview? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "LessonForReview[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "LessonForReview[id]" has a null value in JSON.');
        assert(json[r'topicId'] != null, 'Required key "LessonForReview[topicId]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "LessonForReview[status]" has a null value in JSON.');
        assert(json[r'version'] != null, 'Required key "LessonForReview[version]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "LessonForReview[title]" has a null value in JSON.');
        assert(json[r'bodyMarkdown'] != null, 'Required key "LessonForReview[bodyMarkdown]" has a null value in JSON.');
        assert(json[r'readingMinutes'] != null, 'Required key "LessonForReview[readingMinutes]" has a null value in JSON.');
        assert(json[r'sourceCitation'] != null, 'Required key "LessonForReview[sourceCitation]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "LessonForReview[createdAt]" has a null value in JSON.');
        return true;
      }());

      return LessonForReview(
        id: mapValueOfType<String>(json, r'id')!,
        topicId: mapValueOfType<String>(json, r'topicId')!,
        topicLabel: mapValueOfType<String>(json, r'topicLabel'),
        status: mapValueOfType<String>(json, r'status')!,
        version: mapValueOfType<int>(json, r'version')!,
        title: mapValueOfType<String>(json, r'title')!,
        bodyMarkdown: mapValueOfType<String>(json, r'bodyMarkdown')!,
        readingMinutes: mapValueOfType<int>(json, r'readingMinutes')!,
        sourceCitation: mapValueOfType<String>(json, r'sourceCitation')!,
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl'),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<LessonForReview> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <LessonForReview>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = LessonForReview.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, LessonForReview> mapFromJson(dynamic json) {
    final map = <String, LessonForReview>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = LessonForReview.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of LessonForReview-objects as value to a dart map
  static Map<String, List<LessonForReview>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<LessonForReview>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = LessonForReview.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'topicId',
    'topicLabel',
    'status',
    'version',
    'title',
    'bodyMarkdown',
    'readingMinutes',
    'sourceCitation',
    'sourceUrl',
    'createdAt',
  };
}

