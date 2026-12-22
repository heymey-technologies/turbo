//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperQuestion {
  /// Returns a new [DeskPaperQuestion] instance.
  DeskPaperQuestion({
    required this.id,
    required this.examCode,
    required this.year,
    required this.questionNo,
    required this.stem,
    this.options = const [],
    required this.correctOptionId,
    required this.answerKeySource,
    required this.sourceUrl,
    required this.sourceTitle,
    required this.retrievedAt,
    this.imageUrls = const [],
    required this.status,
    required this.reviewNote,
    required this.kind,
    required this.marks,
    this.parts = const [],
    required this.suggestedAnswer,
    required this.suggestedAnswerSource,
    required this.questionId,
    this.review,
  });

  String id;

  String examCode;

  int? year;

  int questionNo;

  String stem;

  List<PaperQuestionIngestItemOptionsInner> options;

  String? correctOptionId;

  String? answerKeySource;

  String sourceUrl;

  String sourceTitle;

  String retrievedAt;

  List<String> imageUrls;

  PaperQuestionStatus status;

  String? reviewNote;

  PaperQuestionKind kind;

  num? marks;

  List<PaperQuestionPart> parts;

  String? suggestedAnswer;

  String? suggestedAnswerSource;

  String? questionId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DeskPaperReview? review;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperQuestion &&
    other.id == id &&
    other.examCode == examCode &&
    other.year == year &&
    other.questionNo == questionNo &&
    other.stem == stem &&
    _deepEquality.equals(other.options, options) &&
    other.correctOptionId == correctOptionId &&
    other.answerKeySource == answerKeySource &&
    other.sourceUrl == sourceUrl &&
    other.sourceTitle == sourceTitle &&
    other.retrievedAt == retrievedAt &&
    _deepEquality.equals(other.imageUrls, imageUrls) &&
    other.status == status &&
    other.reviewNote == reviewNote &&
    other.kind == kind &&
    other.marks == marks &&
    _deepEquality.equals(other.parts, parts) &&
    other.suggestedAnswer == suggestedAnswer &&
    other.suggestedAnswerSource == suggestedAnswerSource &&
    other.questionId == questionId &&
    other.review == review;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (examCode.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (questionNo.hashCode) +
    (stem.hashCode) +
    (options.hashCode) +
    (correctOptionId == null ? 0 : correctOptionId!.hashCode) +
    (answerKeySource == null ? 0 : answerKeySource!.hashCode) +
    (sourceUrl.hashCode) +
    (sourceTitle.hashCode) +
    (retrievedAt.hashCode) +
    (imageUrls.hashCode) +
    (status.hashCode) +
    (reviewNote == null ? 0 : reviewNote!.hashCode) +
    (kind.hashCode) +
    (marks == null ? 0 : marks!.hashCode) +
    (parts.hashCode) +
    (suggestedAnswer == null ? 0 : suggestedAnswer!.hashCode) +
    (suggestedAnswerSource == null ? 0 : suggestedAnswerSource!.hashCode) +
    (questionId == null ? 0 : questionId!.hashCode) +
    (review == null ? 0 : review!.hashCode);

  @override
  String toString() => 'DeskPaperQuestion[id=$id, examCode=$examCode, year=$year, questionNo=$questionNo, stem=$stem, options=$options, correctOptionId=$correctOptionId, answerKeySource=$answerKeySource, sourceUrl=$sourceUrl, sourceTitle=$sourceTitle, retrievedAt=$retrievedAt, imageUrls=$imageUrls, status=$status, reviewNote=$reviewNote, kind=$kind, marks=$marks, parts=$parts, suggestedAnswer=$suggestedAnswer, suggestedAnswerSource=$suggestedAnswerSource, questionId=$questionId, review=$review]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'examCode'] = this.examCode;
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
      json[r'questionNo'] = this.questionNo;
      json[r'stem'] = this.stem;
      json[r'options'] = this.options;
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
      json[r'retrievedAt'] = this.retrievedAt;
      json[r'imageUrls'] = this.imageUrls;
      json[r'status'] = this.status;
    if (this.reviewNote != null) {
      json[r'reviewNote'] = this.reviewNote;
    } else {
      json[r'reviewNote'] = null;
    }
      json[r'kind'] = this.kind;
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
    if (this.questionId != null) {
      json[r'questionId'] = this.questionId;
    } else {
      json[r'questionId'] = null;
    }
    if (this.review != null) {
      json[r'review'] = this.review;
    } else {
      json[r'review'] = null;
    }
    return json;
  }

  /// Returns a new [DeskPaperQuestion] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperQuestion? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperQuestion[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskPaperQuestion[id]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "DeskPaperQuestion[examCode]" has a null value in JSON.');
        assert(json[r'questionNo'] != null, 'Required key "DeskPaperQuestion[questionNo]" has a null value in JSON.');
        assert(json[r'stem'] != null, 'Required key "DeskPaperQuestion[stem]" has a null value in JSON.');
        assert(json[r'options'] != null, 'Required key "DeskPaperQuestion[options]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "DeskPaperQuestion[sourceUrl]" has a null value in JSON.');
        assert(json[r'sourceTitle'] != null, 'Required key "DeskPaperQuestion[sourceTitle]" has a null value in JSON.');
        assert(json[r'retrievedAt'] != null, 'Required key "DeskPaperQuestion[retrievedAt]" has a null value in JSON.');
        assert(json[r'imageUrls'] != null, 'Required key "DeskPaperQuestion[imageUrls]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskPaperQuestion[status]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DeskPaperQuestion[kind]" has a null value in JSON.');
        assert(json[r'parts'] != null, 'Required key "DeskPaperQuestion[parts]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperQuestion(
        id: mapValueOfType<String>(json, r'id')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        year: mapValueOfType<int>(json, r'year'),
        questionNo: mapValueOfType<int>(json, r'questionNo')!,
        stem: mapValueOfType<String>(json, r'stem')!,
        options: PaperQuestionIngestItemOptionsInner.listFromJson(json[r'options']),
        correctOptionId: mapValueOfType<String>(json, r'correctOptionId'),
        answerKeySource: mapValueOfType<String>(json, r'answerKeySource'),
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
        sourceTitle: mapValueOfType<String>(json, r'sourceTitle')!,
        retrievedAt: mapValueOfType<String>(json, r'retrievedAt')!,
        imageUrls: json[r'imageUrls'] is Iterable
            ? (json[r'imageUrls'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        status: PaperQuestionStatus.fromJson(json[r'status'])!,
        reviewNote: mapValueOfType<String>(json, r'reviewNote'),
        kind: PaperQuestionKind.fromJson(json[r'kind'])!,
        marks: json[r'marks'] == null
            ? null
            : num.parse('${json[r'marks']}'),
        parts: PaperQuestionPart.listFromJson(json[r'parts']),
        suggestedAnswer: mapValueOfType<String>(json, r'suggestedAnswer'),
        suggestedAnswerSource: mapValueOfType<String>(json, r'suggestedAnswerSource'),
        questionId: mapValueOfType<String>(json, r'questionId'),
        review: DeskPaperReview.fromJson(json[r'review']),
      );
    }
    return null;
  }

  static List<DeskPaperQuestion> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperQuestion>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperQuestion.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperQuestion> mapFromJson(dynamic json) {
    final map = <String, DeskPaperQuestion>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperQuestion.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperQuestion-objects as value to a dart map
  static Map<String, List<DeskPaperQuestion>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperQuestion>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperQuestion.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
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
    'status',
    'reviewNote',
    'kind',
    'marks',
    'parts',
    'suggestedAnswer',
    'suggestedAnswerSource',
    'questionId',
  };
}

