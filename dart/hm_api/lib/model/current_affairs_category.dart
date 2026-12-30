//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class CurrentAffairsCategory {
  /// Instantiate a new enum with the provided [value].
  const CurrentAffairsCategory._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const national = CurrentAffairsCategory._(r'national');
  static const states = CurrentAffairsCategory._(r'states');
  static const world = CurrentAffairsCategory._(r'world');
  static const economy = CurrentAffairsCategory._(r'economy');
  static const schemes = CurrentAffairsCategory._(r'schemes');
  static const science = CurrentAffairsCategory._(r'science');
  static const environment = CurrentAffairsCategory._(r'environment');
  static const sports = CurrentAffairsCategory._(r'sports');
  static const awards = CurrentAffairsCategory._(r'awards');

  /// List of all possible values in this [enum][CurrentAffairsCategory].
  static const values = <CurrentAffairsCategory>[
    national,
    states,
    world,
    economy,
    schemes,
    science,
    environment,
    sports,
    awards,
  ];

  static CurrentAffairsCategory? fromJson(dynamic value) => CurrentAffairsCategoryTypeTransformer().decode(value);

  static List<CurrentAffairsCategory> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CurrentAffairsCategory>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CurrentAffairsCategory.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CurrentAffairsCategory] to String,
/// and [decode] dynamic data back to [CurrentAffairsCategory].
class CurrentAffairsCategoryTypeTransformer {
  factory CurrentAffairsCategoryTypeTransformer() => _instance ??= const CurrentAffairsCategoryTypeTransformer._();

  const CurrentAffairsCategoryTypeTransformer._();

  String encode(CurrentAffairsCategory data) => data.value;

  /// Decodes a [dynamic value][data] to a CurrentAffairsCategory.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CurrentAffairsCategory? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'national': return CurrentAffairsCategory.national;
        case r'states': return CurrentAffairsCategory.states;
        case r'world': return CurrentAffairsCategory.world;
        case r'economy': return CurrentAffairsCategory.economy;
        case r'schemes': return CurrentAffairsCategory.schemes;
        case r'science': return CurrentAffairsCategory.science;
        case r'environment': return CurrentAffairsCategory.environment;
        case r'sports': return CurrentAffairsCategory.sports;
        case r'awards': return CurrentAffairsCategory.awards;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CurrentAffairsCategoryTypeTransformer] instance.
  static CurrentAffairsCategoryTypeTransformer? _instance;
}

