//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class NextActionKind {
  /// Instantiate a new enum with the provided [value].
  const NextActionKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const mockResume = NextActionKind._(r'mock_resume');
  static const litCheck = NextActionKind._(r'lit_check');
  static const recall = NextActionKind._(r'recall');
  static const planStep = NextActionKind._(r'plan_step');
  static const weakTopic = NextActionKind._(r'weak_topic');
  static const firstLesson = NextActionKind._(r'first_lesson');
  static const studyMap = NextActionKind._(r'study_map');
  static const quickQuiz = NextActionKind._(r'quick_quiz');

  /// List of all possible values in this [enum][NextActionKind].
  static const values = <NextActionKind>[
    mockResume,
    litCheck,
    recall,
    planStep,
    weakTopic,
    firstLesson,
    studyMap,
    quickQuiz,
  ];

  static NextActionKind? fromJson(dynamic value) => NextActionKindTypeTransformer().decode(value);

  static List<NextActionKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NextActionKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NextActionKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [NextActionKind] to String,
/// and [decode] dynamic data back to [NextActionKind].
class NextActionKindTypeTransformer {
  factory NextActionKindTypeTransformer() => _instance ??= const NextActionKindTypeTransformer._();

  const NextActionKindTypeTransformer._();

  String encode(NextActionKind data) => data.value;

  /// Decodes a [dynamic value][data] to a NextActionKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  NextActionKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'mock_resume': return NextActionKind.mockResume;
        case r'lit_check': return NextActionKind.litCheck;
        case r'recall': return NextActionKind.recall;
        case r'plan_step': return NextActionKind.planStep;
        case r'weak_topic': return NextActionKind.weakTopic;
        case r'first_lesson': return NextActionKind.firstLesson;
        case r'study_map': return NextActionKind.studyMap;
        case r'quick_quiz': return NextActionKind.quickQuiz;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [NextActionKindTypeTransformer] instance.
  static NextActionKindTypeTransformer? _instance;
}

