//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReviewSummary {
  /// Returns a new [ReviewSummary] instance.
  ReviewSummary({
    required this.questionsWaiting,
    required this.lessonsWaiting,
    required this.verifiedThisWeek,
    required this.rejectedTotal,
    required this.reportsOpen,
  });

  int questionsWaiting;

  int lessonsWaiting;

  int verifiedThisWeek;

  int rejectedTotal;

  int reportsOpen;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReviewSummary &&
    other.questionsWaiting == questionsWaiting &&
    other.lessonsWaiting == lessonsWaiting &&
    other.verifiedThisWeek == verifiedThisWeek &&
    other.rejectedTotal == rejectedTotal &&
    other.reportsOpen == reportsOpen;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (questionsWaiting.hashCode) +
    (lessonsWaiting.hashCode) +
    (verifiedThisWeek.hashCode) +
    (rejectedTotal.hashCode) +
    (reportsOpen.hashCode);

  @override
  String toString() => 'ReviewSummary[questionsWaiting=$questionsWaiting, lessonsWaiting=$lessonsWaiting, verifiedThisWeek=$verifiedThisWeek, rejectedTotal=$rejectedTotal, reportsOpen=$reportsOpen]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'questionsWaiting'] = this.questionsWaiting;
      json[r'lessonsWaiting'] = this.lessonsWaiting;
      json[r'verifiedThisWeek'] = this.verifiedThisWeek;
      json[r'rejectedTotal'] = this.rejectedTotal;
      json[r'reportsOpen'] = this.reportsOpen;
    return json;
  }

  /// Returns a new [ReviewSummary] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReviewSummary? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReviewSummary[$key]" is missing from JSON.');
        });
        assert(json[r'questionsWaiting'] != null, 'Required key "ReviewSummary[questionsWaiting]" has a null value in JSON.');
        assert(json[r'lessonsWaiting'] != null, 'Required key "ReviewSummary[lessonsWaiting]" has a null value in JSON.');
        assert(json[r'verifiedThisWeek'] != null, 'Required key "ReviewSummary[verifiedThisWeek]" has a null value in JSON.');
        assert(json[r'rejectedTotal'] != null, 'Required key "ReviewSummary[rejectedTotal]" has a null value in JSON.');
        assert(json[r'reportsOpen'] != null, 'Required key "ReviewSummary[reportsOpen]" has a null value in JSON.');
        return true;
      }());

      return ReviewSummary(
        questionsWaiting: mapValueOfType<int>(json, r'questionsWaiting')!,
        lessonsWaiting: mapValueOfType<int>(json, r'lessonsWaiting')!,
        verifiedThisWeek: mapValueOfType<int>(json, r'verifiedThisWeek')!,
        rejectedTotal: mapValueOfType<int>(json, r'rejectedTotal')!,
        reportsOpen: mapValueOfType<int>(json, r'reportsOpen')!,
      );
    }
    return null;
  }

  static List<ReviewSummary> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReviewSummary>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReviewSummary.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReviewSummary> mapFromJson(dynamic json) {
    final map = <String, ReviewSummary>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReviewSummary.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReviewSummary-objects as value to a dart map
  static Map<String, List<ReviewSummary>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReviewSummary>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReviewSummary.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'questionsWaiting',
    'lessonsWaiting',
    'verifiedThisWeek',
    'rejectedTotal',
    'reportsOpen',
  };
}

