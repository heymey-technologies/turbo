//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperAddBody {
  /// Returns a new [DeskPaperAddBody] instance.
  DeskPaperAddBody({
    required this.sourceId,
    required this.url,
    required this.examCode,
    required this.kind,
    required this.year,
    required this.title,
    this.language,
    this.pdfBase64,
  });

  String sourceId;

  String url;

  String examCode;

  DeskPaperAddBodyKindEnum kind;

  /// Minimum value: 1990
  /// Maximum value: 2100
  int? year;

  String title;

  DeskPaperAddBodyLanguageEnum? language;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? pdfBase64;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperAddBody &&
    other.sourceId == sourceId &&
    other.url == url &&
    other.examCode == examCode &&
    other.kind == kind &&
    other.year == year &&
    other.title == title &&
    other.language == language &&
    other.pdfBase64 == pdfBase64;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (sourceId.hashCode) +
    (url.hashCode) +
    (examCode.hashCode) +
    (kind.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (title.hashCode) +
    (language == null ? 0 : language!.hashCode) +
    (pdfBase64 == null ? 0 : pdfBase64!.hashCode);

  @override
  String toString() => 'DeskPaperAddBody[sourceId=$sourceId, url=$url, examCode=$examCode, kind=$kind, year=$year, title=$title, language=$language, pdfBase64=$pdfBase64]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'sourceId'] = this.sourceId;
      json[r'url'] = this.url;
      json[r'examCode'] = this.examCode;
      json[r'kind'] = this.kind;
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
      json[r'title'] = this.title;
    if (this.language != null) {
      json[r'language'] = this.language;
    } else {
      json[r'language'] = null;
    }
    if (this.pdfBase64 != null) {
      json[r'pdfBase64'] = this.pdfBase64;
    } else {
      json[r'pdfBase64'] = null;
    }
    return json;
  }

  /// Returns a new [DeskPaperAddBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperAddBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperAddBody[$key]" is missing from JSON.');
        });
        assert(json[r'sourceId'] != null, 'Required key "DeskPaperAddBody[sourceId]" has a null value in JSON.');
        assert(json[r'url'] != null, 'Required key "DeskPaperAddBody[url]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "DeskPaperAddBody[examCode]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DeskPaperAddBody[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "DeskPaperAddBody[title]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperAddBody(
        sourceId: mapValueOfType<String>(json, r'sourceId')!,
        url: mapValueOfType<String>(json, r'url')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        kind: DeskPaperAddBodyKindEnum.fromJson(json[r'kind'])!,
        year: mapValueOfType<int>(json, r'year'),
        title: mapValueOfType<String>(json, r'title')!,
        language: DeskPaperAddBodyLanguageEnum.fromJson(json[r'language']),
        pdfBase64: mapValueOfType<String>(json, r'pdfBase64'),
      );
    }
    return null;
  }

  static List<DeskPaperAddBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperAddBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperAddBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperAddBody> mapFromJson(dynamic json) {
    final map = <String, DeskPaperAddBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperAddBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperAddBody-objects as value to a dart map
  static Map<String, List<DeskPaperAddBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperAddBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperAddBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'sourceId',
    'url',
    'examCode',
    'kind',
    'year',
    'title',
  };
}


class DeskPaperAddBodyKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperAddBodyKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const questionPaper = DeskPaperAddBodyKindEnum._(r'question_paper');
  static const answerKey = DeskPaperAddBodyKindEnum._(r'answer_key');
  static const finalKey = DeskPaperAddBodyKindEnum._(r'final_key');
  static const suggestedAnswer = DeskPaperAddBodyKindEnum._(r'suggested_answer');

  /// List of all possible values in this [enum][DeskPaperAddBodyKindEnum].
  static const values = <DeskPaperAddBodyKindEnum>[
    questionPaper,
    answerKey,
    finalKey,
    suggestedAnswer,
  ];

  static DeskPaperAddBodyKindEnum? fromJson(dynamic value) => DeskPaperAddBodyKindEnumTypeTransformer().decode(value);

  static List<DeskPaperAddBodyKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperAddBodyKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperAddBodyKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperAddBodyKindEnum] to String,
/// and [decode] dynamic data back to [DeskPaperAddBodyKindEnum].
class DeskPaperAddBodyKindEnumTypeTransformer {
  factory DeskPaperAddBodyKindEnumTypeTransformer() => _instance ??= const DeskPaperAddBodyKindEnumTypeTransformer._();

  const DeskPaperAddBodyKindEnumTypeTransformer._();

  String encode(DeskPaperAddBodyKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperAddBodyKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperAddBodyKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'question_paper': return DeskPaperAddBodyKindEnum.questionPaper;
        case r'answer_key': return DeskPaperAddBodyKindEnum.answerKey;
        case r'final_key': return DeskPaperAddBodyKindEnum.finalKey;
        case r'suggested_answer': return DeskPaperAddBodyKindEnum.suggestedAnswer;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperAddBodyKindEnumTypeTransformer] instance.
  static DeskPaperAddBodyKindEnumTypeTransformer? _instance;
}



class DeskPaperAddBodyLanguageEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperAddBodyLanguageEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const en = DeskPaperAddBodyLanguageEnum._(r'en');
  static const ta = DeskPaperAddBodyLanguageEnum._(r'ta');
  static const hi = DeskPaperAddBodyLanguageEnum._(r'hi');
  static const both = DeskPaperAddBodyLanguageEnum._(r'both');

  /// List of all possible values in this [enum][DeskPaperAddBodyLanguageEnum].
  static const values = <DeskPaperAddBodyLanguageEnum>[
    en,
    ta,
    hi,
    both,
  ];

  static DeskPaperAddBodyLanguageEnum? fromJson(dynamic value) => DeskPaperAddBodyLanguageEnumTypeTransformer().decode(value);

  static List<DeskPaperAddBodyLanguageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperAddBodyLanguageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperAddBodyLanguageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperAddBodyLanguageEnum] to String,
/// and [decode] dynamic data back to [DeskPaperAddBodyLanguageEnum].
class DeskPaperAddBodyLanguageEnumTypeTransformer {
  factory DeskPaperAddBodyLanguageEnumTypeTransformer() => _instance ??= const DeskPaperAddBodyLanguageEnumTypeTransformer._();

  const DeskPaperAddBodyLanguageEnumTypeTransformer._();

  String encode(DeskPaperAddBodyLanguageEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperAddBodyLanguageEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperAddBodyLanguageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'en': return DeskPaperAddBodyLanguageEnum.en;
        case r'ta': return DeskPaperAddBodyLanguageEnum.ta;
        case r'hi': return DeskPaperAddBodyLanguageEnum.hi;
        case r'both': return DeskPaperAddBodyLanguageEnum.both;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperAddBodyLanguageEnumTypeTransformer] instance.
  static DeskPaperAddBodyLanguageEnumTypeTransformer? _instance;
}


