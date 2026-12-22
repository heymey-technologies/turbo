//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ContentCoverageRow {
  /// Returns a new [ContentCoverageRow] instance.
  ContentCoverageRow({
    required this.examCode,
    required this.name,
    required this.topics,
    required this.topicsHeld,
    required this.topicsWithLessons,
    required this.lessonsInReview,
    required this.topicsWithQuestions,
    required this.questionsInReview,
    required this.questionsPublished,
    required this.papersPending,
    required this.papersAutoChecked,
    required this.papersApproved,
    required this.pyqPublished,
    required this.gapPercent,
  });

  String examCode;

  String name;

  int topics;

  int topicsHeld;

  int topicsWithLessons;

  int lessonsInReview;

  int topicsWithQuestions;

  int questionsInReview;

  int questionsPublished;

  int papersPending;

  int papersAutoChecked;

  int papersApproved;

  int pyqPublished;

  int gapPercent;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ContentCoverageRow &&
    other.examCode == examCode &&
    other.name == name &&
    other.topics == topics &&
    other.topicsHeld == topicsHeld &&
    other.topicsWithLessons == topicsWithLessons &&
    other.lessonsInReview == lessonsInReview &&
    other.topicsWithQuestions == topicsWithQuestions &&
    other.questionsInReview == questionsInReview &&
    other.questionsPublished == questionsPublished &&
    other.papersPending == papersPending &&
    other.papersAutoChecked == papersAutoChecked &&
    other.papersApproved == papersApproved &&
    other.pyqPublished == pyqPublished &&
    other.gapPercent == gapPercent;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (name.hashCode) +
    (topics.hashCode) +
    (topicsHeld.hashCode) +
    (topicsWithLessons.hashCode) +
    (lessonsInReview.hashCode) +
    (topicsWithQuestions.hashCode) +
    (questionsInReview.hashCode) +
    (questionsPublished.hashCode) +
    (papersPending.hashCode) +
    (papersAutoChecked.hashCode) +
    (papersApproved.hashCode) +
    (pyqPublished.hashCode) +
    (gapPercent.hashCode);

  @override
  String toString() => 'ContentCoverageRow[examCode=$examCode, name=$name, topics=$topics, topicsHeld=$topicsHeld, topicsWithLessons=$topicsWithLessons, lessonsInReview=$lessonsInReview, topicsWithQuestions=$topicsWithQuestions, questionsInReview=$questionsInReview, questionsPublished=$questionsPublished, papersPending=$papersPending, papersAutoChecked=$papersAutoChecked, papersApproved=$papersApproved, pyqPublished=$pyqPublished, gapPercent=$gapPercent]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'name'] = this.name;
      json[r'topics'] = this.topics;
      json[r'topicsHeld'] = this.topicsHeld;
      json[r'topicsWithLessons'] = this.topicsWithLessons;
      json[r'lessonsInReview'] = this.lessonsInReview;
      json[r'topicsWithQuestions'] = this.topicsWithQuestions;
      json[r'questionsInReview'] = this.questionsInReview;
      json[r'questionsPublished'] = this.questionsPublished;
      json[r'papersPending'] = this.papersPending;
      json[r'papersAutoChecked'] = this.papersAutoChecked;
      json[r'papersApproved'] = this.papersApproved;
      json[r'pyqPublished'] = this.pyqPublished;
      json[r'gapPercent'] = this.gapPercent;
    return json;
  }

  /// Returns a new [ContentCoverageRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ContentCoverageRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ContentCoverageRow[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "ContentCoverageRow[examCode]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "ContentCoverageRow[name]" has a null value in JSON.');
        assert(json[r'topics'] != null, 'Required key "ContentCoverageRow[topics]" has a null value in JSON.');
        assert(json[r'topicsHeld'] != null, 'Required key "ContentCoverageRow[topicsHeld]" has a null value in JSON.');
        assert(json[r'topicsWithLessons'] != null, 'Required key "ContentCoverageRow[topicsWithLessons]" has a null value in JSON.');
        assert(json[r'lessonsInReview'] != null, 'Required key "ContentCoverageRow[lessonsInReview]" has a null value in JSON.');
        assert(json[r'topicsWithQuestions'] != null, 'Required key "ContentCoverageRow[topicsWithQuestions]" has a null value in JSON.');
        assert(json[r'questionsInReview'] != null, 'Required key "ContentCoverageRow[questionsInReview]" has a null value in JSON.');
        assert(json[r'questionsPublished'] != null, 'Required key "ContentCoverageRow[questionsPublished]" has a null value in JSON.');
        assert(json[r'papersPending'] != null, 'Required key "ContentCoverageRow[papersPending]" has a null value in JSON.');
        assert(json[r'papersAutoChecked'] != null, 'Required key "ContentCoverageRow[papersAutoChecked]" has a null value in JSON.');
        assert(json[r'papersApproved'] != null, 'Required key "ContentCoverageRow[papersApproved]" has a null value in JSON.');
        assert(json[r'pyqPublished'] != null, 'Required key "ContentCoverageRow[pyqPublished]" has a null value in JSON.');
        assert(json[r'gapPercent'] != null, 'Required key "ContentCoverageRow[gapPercent]" has a null value in JSON.');
        return true;
      }());

      return ContentCoverageRow(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        name: mapValueOfType<String>(json, r'name')!,
        topics: mapValueOfType<int>(json, r'topics')!,
        topicsHeld: mapValueOfType<int>(json, r'topicsHeld')!,
        topicsWithLessons: mapValueOfType<int>(json, r'topicsWithLessons')!,
        lessonsInReview: mapValueOfType<int>(json, r'lessonsInReview')!,
        topicsWithQuestions: mapValueOfType<int>(json, r'topicsWithQuestions')!,
        questionsInReview: mapValueOfType<int>(json, r'questionsInReview')!,
        questionsPublished: mapValueOfType<int>(json, r'questionsPublished')!,
        papersPending: mapValueOfType<int>(json, r'papersPending')!,
        papersAutoChecked: mapValueOfType<int>(json, r'papersAutoChecked')!,
        papersApproved: mapValueOfType<int>(json, r'papersApproved')!,
        pyqPublished: mapValueOfType<int>(json, r'pyqPublished')!,
        gapPercent: mapValueOfType<int>(json, r'gapPercent')!,
      );
    }
    return null;
  }

  static List<ContentCoverageRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ContentCoverageRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ContentCoverageRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ContentCoverageRow> mapFromJson(dynamic json) {
    final map = <String, ContentCoverageRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ContentCoverageRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ContentCoverageRow-objects as value to a dart map
  static Map<String, List<ContentCoverageRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ContentCoverageRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ContentCoverageRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'name',
    'topics',
    'topicsHeld',
    'topicsWithLessons',
    'lessonsInReview',
    'topicsWithQuestions',
    'questionsInReview',
    'questionsPublished',
    'papersPending',
    'papersAutoChecked',
    'papersApproved',
    'pyqPublished',
    'gapPercent',
  };
}

