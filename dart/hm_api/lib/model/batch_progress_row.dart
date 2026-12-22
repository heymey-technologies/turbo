//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BatchProgressRow {
  /// Returns a new [BatchProgressRow] instance.
  BatchProgressRow({
    required this.seatId,
    required this.displayName,
    required this.studyMinutesWeek,
    required this.lampsLit,
    required this.mocksTaken,
    required this.mockAveragePercent,
    required this.joinedAt,
  });

  String seatId;

  String displayName;

  int studyMinutesWeek;

  int lampsLit;

  int mocksTaken;

  num? mockAveragePercent;

  DateTime joinedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BatchProgressRow &&
    other.seatId == seatId &&
    other.displayName == displayName &&
    other.studyMinutesWeek == studyMinutesWeek &&
    other.lampsLit == lampsLit &&
    other.mocksTaken == mocksTaken &&
    other.mockAveragePercent == mockAveragePercent &&
    other.joinedAt == joinedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (seatId.hashCode) +
    (displayName.hashCode) +
    (studyMinutesWeek.hashCode) +
    (lampsLit.hashCode) +
    (mocksTaken.hashCode) +
    (mockAveragePercent == null ? 0 : mockAveragePercent!.hashCode) +
    (joinedAt.hashCode);

  @override
  String toString() => 'BatchProgressRow[seatId=$seatId, displayName=$displayName, studyMinutesWeek=$studyMinutesWeek, lampsLit=$lampsLit, mocksTaken=$mocksTaken, mockAveragePercent=$mockAveragePercent, joinedAt=$joinedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'seatId'] = this.seatId;
      json[r'displayName'] = this.displayName;
      json[r'studyMinutesWeek'] = this.studyMinutesWeek;
      json[r'lampsLit'] = this.lampsLit;
      json[r'mocksTaken'] = this.mocksTaken;
    if (this.mockAveragePercent != null) {
      json[r'mockAveragePercent'] = this.mockAveragePercent;
    } else {
      json[r'mockAveragePercent'] = null;
    }
      json[r'joinedAt'] = this.joinedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [BatchProgressRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BatchProgressRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BatchProgressRow[$key]" is missing from JSON.');
        });
        assert(json[r'seatId'] != null, 'Required key "BatchProgressRow[seatId]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "BatchProgressRow[displayName]" has a null value in JSON.');
        assert(json[r'studyMinutesWeek'] != null, 'Required key "BatchProgressRow[studyMinutesWeek]" has a null value in JSON.');
        assert(json[r'lampsLit'] != null, 'Required key "BatchProgressRow[lampsLit]" has a null value in JSON.');
        assert(json[r'mocksTaken'] != null, 'Required key "BatchProgressRow[mocksTaken]" has a null value in JSON.');
        assert(json[r'joinedAt'] != null, 'Required key "BatchProgressRow[joinedAt]" has a null value in JSON.');
        return true;
      }());

      return BatchProgressRow(
        seatId: mapValueOfType<String>(json, r'seatId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        studyMinutesWeek: mapValueOfType<int>(json, r'studyMinutesWeek')!,
        lampsLit: mapValueOfType<int>(json, r'lampsLit')!,
        mocksTaken: mapValueOfType<int>(json, r'mocksTaken')!,
        mockAveragePercent: json[r'mockAveragePercent'] == null
            ? null
            : num.parse('${json[r'mockAveragePercent']}'),
        joinedAt: mapDateTime(json, r'joinedAt', r'')!,
      );
    }
    return null;
  }

  static List<BatchProgressRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BatchProgressRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BatchProgressRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BatchProgressRow> mapFromJson(dynamic json) {
    final map = <String, BatchProgressRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BatchProgressRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BatchProgressRow-objects as value to a dart map
  static Map<String, List<BatchProgressRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BatchProgressRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BatchProgressRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'seatId',
    'displayName',
    'studyMinutesWeek',
    'lampsLit',
    'mocksTaken',
    'mockAveragePercent',
    'joinedAt',
  };
}

