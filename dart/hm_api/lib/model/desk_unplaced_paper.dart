//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUnplacedPaper {
  /// Returns a new [DeskUnplacedPaper] instance.
  DeskUnplacedPaper({
    required this.url,
    required this.sourceId,
    required this.title,
    required this.linkText,
    required this.examCode,
    required this.kind,
    required this.year,
    required this.suggestedExam,
    required this.suggestedConfidence,
  });

  String url;

  String sourceId;

  String title;

  String linkText;

  String examCode;

  String kind;

  int? year;

  String? suggestedExam;

  num? suggestedConfidence;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUnplacedPaper &&
    other.url == url &&
    other.sourceId == sourceId &&
    other.title == title &&
    other.linkText == linkText &&
    other.examCode == examCode &&
    other.kind == kind &&
    other.year == year &&
    other.suggestedExam == suggestedExam &&
    other.suggestedConfidence == suggestedConfidence;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (url.hashCode) +
    (sourceId.hashCode) +
    (title.hashCode) +
    (linkText.hashCode) +
    (examCode.hashCode) +
    (kind.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (suggestedExam == null ? 0 : suggestedExam!.hashCode) +
    (suggestedConfidence == null ? 0 : suggestedConfidence!.hashCode);

  @override
  String toString() => 'DeskUnplacedPaper[url=$url, sourceId=$sourceId, title=$title, linkText=$linkText, examCode=$examCode, kind=$kind, year=$year, suggestedExam=$suggestedExam, suggestedConfidence=$suggestedConfidence]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'url'] = this.url;
      json[r'sourceId'] = this.sourceId;
      json[r'title'] = this.title;
      json[r'linkText'] = this.linkText;
      json[r'examCode'] = this.examCode;
      json[r'kind'] = this.kind;
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
    if (this.suggestedExam != null) {
      json[r'suggestedExam'] = this.suggestedExam;
    } else {
      json[r'suggestedExam'] = null;
    }
    if (this.suggestedConfidence != null) {
      json[r'suggestedConfidence'] = this.suggestedConfidence;
    } else {
      json[r'suggestedConfidence'] = null;
    }
    return json;
  }

  /// Returns a new [DeskUnplacedPaper] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUnplacedPaper? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUnplacedPaper[$key]" is missing from JSON.');
        });
        assert(json[r'url'] != null, 'Required key "DeskUnplacedPaper[url]" has a null value in JSON.');
        assert(json[r'sourceId'] != null, 'Required key "DeskUnplacedPaper[sourceId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "DeskUnplacedPaper[title]" has a null value in JSON.');
        assert(json[r'linkText'] != null, 'Required key "DeskUnplacedPaper[linkText]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "DeskUnplacedPaper[examCode]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DeskUnplacedPaper[kind]" has a null value in JSON.');
        return true;
      }());

      return DeskUnplacedPaper(
        url: mapValueOfType<String>(json, r'url')!,
        sourceId: mapValueOfType<String>(json, r'sourceId')!,
        title: mapValueOfType<String>(json, r'title')!,
        linkText: mapValueOfType<String>(json, r'linkText')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        kind: mapValueOfType<String>(json, r'kind')!,
        year: mapValueOfType<int>(json, r'year'),
        suggestedExam: mapValueOfType<String>(json, r'suggestedExam'),
        suggestedConfidence: json[r'suggestedConfidence'] == null
            ? null
            : num.parse('${json[r'suggestedConfidence']}'),
      );
    }
    return null;
  }

  static List<DeskUnplacedPaper> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUnplacedPaper>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUnplacedPaper.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUnplacedPaper> mapFromJson(dynamic json) {
    final map = <String, DeskUnplacedPaper>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUnplacedPaper.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUnplacedPaper-objects as value to a dart map
  static Map<String, List<DeskUnplacedPaper>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUnplacedPaper>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUnplacedPaper.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'url',
    'sourceId',
    'title',
    'linkText',
    'examCode',
    'kind',
    'year',
    'suggestedExam',
    'suggestedConfidence',
  };
}

