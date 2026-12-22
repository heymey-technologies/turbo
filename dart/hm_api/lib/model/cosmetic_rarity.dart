//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class CosmeticRarity {
  /// Instantiate a new enum with the provided [value].
  const CosmeticRarity._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const common = CosmeticRarity._(r'common');
  static const rare = CosmeticRarity._(r'rare');
  static const epic = CosmeticRarity._(r'epic');
  static const legendary = CosmeticRarity._(r'legendary');

  /// List of all possible values in this [enum][CosmeticRarity].
  static const values = <CosmeticRarity>[
    common,
    rare,
    epic,
    legendary,
  ];

  static CosmeticRarity? fromJson(dynamic value) => CosmeticRarityTypeTransformer().decode(value);

  static List<CosmeticRarity> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CosmeticRarity>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CosmeticRarity.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CosmeticRarity] to String,
/// and [decode] dynamic data back to [CosmeticRarity].
class CosmeticRarityTypeTransformer {
  factory CosmeticRarityTypeTransformer() => _instance ??= const CosmeticRarityTypeTransformer._();

  const CosmeticRarityTypeTransformer._();

  String encode(CosmeticRarity data) => data.value;

  /// Decodes a [dynamic value][data] to a CosmeticRarity.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CosmeticRarity? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'common': return CosmeticRarity.common;
        case r'rare': return CosmeticRarity.rare;
        case r'epic': return CosmeticRarity.epic;
        case r'legendary': return CosmeticRarity.legendary;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CosmeticRarityTypeTransformer] instance.
  static CosmeticRarityTypeTransformer? _instance;
}

