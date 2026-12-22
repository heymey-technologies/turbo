//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class BulkQuestionAction {
  /// Instantiate a new enum with the provided [value].
  const BulkQuestionAction._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const verify = BulkQuestionAction._(r'verify');
  static const reject = BulkQuestionAction._(r'reject');
  static const retrack = BulkQuestionAction._(r'retrack');

  /// List of all possible values in this [enum][BulkQuestionAction].
  static const values = <BulkQuestionAction>[
    verify,
    reject,
    retrack,
  ];

  static BulkQuestionAction? fromJson(dynamic value) => BulkQuestionActionTypeTransformer().decode(value);

  static List<BulkQuestionAction> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BulkQuestionAction>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BulkQuestionAction.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [BulkQuestionAction] to String,
/// and [decode] dynamic data back to [BulkQuestionAction].
class BulkQuestionActionTypeTransformer {
  factory BulkQuestionActionTypeTransformer() => _instance ??= const BulkQuestionActionTypeTransformer._();

  const BulkQuestionActionTypeTransformer._();

  String encode(BulkQuestionAction data) => data.value;

  /// Decodes a [dynamic value][data] to a BulkQuestionAction.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  BulkQuestionAction? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'verify': return BulkQuestionAction.verify;
        case r'reject': return BulkQuestionAction.reject;
        case r'retrack': return BulkQuestionAction.retrack;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [BulkQuestionActionTypeTransformer] instance.
  static BulkQuestionActionTypeTransformer? _instance;
}

