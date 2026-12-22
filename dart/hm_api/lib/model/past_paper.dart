//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PastPaper {
  /// Returns a new [PastPaper] instance.
  PastPaper({
    required this.id,
    required this.examCode,
    required this.title,
    required this.year,
    required this.kind,
    required this.language,
    required this.sourceUrl,
    required this.fileUrl,
    required this.bytes,
    required this.status,
    required this.fetchedAt,
    this.reviewedAt,
  });

  String id;

  String examCode;

  String title;

  int? year;

  String kind;

  String? language;

  String sourceUrl;

  String fileUrl;

  int bytes;

  String status;

  DateTime fetchedAt;

  DateTime? reviewedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PastPaper &&
    other.id == id &&
    other.examCode == examCode &&
    other.title == title &&
    other.year == year &&
    other.kind == kind &&
    other.language == language &&
    other.sourceUrl == sourceUrl &&
    other.fileUrl == fileUrl &&
    other.bytes == bytes &&
    other.status == status &&
    other.fetchedAt == fetchedAt &&
    other.reviewedAt == reviewedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (examCode.hashCode) +
    (title.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (kind.hashCode) +
    (language == null ? 0 : language!.hashCode) +
    (sourceUrl.hashCode) +
    (fileUrl.hashCode) +
    (bytes.hashCode) +
    (status.hashCode) +
    (fetchedAt.hashCode) +
    (reviewedAt == null ? 0 : reviewedAt!.hashCode);

  @override
  String toString() => 'PastPaper[id=$id, examCode=$examCode, title=$title, year=$year, kind=$kind, language=$language, sourceUrl=$sourceUrl, fileUrl=$fileUrl, bytes=$bytes, status=$status, fetchedAt=$fetchedAt, reviewedAt=$reviewedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'examCode'] = this.examCode;
      json[r'title'] = this.title;
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
      json[r'kind'] = this.kind;
    if (this.language != null) {
      json[r'language'] = this.language;
    } else {
      json[r'language'] = null;
    }
      json[r'sourceUrl'] = this.sourceUrl;
      json[r'fileUrl'] = this.fileUrl;
      json[r'bytes'] = this.bytes;
      json[r'status'] = this.status;
      json[r'fetchedAt'] = this.fetchedAt.toUtc().toIso8601String();
    if (this.reviewedAt != null) {
      json[r'reviewedAt'] = this.reviewedAt!.toUtc().toIso8601String();
    } else {
      json[r'reviewedAt'] = null;
    }
    return json;
  }

  /// Returns a new [PastPaper] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PastPaper? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PastPaper[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "PastPaper[id]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "PastPaper[examCode]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "PastPaper[title]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "PastPaper[kind]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "PastPaper[sourceUrl]" has a null value in JSON.');
        assert(json[r'fileUrl'] != null, 'Required key "PastPaper[fileUrl]" has a null value in JSON.');
        assert(json[r'bytes'] != null, 'Required key "PastPaper[bytes]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "PastPaper[status]" has a null value in JSON.');
        assert(json[r'fetchedAt'] != null, 'Required key "PastPaper[fetchedAt]" has a null value in JSON.');
        return true;
      }());

      return PastPaper(
        id: mapValueOfType<String>(json, r'id')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        title: mapValueOfType<String>(json, r'title')!,
        year: mapValueOfType<int>(json, r'year'),
        kind: mapValueOfType<String>(json, r'kind')!,
        language: mapValueOfType<String>(json, r'language'),
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
        fileUrl: mapValueOfType<String>(json, r'fileUrl')!,
        bytes: mapValueOfType<int>(json, r'bytes')!,
        status: mapValueOfType<String>(json, r'status')!,
        fetchedAt: mapDateTime(json, r'fetchedAt', r'')!,
        reviewedAt: mapDateTime(json, r'reviewedAt', r''),
      );
    }
    return null;
  }

  static List<PastPaper> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PastPaper>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PastPaper.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PastPaper> mapFromJson(dynamic json) {
    final map = <String, PastPaper>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PastPaper.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PastPaper-objects as value to a dart map
  static Map<String, List<PastPaper>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PastPaper>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PastPaper.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'examCode',
    'title',
    'year',
    'kind',
    'language',
    'sourceUrl',
    'fileUrl',
    'bytes',
    'status',
    'fetchedAt',
  };
}

