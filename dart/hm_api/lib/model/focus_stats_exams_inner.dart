//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FocusStatsExamsInner {
  /// Returns a new [FocusStatsExamsInner] instance.
  FocusStatsExamsInner({
    required this.examCode,
    required this.examDate,
    required this.daysLeft,
    required this.isMain,
  });

  String examCode;

  String? examDate;

  int? daysLeft;

  bool isMain;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FocusStatsExamsInner &&
    other.examCode == examCode &&
    other.examDate == examDate &&
    other.daysLeft == daysLeft &&
    other.isMain == isMain;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (examDate == null ? 0 : examDate!.hashCode) +
    (daysLeft == null ? 0 : daysLeft!.hashCode) +
    (isMain.hashCode);

  @override
  String toString() => 'FocusStatsExamsInner[examCode=$examCode, examDate=$examDate, daysLeft=$daysLeft, isMain=$isMain]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
    if (this.examDate != null) {
      json[r'examDate'] = this.examDate;
    } else {
      json[r'examDate'] = null;
    }
    if (this.daysLeft != null) {
      json[r'daysLeft'] = this.daysLeft;
    } else {
      json[r'daysLeft'] = null;
    }
      json[r'isMain'] = this.isMain;
    return json;
  }

  /// Returns a new [FocusStatsExamsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FocusStatsExamsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FocusStatsExamsInner[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "FocusStatsExamsInner[examCode]" has a null value in JSON.');
        assert(json[r'isMain'] != null, 'Required key "FocusStatsExamsInner[isMain]" has a null value in JSON.');
        return true;
      }());

      return FocusStatsExamsInner(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        examDate: mapValueOfType<String>(json, r'examDate'),
        daysLeft: mapValueOfType<int>(json, r'daysLeft'),
        isMain: mapValueOfType<bool>(json, r'isMain')!,
      );
    }
    return null;
  }

  static List<FocusStatsExamsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FocusStatsExamsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FocusStatsExamsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FocusStatsExamsInner> mapFromJson(dynamic json) {
    final map = <String, FocusStatsExamsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FocusStatsExamsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FocusStatsExamsInner-objects as value to a dart map
  static Map<String, List<FocusStatsExamsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FocusStatsExamsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FocusStatsExamsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'examDate',
    'daysLeft',
    'isMain',
  };
}

