//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QuestionTime {
  /// Returns a new [QuestionTime] instance.
  QuestionTime({
    required this.questionId,
    required this.seconds,
    required this.outcome,
  });

  String questionId;

  /// Minimum value: 0
  int seconds;

  QuestionTimeOutcomeEnum outcome;

  @override
  bool operator ==(Object other) => identical(this, other) || other is QuestionTime &&
    other.questionId == questionId &&
    other.seconds == seconds &&
    other.outcome == outcome;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (questionId.hashCode) +
    (seconds.hashCode) +
    (outcome.hashCode);

  @override
  String toString() => 'QuestionTime[questionId=$questionId, seconds=$seconds, outcome=$outcome]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'questionId'] = this.questionId;
      json[r'seconds'] = this.seconds;
      json[r'outcome'] = this.outcome;
    return json;
  }

  /// Returns a new [QuestionTime] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static QuestionTime? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "QuestionTime[$key]" is missing from JSON.');
        });
        assert(json[r'questionId'] != null, 'Required key "QuestionTime[questionId]" has a null value in JSON.');
        assert(json[r'seconds'] != null, 'Required key "QuestionTime[seconds]" has a null value in JSON.');
        assert(json[r'outcome'] != null, 'Required key "QuestionTime[outcome]" has a null value in JSON.');
        return true;
      }());

      return QuestionTime(
        questionId: mapValueOfType<String>(json, r'questionId')!,
        seconds: mapValueOfType<int>(json, r'seconds')!,
        outcome: QuestionTimeOutcomeEnum.fromJson(json[r'outcome'])!,
      );
    }
    return null;
  }

  static List<QuestionTime> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionTime>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionTime.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, QuestionTime> mapFromJson(dynamic json) {
    final map = <String, QuestionTime>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = QuestionTime.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of QuestionTime-objects as value to a dart map
  static Map<String, List<QuestionTime>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<QuestionTime>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = QuestionTime.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'questionId',
    'seconds',
    'outcome',
  };
}


class QuestionTimeOutcomeEnum {
  /// Instantiate a new enum with the provided [value].
  const QuestionTimeOutcomeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const correct = QuestionTimeOutcomeEnum._(r'correct');
  static const wrong = QuestionTimeOutcomeEnum._(r'wrong');
  static const unanswered = QuestionTimeOutcomeEnum._(r'unanswered');

  /// List of all possible values in this [enum][QuestionTimeOutcomeEnum].
  static const values = <QuestionTimeOutcomeEnum>[
    correct,
    wrong,
    unanswered,
  ];

  static QuestionTimeOutcomeEnum? fromJson(dynamic value) => QuestionTimeOutcomeEnumTypeTransformer().decode(value);

  static List<QuestionTimeOutcomeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionTimeOutcomeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionTimeOutcomeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [QuestionTimeOutcomeEnum] to String,
/// and [decode] dynamic data back to [QuestionTimeOutcomeEnum].
class QuestionTimeOutcomeEnumTypeTransformer {
  factory QuestionTimeOutcomeEnumTypeTransformer() => _instance ??= const QuestionTimeOutcomeEnumTypeTransformer._();

  const QuestionTimeOutcomeEnumTypeTransformer._();

  String encode(QuestionTimeOutcomeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a QuestionTimeOutcomeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  QuestionTimeOutcomeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'correct': return QuestionTimeOutcomeEnum.correct;
        case r'wrong': return QuestionTimeOutcomeEnum.wrong;
        case r'unanswered': return QuestionTimeOutcomeEnum.unanswered;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [QuestionTimeOutcomeEnumTypeTransformer] instance.
  static QuestionTimeOutcomeEnumTypeTransformer? _instance;
}


