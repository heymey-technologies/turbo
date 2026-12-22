//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskQuestionRow {
  /// Returns a new [DeskQuestionRow] instance.
  DeskQuestionRow({
    required this.id,
    required this.topicId,
    required this.topicLabel,
    required this.stem,
    required this.status,
    required this.difficulty,
    required this.language,
    required this.sourceKind,
    required this.sourceCitation,
    required this.year,
    required this.hasImage,
    required this.reviewNote,
    required this.createdAt,
  });

  String id;

  String topicId;

  String? topicLabel;

  String stem;

  String status;

  int difficulty;

  String language;

  String? sourceKind;

  String? sourceCitation;

  int? year;

  bool hasImage;

  String? reviewNote;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskQuestionRow &&
    other.id == id &&
    other.topicId == topicId &&
    other.topicLabel == topicLabel &&
    other.stem == stem &&
    other.status == status &&
    other.difficulty == difficulty &&
    other.language == language &&
    other.sourceKind == sourceKind &&
    other.sourceCitation == sourceCitation &&
    other.year == year &&
    other.hasImage == hasImage &&
    other.reviewNote == reviewNote &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (topicId.hashCode) +
    (topicLabel == null ? 0 : topicLabel!.hashCode) +
    (stem.hashCode) +
    (status.hashCode) +
    (difficulty.hashCode) +
    (language.hashCode) +
    (sourceKind == null ? 0 : sourceKind!.hashCode) +
    (sourceCitation == null ? 0 : sourceCitation!.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (hasImage.hashCode) +
    (reviewNote == null ? 0 : reviewNote!.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'DeskQuestionRow[id=$id, topicId=$topicId, topicLabel=$topicLabel, stem=$stem, status=$status, difficulty=$difficulty, language=$language, sourceKind=$sourceKind, sourceCitation=$sourceCitation, year=$year, hasImage=$hasImage, reviewNote=$reviewNote, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'topicId'] = this.topicId;
    if (this.topicLabel != null) {
      json[r'topicLabel'] = this.topicLabel;
    } else {
      json[r'topicLabel'] = null;
    }
      json[r'stem'] = this.stem;
      json[r'status'] = this.status;
      json[r'difficulty'] = this.difficulty;
      json[r'language'] = this.language;
    if (this.sourceKind != null) {
      json[r'sourceKind'] = this.sourceKind;
    } else {
      json[r'sourceKind'] = null;
    }
    if (this.sourceCitation != null) {
      json[r'sourceCitation'] = this.sourceCitation;
    } else {
      json[r'sourceCitation'] = null;
    }
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
      json[r'hasImage'] = this.hasImage;
    if (this.reviewNote != null) {
      json[r'reviewNote'] = this.reviewNote;
    } else {
      json[r'reviewNote'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [DeskQuestionRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskQuestionRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskQuestionRow[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskQuestionRow[id]" has a null value in JSON.');
        assert(json[r'topicId'] != null, 'Required key "DeskQuestionRow[topicId]" has a null value in JSON.');
        assert(json[r'stem'] != null, 'Required key "DeskQuestionRow[stem]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskQuestionRow[status]" has a null value in JSON.');
        assert(json[r'difficulty'] != null, 'Required key "DeskQuestionRow[difficulty]" has a null value in JSON.');
        assert(json[r'language'] != null, 'Required key "DeskQuestionRow[language]" has a null value in JSON.');
        assert(json[r'hasImage'] != null, 'Required key "DeskQuestionRow[hasImage]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "DeskQuestionRow[createdAt]" has a null value in JSON.');
        return true;
      }());

      return DeskQuestionRow(
        id: mapValueOfType<String>(json, r'id')!,
        topicId: mapValueOfType<String>(json, r'topicId')!,
        topicLabel: mapValueOfType<String>(json, r'topicLabel'),
        stem: mapValueOfType<String>(json, r'stem')!,
        status: mapValueOfType<String>(json, r'status')!,
        difficulty: mapValueOfType<int>(json, r'difficulty')!,
        language: mapValueOfType<String>(json, r'language')!,
        sourceKind: mapValueOfType<String>(json, r'sourceKind'),
        sourceCitation: mapValueOfType<String>(json, r'sourceCitation'),
        year: mapValueOfType<int>(json, r'year'),
        hasImage: mapValueOfType<bool>(json, r'hasImage')!,
        reviewNote: mapValueOfType<String>(json, r'reviewNote'),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<DeskQuestionRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskQuestionRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskQuestionRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskQuestionRow> mapFromJson(dynamic json) {
    final map = <String, DeskQuestionRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskQuestionRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskQuestionRow-objects as value to a dart map
  static Map<String, List<DeskQuestionRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskQuestionRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskQuestionRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'topicId',
    'topicLabel',
    'stem',
    'status',
    'difficulty',
    'language',
    'sourceKind',
    'sourceCitation',
    'year',
    'hasImage',
    'reviewNote',
    'createdAt',
  };
}

