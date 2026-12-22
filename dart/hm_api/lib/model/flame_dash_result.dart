//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashResult {
  /// Returns a new [FlameDashResult] instance.
  FlameDashResult({
    required this.practice,
    required this.score,
    required this.correctCount,
    required this.totalGates,
    required this.accuracyPercent,
    required this.bestCombo,
    required this.pointsAwarded,
    required this.notCounted,
    this.review = const [],
    this.board = const [],
  });

  bool practice;

  /// Minimum value: 0
  int score;

  /// Minimum value: 0
  int correctCount;

  /// Minimum value: 0
  int totalGates;

  /// Minimum value: 0
  /// Maximum value: 100
  int accuracyPercent;

  /// Minimum value: 0
  int bestCombo;

  /// Minimum value: 0
  int pointsAwarded;

  bool notCounted;

  List<FlameDashReview> review;

  List<FlameDashBoardRow> board;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashResult &&
    other.practice == practice &&
    other.score == score &&
    other.correctCount == correctCount &&
    other.totalGates == totalGates &&
    other.accuracyPercent == accuracyPercent &&
    other.bestCombo == bestCombo &&
    other.pointsAwarded == pointsAwarded &&
    other.notCounted == notCounted &&
    _deepEquality.equals(other.review, review) &&
    _deepEquality.equals(other.board, board);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (practice.hashCode) +
    (score.hashCode) +
    (correctCount.hashCode) +
    (totalGates.hashCode) +
    (accuracyPercent.hashCode) +
    (bestCombo.hashCode) +
    (pointsAwarded.hashCode) +
    (notCounted.hashCode) +
    (review.hashCode) +
    (board.hashCode);

  @override
  String toString() => 'FlameDashResult[practice=$practice, score=$score, correctCount=$correctCount, totalGates=$totalGates, accuracyPercent=$accuracyPercent, bestCombo=$bestCombo, pointsAwarded=$pointsAwarded, notCounted=$notCounted, review=$review, board=$board]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'practice'] = this.practice;
      json[r'score'] = this.score;
      json[r'correctCount'] = this.correctCount;
      json[r'totalGates'] = this.totalGates;
      json[r'accuracyPercent'] = this.accuracyPercent;
      json[r'bestCombo'] = this.bestCombo;
      json[r'pointsAwarded'] = this.pointsAwarded;
      json[r'notCounted'] = this.notCounted;
      json[r'review'] = this.review;
      json[r'board'] = this.board;
    return json;
  }

  /// Returns a new [FlameDashResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashResult[$key]" is missing from JSON.');
        });
        assert(json[r'practice'] != null, 'Required key "FlameDashResult[practice]" has a null value in JSON.');
        assert(json[r'score'] != null, 'Required key "FlameDashResult[score]" has a null value in JSON.');
        assert(json[r'correctCount'] != null, 'Required key "FlameDashResult[correctCount]" has a null value in JSON.');
        assert(json[r'totalGates'] != null, 'Required key "FlameDashResult[totalGates]" has a null value in JSON.');
        assert(json[r'accuracyPercent'] != null, 'Required key "FlameDashResult[accuracyPercent]" has a null value in JSON.');
        assert(json[r'bestCombo'] != null, 'Required key "FlameDashResult[bestCombo]" has a null value in JSON.');
        assert(json[r'pointsAwarded'] != null, 'Required key "FlameDashResult[pointsAwarded]" has a null value in JSON.');
        assert(json[r'notCounted'] != null, 'Required key "FlameDashResult[notCounted]" has a null value in JSON.');
        assert(json[r'review'] != null, 'Required key "FlameDashResult[review]" has a null value in JSON.');
        assert(json[r'board'] != null, 'Required key "FlameDashResult[board]" has a null value in JSON.');
        return true;
      }());

      return FlameDashResult(
        practice: mapValueOfType<bool>(json, r'practice')!,
        score: mapValueOfType<int>(json, r'score')!,
        correctCount: mapValueOfType<int>(json, r'correctCount')!,
        totalGates: mapValueOfType<int>(json, r'totalGates')!,
        accuracyPercent: mapValueOfType<int>(json, r'accuracyPercent')!,
        bestCombo: mapValueOfType<int>(json, r'bestCombo')!,
        pointsAwarded: mapValueOfType<int>(json, r'pointsAwarded')!,
        notCounted: mapValueOfType<bool>(json, r'notCounted')!,
        review: FlameDashReview.listFromJson(json[r'review']),
        board: FlameDashBoardRow.listFromJson(json[r'board']),
      );
    }
    return null;
  }

  static List<FlameDashResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashResult> mapFromJson(dynamic json) {
    final map = <String, FlameDashResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashResult-objects as value to a dart map
  static Map<String, List<FlameDashResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'practice',
    'score',
    'correctCount',
    'totalGates',
    'accuracyPercent',
    'bestCombo',
    'pointsAwarded',
    'notCounted',
    'review',
    'board',
  };
}

