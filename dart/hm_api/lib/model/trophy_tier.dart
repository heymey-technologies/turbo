//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class TrophyTier {
  /// Instantiate a new enum with the provided [value].
  const TrophyTier._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const bronze = TrophyTier._(r'bronze');
  static const silver = TrophyTier._(r'silver');
  static const gold = TrophyTier._(r'gold');

  /// List of all possible values in this [enum][TrophyTier].
  static const values = <TrophyTier>[
    bronze,
    silver,
    gold,
  ];

  static TrophyTier? fromJson(dynamic value) => TrophyTierTypeTransformer().decode(value);

  static List<TrophyTier> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TrophyTier>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TrophyTier.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [TrophyTier] to String,
/// and [decode] dynamic data back to [TrophyTier].
class TrophyTierTypeTransformer {
  factory TrophyTierTypeTransformer() => _instance ??= const TrophyTierTypeTransformer._();

  const TrophyTierTypeTransformer._();

  String encode(TrophyTier data) => data.value;

  /// Decodes a [dynamic value][data] to a TrophyTier.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  TrophyTier? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'bronze': return TrophyTier.bronze;
        case r'silver': return TrophyTier.silver;
        case r'gold': return TrophyTier.gold;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [TrophyTierTypeTransformer] instance.
  static TrophyTierTypeTransformer? _instance;
}

