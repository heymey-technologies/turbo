//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QuestionForReview {
  /// Returns a new [QuestionForReview] instance.
  QuestionForReview({
    required this.id,
    required this.topicId,
    required this.topicLabel,
    required this.status,
    required this.difficulty,
    required this.language,
    required this.pyq,
    required this.version,
    required this.stem,
    required this.imageUrl,
    required this.imageAlt,
    this.options = const [],
    this.correctOptionIds = const [],
    required this.explanationMarkdown,
    required this.source_,
    required this.createdAt,
  });

  String id;

  String topicId;

  String? topicLabel;

  String status;

  int difficulty;

  String language;

  QuestionForReviewPyq pyq;

  int version;

  String stem;

  String? imageUrl;

  String? imageAlt;

  List<QuestionForReviewOptionsInner> options;

  List<String> correctOptionIds;

  String explanationMarkdown;

  QuestionForReviewSource source_;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is QuestionForReview &&
    other.id == id &&
    other.topicId == topicId &&
    other.topicLabel == topicLabel &&
    other.status == status &&
    other.difficulty == difficulty &&
    other.language == language &&
    other.pyq == pyq &&
    other.version == version &&
    other.stem == stem &&
    other.imageUrl == imageUrl &&
    other.imageAlt == imageAlt &&
    _deepEquality.equals(other.options, options) &&
    _deepEquality.equals(other.correctOptionIds, correctOptionIds) &&
    other.explanationMarkdown == explanationMarkdown &&
    other.source_ == source_ &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (topicId.hashCode) +
    (topicLabel == null ? 0 : topicLabel!.hashCode) +
    (status.hashCode) +
    (difficulty.hashCode) +
    (language.hashCode) +
    (pyq.hashCode) +
    (version.hashCode) +
    (stem.hashCode) +
    (imageUrl == null ? 0 : imageUrl!.hashCode) +
    (imageAlt == null ? 0 : imageAlt!.hashCode) +
    (options.hashCode) +
    (correctOptionIds.hashCode) +
    (explanationMarkdown.hashCode) +
    (source_.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'QuestionForReview[id=$id, topicId=$topicId, topicLabel=$topicLabel, status=$status, difficulty=$difficulty, language=$language, pyq=$pyq, version=$version, stem=$stem, imageUrl=$imageUrl, imageAlt=$imageAlt, options=$options, correctOptionIds=$correctOptionIds, explanationMarkdown=$explanationMarkdown, source_=$source_, createdAt=$createdAt]';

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
      json[r'difficulty'] = this.difficulty;
      json[r'language'] = this.language;
      json[r'pyq'] = this.pyq;
      json[r'version'] = this.version;
      json[r'stem'] = this.stem;
    if (this.imageUrl != null) {
      json[r'imageUrl'] = this.imageUrl;
    } else {
      json[r'imageUrl'] = null;
    }
    if (this.imageAlt != null) {
      json[r'imageAlt'] = this.imageAlt;
    } else {
      json[r'imageAlt'] = null;
    }
      json[r'options'] = this.options;
      json[r'correctOptionIds'] = this.correctOptionIds;
      json[r'explanationMarkdown'] = this.explanationMarkdown;
      json[r'source'] = this.source_;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [QuestionForReview] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static QuestionForReview? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "QuestionForReview[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "QuestionForReview[id]" has a null value in JSON.');
        assert(json[r'topicId'] != null, 'Required key "QuestionForReview[topicId]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "QuestionForReview[status]" has a null value in JSON.');
        assert(json[r'difficulty'] != null, 'Required key "QuestionForReview[difficulty]" has a null value in JSON.');
        assert(json[r'language'] != null, 'Required key "QuestionForReview[language]" has a null value in JSON.');
        assert(json[r'pyq'] != null, 'Required key "QuestionForReview[pyq]" has a null value in JSON.');
        assert(json[r'version'] != null, 'Required key "QuestionForReview[version]" has a null value in JSON.');
        assert(json[r'stem'] != null, 'Required key "QuestionForReview[stem]" has a null value in JSON.');
        assert(json[r'options'] != null, 'Required key "QuestionForReview[options]" has a null value in JSON.');
        assert(json[r'correctOptionIds'] != null, 'Required key "QuestionForReview[correctOptionIds]" has a null value in JSON.');
        assert(json[r'explanationMarkdown'] != null, 'Required key "QuestionForReview[explanationMarkdown]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "QuestionForReview[createdAt]" has a null value in JSON.');
        return true;
      }());

      return QuestionForReview(
        id: mapValueOfType<String>(json, r'id')!,
        topicId: mapValueOfType<String>(json, r'topicId')!,
        topicLabel: mapValueOfType<String>(json, r'topicLabel'),
        status: mapValueOfType<String>(json, r'status')!,
        difficulty: mapValueOfType<int>(json, r'difficulty')!,
        language: mapValueOfType<String>(json, r'language')!,
        pyq: QuestionForReviewPyq.fromJson(json[r'pyq'])!,
        version: mapValueOfType<int>(json, r'version')!,
        stem: mapValueOfType<String>(json, r'stem')!,
        imageUrl: mapValueOfType<String>(json, r'imageUrl'),
        imageAlt: mapValueOfType<String>(json, r'imageAlt'),
        options: QuestionForReviewOptionsInner.listFromJson(json[r'options']),
        correctOptionIds: json[r'correctOptionIds'] is Iterable
            ? (json[r'correctOptionIds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        explanationMarkdown: mapValueOfType<String>(json, r'explanationMarkdown')!,
        source_: QuestionForReviewSource.fromJson(json[r'source'])!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<QuestionForReview> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionForReview>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionForReview.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, QuestionForReview> mapFromJson(dynamic json) {
    final map = <String, QuestionForReview>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = QuestionForReview.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of QuestionForReview-objects as value to a dart map
  static Map<String, List<QuestionForReview>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<QuestionForReview>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = QuestionForReview.listFromJson(entry.value, growable: growable,);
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
    'difficulty',
    'language',
    'pyq',
    'version',
    'stem',
    'imageUrl',
    'imageAlt',
    'options',
    'correctOptionIds',
    'explanationMarkdown',
    'source',
    'createdAt',
  };
}

