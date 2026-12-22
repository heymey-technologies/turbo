//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class PaperQuestionKind {
  /// Instantiate a new enum with the provided [value].
  const PaperQuestionKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const singleChoice = PaperQuestionKind._(r'single_choice');
  static const descriptive = PaperQuestionKind._(r'descriptive');

  /// List of all possible values in this [enum][PaperQuestionKind].
  static const values = <PaperQuestionKind>[
    singleChoice,
    descriptive,
  ];

  static PaperQuestionKind? fromJson(dynamic value) => PaperQuestionKindTypeTransformer().decode(value);

  static List<PaperQuestionKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestionKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestionKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperQuestionKind] to String,
/// and [decode] dynamic data back to [PaperQuestionKind].
class PaperQuestionKindTypeTransformer {
  factory PaperQuestionKindTypeTransformer() => _instance ??= const PaperQuestionKindTypeTransformer._();

  const PaperQuestionKindTypeTransformer._();

  String encode(PaperQuestionKind data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperQuestionKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperQuestionKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'single_choice': return PaperQuestionKind.singleChoice;
        case r'descriptive': return PaperQuestionKind.descriptive;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperQuestionKindTypeTransformer] instance.
  static PaperQuestionKindTypeTransformer? _instance;
}

