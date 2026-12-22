//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AccuracyPoint {
  /// Returns a new [AccuracyPoint] instance.
  AccuracyPoint({
    required this.attemptId,
    required this.submittedAt,
    required this.accuracyPercent,
  });

  String attemptId;

  DateTime submittedAt;

  /// Minimum value: 0
  /// Maximum value: 100
  int accuracyPercent;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AccuracyPoint &&
    other.attemptId == attemptId &&
    other.submittedAt == submittedAt &&
    other.accuracyPercent == accuracyPercent;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (attemptId.hashCode) +
    (submittedAt.hashCode) +
    (accuracyPercent.hashCode);

  @override
  String toString() => 'AccuracyPoint[attemptId=$attemptId, submittedAt=$submittedAt, accuracyPercent=$accuracyPercent]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'attemptId'] = this.attemptId;
      json[r'submittedAt'] = this.submittedAt.toUtc().toIso8601String();
      json[r'accuracyPercent'] = this.accuracyPercent;
    return json;
  }

  /// Returns a new [AccuracyPoint] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AccuracyPoint? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AccuracyPoint[$key]" is missing from JSON.');
        });
        assert(json[r'attemptId'] != null, 'Required key "AccuracyPoint[attemptId]" has a null value in JSON.');
        assert(json[r'submittedAt'] != null, 'Required key "AccuracyPoint[submittedAt]" has a null value in JSON.');
        assert(json[r'accuracyPercent'] != null, 'Required key "AccuracyPoint[accuracyPercent]" has a null value in JSON.');
        return true;
      }());

      return AccuracyPoint(
        attemptId: mapValueOfType<String>(json, r'attemptId')!,
        submittedAt: mapDateTime(json, r'submittedAt', r'')!,
        accuracyPercent: mapValueOfType<int>(json, r'accuracyPercent')!,
      );
    }
    return null;
  }

  static List<AccuracyPoint> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AccuracyPoint>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AccuracyPoint.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AccuracyPoint> mapFromJson(dynamic json) {
    final map = <String, AccuracyPoint>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AccuracyPoint.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AccuracyPoint-objects as value to a dart map
  static Map<String, List<AccuracyPoint>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AccuracyPoint>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AccuracyPoint.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'attemptId',
    'submittedAt',
    'accuracyPercent',
  };
}

