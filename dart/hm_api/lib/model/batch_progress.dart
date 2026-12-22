//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BatchProgress {
  /// Returns a new [BatchProgress] instance.
  BatchProgress({
    required this.batchId,
    required this.batchName,
    required this.weekFrom,
    required this.weekTo,
    required this.learners,
    required this.activeLearners,
    required this.studyHoursWeek,
    required this.lampsLit,
    required this.mockAveragePercent,
    this.rows = const [],
  });

  String batchId;

  String batchName;

  DateTime weekFrom;

  DateTime weekTo;

  int learners;

  int activeLearners;

  num studyHoursWeek;

  int lampsLit;

  num? mockAveragePercent;

  List<BatchProgressRow> rows;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BatchProgress &&
    other.batchId == batchId &&
    other.batchName == batchName &&
    other.weekFrom == weekFrom &&
    other.weekTo == weekTo &&
    other.learners == learners &&
    other.activeLearners == activeLearners &&
    other.studyHoursWeek == studyHoursWeek &&
    other.lampsLit == lampsLit &&
    other.mockAveragePercent == mockAveragePercent &&
    _deepEquality.equals(other.rows, rows);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (batchId.hashCode) +
    (batchName.hashCode) +
    (weekFrom.hashCode) +
    (weekTo.hashCode) +
    (learners.hashCode) +
    (activeLearners.hashCode) +
    (studyHoursWeek.hashCode) +
    (lampsLit.hashCode) +
    (mockAveragePercent == null ? 0 : mockAveragePercent!.hashCode) +
    (rows.hashCode);

  @override
  String toString() => 'BatchProgress[batchId=$batchId, batchName=$batchName, weekFrom=$weekFrom, weekTo=$weekTo, learners=$learners, activeLearners=$activeLearners, studyHoursWeek=$studyHoursWeek, lampsLit=$lampsLit, mockAveragePercent=$mockAveragePercent, rows=$rows]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'batchId'] = this.batchId;
      json[r'batchName'] = this.batchName;
      json[r'weekFrom'] = this.weekFrom.toUtc().toIso8601String();
      json[r'weekTo'] = this.weekTo.toUtc().toIso8601String();
      json[r'learners'] = this.learners;
      json[r'activeLearners'] = this.activeLearners;
      json[r'studyHoursWeek'] = this.studyHoursWeek;
      json[r'lampsLit'] = this.lampsLit;
    if (this.mockAveragePercent != null) {
      json[r'mockAveragePercent'] = this.mockAveragePercent;
    } else {
      json[r'mockAveragePercent'] = null;
    }
      json[r'rows'] = this.rows;
    return json;
  }

  /// Returns a new [BatchProgress] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BatchProgress? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BatchProgress[$key]" is missing from JSON.');
        });
        assert(json[r'batchId'] != null, 'Required key "BatchProgress[batchId]" has a null value in JSON.');
        assert(json[r'batchName'] != null, 'Required key "BatchProgress[batchName]" has a null value in JSON.');
        assert(json[r'weekFrom'] != null, 'Required key "BatchProgress[weekFrom]" has a null value in JSON.');
        assert(json[r'weekTo'] != null, 'Required key "BatchProgress[weekTo]" has a null value in JSON.');
        assert(json[r'learners'] != null, 'Required key "BatchProgress[learners]" has a null value in JSON.');
        assert(json[r'activeLearners'] != null, 'Required key "BatchProgress[activeLearners]" has a null value in JSON.');
        assert(json[r'studyHoursWeek'] != null, 'Required key "BatchProgress[studyHoursWeek]" has a null value in JSON.');
        assert(json[r'lampsLit'] != null, 'Required key "BatchProgress[lampsLit]" has a null value in JSON.');
        assert(json[r'rows'] != null, 'Required key "BatchProgress[rows]" has a null value in JSON.');
        return true;
      }());

      return BatchProgress(
        batchId: mapValueOfType<String>(json, r'batchId')!,
        batchName: mapValueOfType<String>(json, r'batchName')!,
        weekFrom: mapDateTime(json, r'weekFrom', r'')!,
        weekTo: mapDateTime(json, r'weekTo', r'')!,
        learners: mapValueOfType<int>(json, r'learners')!,
        activeLearners: mapValueOfType<int>(json, r'activeLearners')!,
        studyHoursWeek: num.parse('${json[r'studyHoursWeek']}'),
        lampsLit: mapValueOfType<int>(json, r'lampsLit')!,
        mockAveragePercent: json[r'mockAveragePercent'] == null
            ? null
            : num.parse('${json[r'mockAveragePercent']}'),
        rows: BatchProgressRow.listFromJson(json[r'rows']),
      );
    }
    return null;
  }

  static List<BatchProgress> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BatchProgress>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BatchProgress.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BatchProgress> mapFromJson(dynamic json) {
    final map = <String, BatchProgress>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BatchProgress.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BatchProgress-objects as value to a dart map
  static Map<String, List<BatchProgress>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BatchProgress>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BatchProgress.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'batchId',
    'batchName',
    'weekFrom',
    'weekTo',
    'learners',
    'activeLearners',
    'studyHoursWeek',
    'lampsLit',
    'mockAveragePercent',
    'rows',
  };
}

