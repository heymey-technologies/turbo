//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class PaperQuestionStatus {
  /// Instantiate a new enum with the provided [value].
  const PaperQuestionStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pending = PaperQuestionStatus._(r'pending');
  static const approved = PaperQuestionStatus._(r'approved');
  static const rejected = PaperQuestionStatus._(r'rejected');

  /// List of all possible values in this [enum][PaperQuestionStatus].
  static const values = <PaperQuestionStatus>[
    pending,
    approved,
    rejected,
  ];

  static PaperQuestionStatus? fromJson(dynamic value) => PaperQuestionStatusTypeTransformer().decode(value);

  static List<PaperQuestionStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestionStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestionStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperQuestionStatus] to String,
/// and [decode] dynamic data back to [PaperQuestionStatus].
class PaperQuestionStatusTypeTransformer {
  factory PaperQuestionStatusTypeTransformer() => _instance ??= const PaperQuestionStatusTypeTransformer._();

  const PaperQuestionStatusTypeTransformer._();

  String encode(PaperQuestionStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperQuestionStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperQuestionStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending': return PaperQuestionStatus.pending;
        case r'approved': return PaperQuestionStatus.approved;
        case r'rejected': return PaperQuestionStatus.rejected;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperQuestionStatusTypeTransformer] instance.
  static PaperQuestionStatusTypeTransformer? _instance;
}

