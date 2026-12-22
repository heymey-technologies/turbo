//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperReviewPaper {
  /// Returns a new [DeskPaperReviewPaper] instance.
  DeskPaperReviewPaper({
    required this.id,
    required this.status,
    required this.hasTextLayer,
    required this.parseConfidence,
    required this.questionCount,
    required this.expectedCount,
    this.flags = const [],
    required this.stages,
  });

  String id;

  String status;

  bool? hasTextLayer;

  num? parseConfidence;

  int questionCount;

  int expectedCount;

  List<String> flags;

  DeskPaperReviewPaperStages stages;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperReviewPaper &&
    other.id == id &&
    other.status == status &&
    other.hasTextLayer == hasTextLayer &&
    other.parseConfidence == parseConfidence &&
    other.questionCount == questionCount &&
    other.expectedCount == expectedCount &&
    _deepEquality.equals(other.flags, flags) &&
    other.stages == stages;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (status.hashCode) +
    (hasTextLayer == null ? 0 : hasTextLayer!.hashCode) +
    (parseConfidence == null ? 0 : parseConfidence!.hashCode) +
    (questionCount.hashCode) +
    (expectedCount.hashCode) +
    (flags.hashCode) +
    (stages.hashCode);

  @override
  String toString() => 'DeskPaperReviewPaper[id=$id, status=$status, hasTextLayer=$hasTextLayer, parseConfidence=$parseConfidence, questionCount=$questionCount, expectedCount=$expectedCount, flags=$flags, stages=$stages]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'status'] = this.status;
    if (this.hasTextLayer != null) {
      json[r'hasTextLayer'] = this.hasTextLayer;
    } else {
      json[r'hasTextLayer'] = null;
    }
    if (this.parseConfidence != null) {
      json[r'parseConfidence'] = this.parseConfidence;
    } else {
      json[r'parseConfidence'] = null;
    }
      json[r'questionCount'] = this.questionCount;
      json[r'expectedCount'] = this.expectedCount;
      json[r'flags'] = this.flags;
      json[r'stages'] = this.stages;
    return json;
  }

  /// Returns a new [DeskPaperReviewPaper] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperReviewPaper? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperReviewPaper[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskPaperReviewPaper[id]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskPaperReviewPaper[status]" has a null value in JSON.');
        assert(json[r'questionCount'] != null, 'Required key "DeskPaperReviewPaper[questionCount]" has a null value in JSON.');
        assert(json[r'expectedCount'] != null, 'Required key "DeskPaperReviewPaper[expectedCount]" has a null value in JSON.');
        assert(json[r'flags'] != null, 'Required key "DeskPaperReviewPaper[flags]" has a null value in JSON.');
        assert(json[r'stages'] != null, 'Required key "DeskPaperReviewPaper[stages]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperReviewPaper(
        id: mapValueOfType<String>(json, r'id')!,
        status: mapValueOfType<String>(json, r'status')!,
        hasTextLayer: mapValueOfType<bool>(json, r'hasTextLayer'),
        parseConfidence: json[r'parseConfidence'] == null
            ? null
            : num.parse('${json[r'parseConfidence']}'),
        questionCount: mapValueOfType<int>(json, r'questionCount')!,
        expectedCount: mapValueOfType<int>(json, r'expectedCount')!,
        flags: json[r'flags'] is Iterable
            ? (json[r'flags'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        stages: DeskPaperReviewPaperStages.fromJson(json[r'stages'])!,
      );
    }
    return null;
  }

  static List<DeskPaperReviewPaper> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReviewPaper>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReviewPaper.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperReviewPaper> mapFromJson(dynamic json) {
    final map = <String, DeskPaperReviewPaper>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperReviewPaper.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperReviewPaper-objects as value to a dart map
  static Map<String, List<DeskPaperReviewPaper>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperReviewPaper>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperReviewPaper.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'status',
    'hasTextLayer',
    'parseConfidence',
    'questionCount',
    'expectedCount',
    'flags',
    'stages',
  };
}

