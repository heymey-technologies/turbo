//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class CosmeticUnlockRule {
  /// Instantiate a new enum with the provided [value].
  const CosmeticUnlockRule._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const free = CosmeticUnlockRule._(r'free');
  static const points = CosmeticUnlockRule._(r'points');
  static const xpLevel = CosmeticUnlockRule._(r'xp_level');
  static const trophy = CosmeticUnlockRule._(r'trophy');
  static const seasonPass = CosmeticUnlockRule._(r'season_pass');
  static const sparks = CosmeticUnlockRule._(r'sparks');

  /// List of all possible values in this [enum][CosmeticUnlockRule].
  static const values = <CosmeticUnlockRule>[
    free,
    points,
    xpLevel,
    trophy,
    seasonPass,
    sparks,
  ];

  static CosmeticUnlockRule? fromJson(dynamic value) => CosmeticUnlockRuleTypeTransformer().decode(value);

  static List<CosmeticUnlockRule> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CosmeticUnlockRule>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CosmeticUnlockRule.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CosmeticUnlockRule] to String,
/// and [decode] dynamic data back to [CosmeticUnlockRule].
class CosmeticUnlockRuleTypeTransformer {
  factory CosmeticUnlockRuleTypeTransformer() => _instance ??= const CosmeticUnlockRuleTypeTransformer._();

  const CosmeticUnlockRuleTypeTransformer._();

  String encode(CosmeticUnlockRule data) => data.value;

  /// Decodes a [dynamic value][data] to a CosmeticUnlockRule.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CosmeticUnlockRule? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'free': return CosmeticUnlockRule.free;
        case r'points': return CosmeticUnlockRule.points;
        case r'xp_level': return CosmeticUnlockRule.xpLevel;
        case r'trophy': return CosmeticUnlockRule.trophy;
        case r'season_pass': return CosmeticUnlockRule.seasonPass;
        case r'sparks': return CosmeticUnlockRule.sparks;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CosmeticUnlockRuleTypeTransformer] instance.
  static CosmeticUnlockRuleTypeTransformer? _instance;
}

