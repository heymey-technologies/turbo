//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class PaperReviewState {
  /// Instantiate a new enum with the provided [value].
  const PaperReviewState._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const manual = PaperReviewState._(r'manual');
  static const autoChecked = PaperReviewState._(r'auto_checked');

  /// List of all possible values in this [enum][PaperReviewState].
  static const values = <PaperReviewState>[
    manual,
    autoChecked,
  ];

  static PaperReviewState? fromJson(dynamic value) => PaperReviewStateTypeTransformer().decode(value);

  static List<PaperReviewState> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperReviewState>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperReviewState.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperReviewState] to String,
/// and [decode] dynamic data back to [PaperReviewState].
class PaperReviewStateTypeTransformer {
  factory PaperReviewStateTypeTransformer() => _instance ??= const PaperReviewStateTypeTransformer._();

  const PaperReviewStateTypeTransformer._();

  String encode(PaperReviewState data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperReviewState.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperReviewState? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'manual': return PaperReviewState.manual;
        case r'auto_checked': return PaperReviewState.autoChecked;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperReviewStateTypeTransformer] instance.
  static PaperReviewStateTypeTransformer? _instance;
}

