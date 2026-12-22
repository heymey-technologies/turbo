//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class DeskQuestionStatus {
  /// Instantiate a new enum with the provided [value].
  const DeskQuestionStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const draft = DeskQuestionStatus._(r'draft');
  static const inReview = DeskQuestionStatus._(r'in_review');
  static const published = DeskQuestionStatus._(r'published');
  static const retired = DeskQuestionStatus._(r'retired');

  /// List of all possible values in this [enum][DeskQuestionStatus].
  static const values = <DeskQuestionStatus>[
    draft,
    inReview,
    published,
    retired,
  ];

  static DeskQuestionStatus? fromJson(dynamic value) => DeskQuestionStatusTypeTransformer().decode(value);

  static List<DeskQuestionStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskQuestionStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskQuestionStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskQuestionStatus] to String,
/// and [decode] dynamic data back to [DeskQuestionStatus].
class DeskQuestionStatusTypeTransformer {
  factory DeskQuestionStatusTypeTransformer() => _instance ??= const DeskQuestionStatusTypeTransformer._();

  const DeskQuestionStatusTypeTransformer._();

  String encode(DeskQuestionStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskQuestionStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskQuestionStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'draft': return DeskQuestionStatus.draft;
        case r'in_review': return DeskQuestionStatus.inReview;
        case r'published': return DeskQuestionStatus.published;
        case r'retired': return DeskQuestionStatus.retired;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskQuestionStatusTypeTransformer] instance.
  static DeskQuestionStatusTypeTransformer? _instance;
}

