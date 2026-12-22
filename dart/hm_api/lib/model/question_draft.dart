//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QuestionDraft {
  /// Returns a new [QuestionDraft] instance.
  QuestionDraft({
    required this.topicId,
    required this.stem,
    this.imageUrl,
    this.imageAlt,
    this.options = const [],
    this.correctOptionIds = const [],
    required this.explanationMarkdown,
    required this.difficulty,
    required this.language,
    required this.source_,
    this.pyq,
  });

  String topicId;

  String stem;

  String? imageUrl;

  String? imageAlt;

  List<QuestionDraftOptionsInner> options;

  List<String> correctOptionIds;

  String explanationMarkdown;

  /// Minimum value: 1
  /// Maximum value: 5
  int difficulty;

  QuestionDraftLanguageEnum language;

  QuestionDraftSource source_;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  QuestionDraftPyq? pyq;

  @override
  bool operator ==(Object other) => identical(this, other) || other is QuestionDraft &&
    other.topicId == topicId &&
    other.stem == stem &&
    other.imageUrl == imageUrl &&
    other.imageAlt == imageAlt &&
    _deepEquality.equals(other.options, options) &&
    _deepEquality.equals(other.correctOptionIds, correctOptionIds) &&
    other.explanationMarkdown == explanationMarkdown &&
    other.difficulty == difficulty &&
    other.language == language &&
    other.source_ == source_ &&
    other.pyq == pyq;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (topicId.hashCode) +
    (stem.hashCode) +
    (imageUrl == null ? 0 : imageUrl!.hashCode) +
    (imageAlt == null ? 0 : imageAlt!.hashCode) +
    (options.hashCode) +
    (correctOptionIds.hashCode) +
    (explanationMarkdown.hashCode) +
    (difficulty.hashCode) +
    (language.hashCode) +
    (source_.hashCode) +
    (pyq == null ? 0 : pyq!.hashCode);

  @override
  String toString() => 'QuestionDraft[topicId=$topicId, stem=$stem, imageUrl=$imageUrl, imageAlt=$imageAlt, options=$options, correctOptionIds=$correctOptionIds, explanationMarkdown=$explanationMarkdown, difficulty=$difficulty, language=$language, source_=$source_, pyq=$pyq]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'topicId'] = this.topicId;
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
      json[r'difficulty'] = this.difficulty;
      json[r'language'] = this.language;
      json[r'source'] = this.source_;
    if (this.pyq != null) {
      json[r'pyq'] = this.pyq;
    } else {
      json[r'pyq'] = null;
    }
    return json;
  }

  /// Returns a new [QuestionDraft] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static QuestionDraft? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "QuestionDraft[$key]" is missing from JSON.');
        });
        assert(json[r'topicId'] != null, 'Required key "QuestionDraft[topicId]" has a null value in JSON.');
        assert(json[r'stem'] != null, 'Required key "QuestionDraft[stem]" has a null value in JSON.');
        assert(json[r'options'] != null, 'Required key "QuestionDraft[options]" has a null value in JSON.');
        assert(json[r'correctOptionIds'] != null, 'Required key "QuestionDraft[correctOptionIds]" has a null value in JSON.');
        assert(json[r'explanationMarkdown'] != null, 'Required key "QuestionDraft[explanationMarkdown]" has a null value in JSON.');
        assert(json[r'difficulty'] != null, 'Required key "QuestionDraft[difficulty]" has a null value in JSON.');
        assert(json[r'language'] != null, 'Required key "QuestionDraft[language]" has a null value in JSON.');
        assert(json[r'source'] != null, 'Required key "QuestionDraft[source]" has a null value in JSON.');
        return true;
      }());

      return QuestionDraft(
        topicId: mapValueOfType<String>(json, r'topicId')!,
        stem: mapValueOfType<String>(json, r'stem')!,
        imageUrl: mapValueOfType<String>(json, r'imageUrl'),
        imageAlt: mapValueOfType<String>(json, r'imageAlt'),
        options: QuestionDraftOptionsInner.listFromJson(json[r'options']),
        correctOptionIds: json[r'correctOptionIds'] is Iterable
            ? (json[r'correctOptionIds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        explanationMarkdown: mapValueOfType<String>(json, r'explanationMarkdown')!,
        difficulty: mapValueOfType<int>(json, r'difficulty')!,
        language: QuestionDraftLanguageEnum.fromJson(json[r'language'])!,
        source_: QuestionDraftSource.fromJson(json[r'source'])!,
        pyq: QuestionDraftPyq.fromJson(json[r'pyq']),
      );
    }
    return null;
  }

  static List<QuestionDraft> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionDraft>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionDraft.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, QuestionDraft> mapFromJson(dynamic json) {
    final map = <String, QuestionDraft>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = QuestionDraft.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of QuestionDraft-objects as value to a dart map
  static Map<String, List<QuestionDraft>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<QuestionDraft>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = QuestionDraft.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'topicId',
    'stem',
    'options',
    'correctOptionIds',
    'explanationMarkdown',
    'difficulty',
    'language',
    'source',
  };
}


class QuestionDraftLanguageEnum {
  /// Instantiate a new enum with the provided [value].
  const QuestionDraftLanguageEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const en = QuestionDraftLanguageEnum._(r'en');
  static const ta = QuestionDraftLanguageEnum._(r'ta');

  /// List of all possible values in this [enum][QuestionDraftLanguageEnum].
  static const values = <QuestionDraftLanguageEnum>[
    en,
    ta,
  ];

  static QuestionDraftLanguageEnum? fromJson(dynamic value) => QuestionDraftLanguageEnumTypeTransformer().decode(value);

  static List<QuestionDraftLanguageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionDraftLanguageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionDraftLanguageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [QuestionDraftLanguageEnum] to String,
/// and [decode] dynamic data back to [QuestionDraftLanguageEnum].
class QuestionDraftLanguageEnumTypeTransformer {
  factory QuestionDraftLanguageEnumTypeTransformer() => _instance ??= const QuestionDraftLanguageEnumTypeTransformer._();

  const QuestionDraftLanguageEnumTypeTransformer._();

  String encode(QuestionDraftLanguageEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a QuestionDraftLanguageEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  QuestionDraftLanguageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'en': return QuestionDraftLanguageEnum.en;
        case r'ta': return QuestionDraftLanguageEnum.ta;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [QuestionDraftLanguageEnumTypeTransformer] instance.
  static QuestionDraftLanguageEnumTypeTransformer? _instance;
}


