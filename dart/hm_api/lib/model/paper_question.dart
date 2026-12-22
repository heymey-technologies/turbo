//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperQuestion {
  /// Returns a new [PaperQuestion] instance.
  PaperQuestion({
    required this.id,
    required this.examCode,
    required this.year,
    required this.questionNo,
    required this.stem,
    this.options = const [],
    required this.correctOptionId,
    this.imageUrls = const [],
    required this.sourceUrl,
    required this.sourceTitle,
    required this.kind,
    required this.marks,
    this.parts = const [],
    required this.suggestedAnswer,
    required this.suggestedAnswerSource,
    required this.autoChecked,
    required this.label,
  });

  String id;

  String examCode;

  int? year;

  int questionNo;

  String stem;

  List<PaperQuestionIngestItemOptionsInner> options;

  String? correctOptionId;

  List<String> imageUrls;

  String sourceUrl;

  String sourceTitle;

  PaperQuestionKind kind;

  num? marks;

  List<PaperQuestionPart> parts;

  String? suggestedAnswer;

  String? suggestedAnswerSource;

  bool autoChecked;

  String? label;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperQuestion &&
    other.id == id &&
    other.examCode == examCode &&
    other.year == year &&
    other.questionNo == questionNo &&
    other.stem == stem &&
    _deepEquality.equals(other.options, options) &&
    other.correctOptionId == correctOptionId &&
    _deepEquality.equals(other.imageUrls, imageUrls) &&
    other.sourceUrl == sourceUrl &&
    other.sourceTitle == sourceTitle &&
    other.kind == kind &&
    other.marks == marks &&
    _deepEquality.equals(other.parts, parts) &&
    other.suggestedAnswer == suggestedAnswer &&
    other.suggestedAnswerSource == suggestedAnswerSource &&
    other.autoChecked == autoChecked &&
    other.label == label;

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
    (imageUrls.hashCode) +
    (sourceUrl.hashCode) +
    (sourceTitle.hashCode) +
    (kind.hashCode) +
    (marks == null ? 0 : marks!.hashCode) +
    (parts.hashCode) +
    (suggestedAnswer == null ? 0 : suggestedAnswer!.hashCode) +
    (suggestedAnswerSource == null ? 0 : suggestedAnswerSource!.hashCode) +
    (autoChecked.hashCode) +
    (label == null ? 0 : label!.hashCode);

  @override
  String toString() => 'PaperQuestion[id=$id, examCode=$examCode, year=$year, questionNo=$questionNo, stem=$stem, options=$options, correctOptionId=$correctOptionId, imageUrls=$imageUrls, sourceUrl=$sourceUrl, sourceTitle=$sourceTitle, kind=$kind, marks=$marks, parts=$parts, suggestedAnswer=$suggestedAnswer, suggestedAnswerSource=$suggestedAnswerSource, autoChecked=$autoChecked, label=$label]';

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
      json[r'imageUrls'] = this.imageUrls;
      json[r'sourceUrl'] = this.sourceUrl;
      json[r'sourceTitle'] = this.sourceTitle;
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
      json[r'autoChecked'] = this.autoChecked;
    if (this.label != null) {
      json[r'label'] = this.label;
    } else {
      json[r'label'] = null;
    }
    return json;
  }

  /// Returns a new [PaperQuestion] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperQuestion? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperQuestion[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "PaperQuestion[id]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "PaperQuestion[examCode]" has a null value in JSON.');
        assert(json[r'questionNo'] != null, 'Required key "PaperQuestion[questionNo]" has a null value in JSON.');
        assert(json[r'stem'] != null, 'Required key "PaperQuestion[stem]" has a null value in JSON.');
        assert(json[r'options'] != null, 'Required key "PaperQuestion[options]" has a null value in JSON.');
        assert(json[r'imageUrls'] != null, 'Required key "PaperQuestion[imageUrls]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "PaperQuestion[sourceUrl]" has a null value in JSON.');
        assert(json[r'sourceTitle'] != null, 'Required key "PaperQuestion[sourceTitle]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "PaperQuestion[kind]" has a null value in JSON.');
        assert(json[r'parts'] != null, 'Required key "PaperQuestion[parts]" has a null value in JSON.');
        assert(json[r'autoChecked'] != null, 'Required key "PaperQuestion[autoChecked]" has a null value in JSON.');
        return true;
      }());

      return PaperQuestion(
        id: mapValueOfType<String>(json, r'id')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        year: mapValueOfType<int>(json, r'year'),
        questionNo: mapValueOfType<int>(json, r'questionNo')!,
        stem: mapValueOfType<String>(json, r'stem')!,
        options: PaperQuestionIngestItemOptionsInner.listFromJson(json[r'options']),
        correctOptionId: mapValueOfType<String>(json, r'correctOptionId'),
        imageUrls: json[r'imageUrls'] is Iterable
            ? (json[r'imageUrls'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
        sourceTitle: mapValueOfType<String>(json, r'sourceTitle')!,
        kind: PaperQuestionKind.fromJson(json[r'kind'])!,
        marks: json[r'marks'] == null
            ? null
            : num.parse('${json[r'marks']}'),
        parts: PaperQuestionPart.listFromJson(json[r'parts']),
        suggestedAnswer: mapValueOfType<String>(json, r'suggestedAnswer'),
        suggestedAnswerSource: mapValueOfType<String>(json, r'suggestedAnswerSource'),
        autoChecked: mapValueOfType<bool>(json, r'autoChecked')!,
        label: mapValueOfType<String>(json, r'label'),
      );
    }
    return null;
  }

  static List<PaperQuestion> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestion>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestion.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperQuestion> mapFromJson(dynamic json) {
    final map = <String, PaperQuestion>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperQuestion.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperQuestion-objects as value to a dart map
  static Map<String, List<PaperQuestion>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperQuestion>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperQuestion.listFromJson(entry.value, growable: growable,);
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
    'imageUrls',
    'sourceUrl',
    'sourceTitle',
    'kind',
    'marks',
    'parts',
    'suggestedAnswer',
    'suggestedAnswerSource',
    'autoChecked',
    'label',
  };
}

