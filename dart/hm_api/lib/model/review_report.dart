//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReviewReport {
  /// Returns a new [ReviewReport] instance.
  ReviewReport({
    required this.id,
    required this.questionId,
    required this.questionVersion,
    required this.reason,
    required this.note,
    required this.status,
    required this.createdAt,
    required this.stem,
  });

  String id;

  String questionId;

  int questionVersion;

  String reason;

  String? note;

  String status;

  DateTime createdAt;

  String? stem;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReviewReport &&
    other.id == id &&
    other.questionId == questionId &&
    other.questionVersion == questionVersion &&
    other.reason == reason &&
    other.note == note &&
    other.status == status &&
    other.createdAt == createdAt &&
    other.stem == stem;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (questionId.hashCode) +
    (questionVersion.hashCode) +
    (reason.hashCode) +
    (note == null ? 0 : note!.hashCode) +
    (status.hashCode) +
    (createdAt.hashCode) +
    (stem == null ? 0 : stem!.hashCode);

  @override
  String toString() => 'ReviewReport[id=$id, questionId=$questionId, questionVersion=$questionVersion, reason=$reason, note=$note, status=$status, createdAt=$createdAt, stem=$stem]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'questionId'] = this.questionId;
      json[r'questionVersion'] = this.questionVersion;
      json[r'reason'] = this.reason;
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
      json[r'status'] = this.status;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.stem != null) {
      json[r'stem'] = this.stem;
    } else {
      json[r'stem'] = null;
    }
    return json;
  }

  /// Returns a new [ReviewReport] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReviewReport? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReviewReport[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ReviewReport[id]" has a null value in JSON.');
        assert(json[r'questionId'] != null, 'Required key "ReviewReport[questionId]" has a null value in JSON.');
        assert(json[r'questionVersion'] != null, 'Required key "ReviewReport[questionVersion]" has a null value in JSON.');
        assert(json[r'reason'] != null, 'Required key "ReviewReport[reason]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "ReviewReport[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "ReviewReport[createdAt]" has a null value in JSON.');
        return true;
      }());

      return ReviewReport(
        id: mapValueOfType<String>(json, r'id')!,
        questionId: mapValueOfType<String>(json, r'questionId')!,
        questionVersion: mapValueOfType<int>(json, r'questionVersion')!,
        reason: mapValueOfType<String>(json, r'reason')!,
        note: mapValueOfType<String>(json, r'note'),
        status: mapValueOfType<String>(json, r'status')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        stem: mapValueOfType<String>(json, r'stem'),
      );
    }
    return null;
  }

  static List<ReviewReport> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReviewReport>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReviewReport.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReviewReport> mapFromJson(dynamic json) {
    final map = <String, ReviewReport>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReviewReport.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReviewReport-objects as value to a dart map
  static Map<String, List<ReviewReport>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReviewReport>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReviewReport.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'questionId',
    'questionVersion',
    'reason',
    'note',
    'status',
    'createdAt',
    'stem',
  };
}

