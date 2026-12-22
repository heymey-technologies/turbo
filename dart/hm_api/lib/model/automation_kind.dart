//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class AutomationKind {
  /// Instantiate a new enum with the provided [value].
  const AutomationKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const questionPublished = AutomationKind._(r'question_published');
  static const questionTakenDown = AutomationKind._(r'question_taken_down');
  static const alertPublished = AutomationKind._(r'alert_published');
  static const topicTagged = AutomationKind._(r'topic_tagged');
  static const paperPublished = AutomationKind._(r'paper_published');
  static const bulkTopicsPublished = AutomationKind._(r'bulk_topics_published');
  static const bulkLessonsPublished = AutomationKind._(r'bulk_lessons_published');
  static const bulkQuestionsPublished = AutomationKind._(r'bulk_questions_published');
  static const bulkPapersApproved = AutomationKind._(r'bulk_papers_approved');

  /// List of all possible values in this [enum][AutomationKind].
  static const values = <AutomationKind>[
    questionPublished,
    questionTakenDown,
    alertPublished,
    topicTagged,
    paperPublished,
    bulkTopicsPublished,
    bulkLessonsPublished,
    bulkQuestionsPublished,
    bulkPapersApproved,
  ];

  static AutomationKind? fromJson(dynamic value) => AutomationKindTypeTransformer().decode(value);

  static List<AutomationKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AutomationKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AutomationKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AutomationKind] to String,
/// and [decode] dynamic data back to [AutomationKind].
class AutomationKindTypeTransformer {
  factory AutomationKindTypeTransformer() => _instance ??= const AutomationKindTypeTransformer._();

  const AutomationKindTypeTransformer._();

  String encode(AutomationKind data) => data.value;

  /// Decodes a [dynamic value][data] to a AutomationKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AutomationKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'question_published': return AutomationKind.questionPublished;
        case r'question_taken_down': return AutomationKind.questionTakenDown;
        case r'alert_published': return AutomationKind.alertPublished;
        case r'topic_tagged': return AutomationKind.topicTagged;
        case r'paper_published': return AutomationKind.paperPublished;
        case r'bulk_topics_published': return AutomationKind.bulkTopicsPublished;
        case r'bulk_lessons_published': return AutomationKind.bulkLessonsPublished;
        case r'bulk_questions_published': return AutomationKind.bulkQuestionsPublished;
        case r'bulk_papers_approved': return AutomationKind.bulkPapersApproved;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AutomationKindTypeTransformer] instance.
  static AutomationKindTypeTransformer? _instance;
}

