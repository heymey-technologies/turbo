//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperReviewDuplicate {
  /// Returns a new [DeskPaperReviewDuplicate] instance.
  DeskPaperReviewDuplicate({
    required this.ofId,
    required this.score,
  });

  String ofId;

  num? score;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperReviewDuplicate &&
    other.ofId == ofId &&
    other.score == score;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ofId.hashCode) +
    (score == null ? 0 : score!.hashCode);

  @override
  String toString() => 'DeskPaperReviewDuplicate[ofId=$ofId, score=$score]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ofId'] = this.ofId;
    if (this.score != null) {
      json[r'score'] = this.score;
    } else {
      json[r'score'] = null;
    }
    return json;
  }

  /// Returns a new [DeskPaperReviewDuplicate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperReviewDuplicate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperReviewDuplicate[$key]" is missing from JSON.');
        });
        assert(json[r'ofId'] != null, 'Required key "DeskPaperReviewDuplicate[ofId]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperReviewDuplicate(
        ofId: mapValueOfType<String>(json, r'ofId')!,
        score: json[r'score'] == null
            ? null
            : num.parse('${json[r'score']}'),
      );
    }
    return null;
  }

  static List<DeskPaperReviewDuplicate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReviewDuplicate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReviewDuplicate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperReviewDuplicate> mapFromJson(dynamic json) {
    final map = <String, DeskPaperReviewDuplicate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperReviewDuplicate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperReviewDuplicate-objects as value to a dart map
  static Map<String, List<DeskPaperReviewDuplicate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperReviewDuplicate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperReviewDuplicate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ofId',
    'score',
  };
}

