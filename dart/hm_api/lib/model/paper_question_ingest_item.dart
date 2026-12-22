//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperQuestionIngestItem {
  /// Returns a new [PaperQuestionIngestItem] instance.
  PaperQuestionIngestItem({
    required this.examCode,
    required this.year,
    required this.questionNo,
    this.kind,
    required this.stem,
    this.options = const [],
    this.marks,
    this.parts = const [],
    this.suggestedAnswer,
    this.suggestedAnswerSource,
    required this.correctOptionId,
    required this.answerKeySource,
    required this.sourceUrl,
    required this.sourceTitle,
    required this.retrievedAt,
    this.imageUrls = const [],
  });

  String examCode;

  /// Minimum value: 1990
  /// Maximum value: 2100
  int? year;

  /// Minimum value: 1
  /// Maximum value: 1000
  int questionNo;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  PaperQuestionKind? kind;

  String stem;

  List<PaperQuestionIngestItemOptionsInner> options;

  /// Minimum value: 0
  /// Maximum value: 100
  num? marks;

  List<PaperQuestionPart> parts;

  String? suggestedAnswer;

  String? suggestedAnswerSource;

  PaperQuestionIngestItemCorrectOptionIdEnum? correctOptionId;

  String? answerKeySource;

  String sourceUrl;

  String sourceTitle;

  DateTime retrievedAt;

  List<String> imageUrls;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperQuestionIngestItem &&
    other.examCode == examCode &&
    other.year == year &&
    other.questionNo == questionNo &&
    other.kind == kind &&
    other.stem == stem &&
    _deepEquality.equals(other.options, options) &&
    other.marks == marks &&
    _deepEquality.equals(other.parts, parts) &&
    other.suggestedAnswer == suggestedAnswer &&
    other.suggestedAnswerSource == suggestedAnswerSource &&
    other.correctOptionId == correctOptionId &&
    other.answerKeySource == answerKeySource &&
    other.sourceUrl == sourceUrl &&
    other.sourceTitle == sourceTitle &&
    other.retrievedAt == retrievedAt &&
    _deepEquality.equals(other.imageUrls, imageUrls);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (questionNo.hashCode) +
    (kind == null ? 0 : kind!.hashCode) +
    (stem.hashCode) +
    (options.hashCode) +
    (marks == null ? 0 : marks!.hashCode) +
    (parts.hashCode) +
    (suggestedAnswer == null ? 0 : suggestedAnswer!.hashCode) +
    (suggestedAnswerSource == null ? 0 : suggestedAnswerSource!.hashCode) +
    (correctOptionId == null ? 0 : correctOptionId!.hashCode) +
    (answerKeySource == null ? 0 : answerKeySource!.hashCode) +
    (sourceUrl.hashCode) +
    (sourceTitle.hashCode) +
    (retrievedAt.hashCode) +
    (imageUrls.hashCode);

  @override
  String toString() => 'PaperQuestionIngestItem[examCode=$examCode, year=$year, questionNo=$questionNo, kind=$kind, stem=$stem, options=$options, marks=$marks, parts=$parts, suggestedAnswer=$suggestedAnswer, suggestedAnswerSource=$suggestedAnswerSource, correctOptionId=$correctOptionId, answerKeySource=$answerKeySource, sourceUrl=$sourceUrl, sourceTitle=$sourceTitle, retrievedAt=$retrievedAt, imageUrls=$imageUrls]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
      json[r'questionNo'] = this.questionNo;
    if (this.kind != null) {
      json[r'kind'] = this.kind;
    } else {
      json[r'kind'] = null;
    }
      json[r'stem'] = this.stem;
      json[r'options'] = this.options;
    if (this.marks != null) {
      json[r'marks'] = this.marks;
    } else {
      json[r'marks'] = null;
    }
      json[r'parts'] = this.parts;
    if (this.suggestedAnswer != null) {
      json[r'suggestedAnswer'] = this.suggestedAnswer;
    } else {
      json[r'suggestedAnswer'] = null;
    }
    if (this.suggestedAnswerSource != null) {
      json[r'suggestedAnswerSource'] = this.suggestedAnswerSource;
    } else {
      json[r'suggestedAnswerSource'] = null;
    }
    if (this.correctOptionId != null) {
      json[r'correctOptionId'] = this.correctOptionId;
    } else {
      json[r'correctOptionId'] = null;
    }
    if (this.answerKeySource != null) {
      json[r'answerKeySource'] = this.answerKeySource;
    } else {
      json[r'answerKeySource'] = null;
    }
      json[r'sourceUrl'] = this.sourceUrl;
      json[r'sourceTitle'] = this.sourceTitle;
      json[r'retrievedAt'] = this.retrievedAt.toUtc().toIso8601String();
      json[r'imageUrls'] = this.imageUrls;
    return json;
  }

  /// Returns a new [PaperQuestionIngestItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperQuestionIngestItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperQuestionIngestItem[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "PaperQuestionIngestItem[examCode]" has a null value in JSON.');
        assert(json[r'questionNo'] != null, 'Required key "PaperQuestionIngestItem[questionNo]" has a null value in JSON.');
        assert(json[r'stem'] != null, 'Required key "PaperQuestionIngestItem[stem]" has a null value in JSON.');
        assert(json[r'options'] != null, 'Required key "PaperQuestionIngestItem[options]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "PaperQuestionIngestItem[sourceUrl]" has a null value in JSON.');
        assert(json[r'sourceTitle'] != null, 'Required key "PaperQuestionIngestItem[sourceTitle]" has a null value in JSON.');
        assert(json[r'retrievedAt'] != null, 'Required key "PaperQuestionIngestItem[retrievedAt]" has a null value in JSON.');
        assert(json[r'imageUrls'] != null, 'Required key "PaperQuestionIngestItem[imageUrls]" has a null value in JSON.');
        return true;
      }());

      return PaperQuestionIngestItem(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        year: mapValueOfType<int>(json, r'year'),
        questionNo: mapValueOfType<int>(json, r'questionNo')!,
        kind: PaperQuestionKind.fromJson(json[r'kind']),
        stem: mapValueOfType<String>(json, r'stem')!,
        options: PaperQuestionIngestItemOptionsInner.listFromJson(json[r'options']),
        marks: json[r'marks'] == null
            ? null
            : num.parse('${json[r'marks']}'),
        parts: PaperQuestionPart.listFromJson(json[r'parts']),
        suggestedAnswer: mapValueOfType<String>(json, r'suggestedAnswer'),
        suggestedAnswerSource: mapValueOfType<String>(json, r'suggestedAnswerSource'),
        correctOptionId: PaperQuestionIngestItemCorrectOptionIdEnum.fromJson(json[r'correctOptionId']),
        answerKeySource: mapValueOfType<String>(json, r'answerKeySource'),
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
        sourceTitle: mapValueOfType<String>(json, r'sourceTitle')!,
        retrievedAt: mapDateTime(json, r'retrievedAt', r'')!,
        imageUrls: json[r'imageUrls'] is Iterable
            ? (json[r'imageUrls'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<PaperQuestionIngestItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestionIngestItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestionIngestItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperQuestionIngestItem> mapFromJson(dynamic json) {
    final map = <String, PaperQuestionIngestItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperQuestionIngestItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperQuestionIngestItem-objects as value to a dart map
  static Map<String, List<PaperQuestionIngestItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperQuestionIngestItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperQuestionIngestItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'year',
    'questionNo',
    'stem',
    'options',
    'correctOptionId',
    'answerKeySource',
    'sourceUrl',
    'sourceTitle',
    'retrievedAt',
    'imageUrls',
  };
}


class PaperQuestionIngestItemCorrectOptionIdEnum {
  /// Instantiate a new enum with the provided [value].
  const PaperQuestionIngestItemCorrectOptionIdEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const A = PaperQuestionIngestItemCorrectOptionIdEnum._(r'A');
  static const B = PaperQuestionIngestItemCorrectOptionIdEnum._(r'B');
  static const C = PaperQuestionIngestItemCorrectOptionIdEnum._(r'C');
  static const D = PaperQuestionIngestItemCorrectOptionIdEnum._(r'D');
  static const E = PaperQuestionIngestItemCorrectOptionIdEnum._(r'E');

  /// List of all possible values in this [enum][PaperQuestionIngestItemCorrectOptionIdEnum].
  static const values = <PaperQuestionIngestItemCorrectOptionIdEnum>[
    A,
    B,
    C,
    D,
    E,
  ];

  static PaperQuestionIngestItemCorrectOptionIdEnum? fromJson(dynamic value) => PaperQuestionIngestItemCorrectOptionIdEnumTypeTransformer().decode(value);

  static List<PaperQuestionIngestItemCorrectOptionIdEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestionIngestItemCorrectOptionIdEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestionIngestItemCorrectOptionIdEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperQuestionIngestItemCorrectOptionIdEnum] to String,
/// and [decode] dynamic data back to [PaperQuestionIngestItemCorrectOptionIdEnum].
class PaperQuestionIngestItemCorrectOptionIdEnumTypeTransformer {
  factory PaperQuestionIngestItemCorrectOptionIdEnumTypeTransformer() => _instance ??= const PaperQuestionIngestItemCorrectOptionIdEnumTypeTransformer._();

  const PaperQuestionIngestItemCorrectOptionIdEnumTypeTransformer._();

  String encode(PaperQuestionIngestItemCorrectOptionIdEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperQuestionIngestItemCorrectOptionIdEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperQuestionIngestItemCorrectOptionIdEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'A': return PaperQuestionIngestItemCorrectOptionIdEnum.A;
        case r'B': return PaperQuestionIngestItemCorrectOptionIdEnum.B;
        case r'C': return PaperQuestionIngestItemCorrectOptionIdEnum.C;
        case r'D': return PaperQuestionIngestItemCorrectOptionIdEnum.D;
        case r'E': return PaperQuestionIngestItemCorrectOptionIdEnum.E;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperQuestionIngestItemCorrectOptionIdEnumTypeTransformer] instance.
  static PaperQuestionIngestItemCorrectOptionIdEnumTypeTransformer? _instance;
}


