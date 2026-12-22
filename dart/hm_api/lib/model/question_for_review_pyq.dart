//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QuestionForReviewPyq {
  /// Returns a new [QuestionForReviewPyq] instance.
  QuestionForReviewPyq({
    required this.examCode,
    required this.paperCode,
    required this.year,
    required this.number,
  });

  String? examCode;

  String? paperCode;

  int? year;

  int? number;

  @override
  bool operator ==(Object other) => identical(this, other) || other is QuestionForReviewPyq &&
    other.examCode == examCode &&
    other.paperCode == paperCode &&
    other.year == year &&
    other.number == number;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode == null ? 0 : examCode!.hashCode) +
    (paperCode == null ? 0 : paperCode!.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (number == null ? 0 : number!.hashCode);

  @override
  String toString() => 'QuestionForReviewPyq[examCode=$examCode, paperCode=$paperCode, year=$year, number=$number]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.examCode != null) {
      json[r'examCode'] = this.examCode;
    } else {
      json[r'examCode'] = null;
    }
    if (this.paperCode != null) {
      json[r'paperCode'] = this.paperCode;
    } else {
      json[r'paperCode'] = null;
    }
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
    if (this.number != null) {
      json[r'number'] = this.number;
    } else {
      json[r'number'] = null;
    }
    return json;
  }

  /// Returns a new [QuestionForReviewPyq] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static QuestionForReviewPyq? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "QuestionForReviewPyq[$key]" is missing from JSON.');
        });
        return true;
      }());

      return QuestionForReviewPyq(
        examCode: mapValueOfType<String>(json, r'examCode'),
        paperCode: mapValueOfType<String>(json, r'paperCode'),
        year: mapValueOfType<int>(json, r'year'),
        number: mapValueOfType<int>(json, r'number'),
      );
    }
    return null;
  }

  static List<QuestionForReviewPyq> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionForReviewPyq>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionForReviewPyq.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, QuestionForReviewPyq> mapFromJson(dynamic json) {
    final map = <String, QuestionForReviewPyq>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = QuestionForReviewPyq.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of QuestionForReviewPyq-objects as value to a dart map
  static Map<String, List<QuestionForReviewPyq>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<QuestionForReviewPyq>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = QuestionForReviewPyq.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'paperCode',
    'year',
    'number',
  };
}

