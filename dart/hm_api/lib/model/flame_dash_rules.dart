//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashRules {
  /// Returns a new [FlameDashRules] instance.
  FlameDashRules({
    required this.durationSeconds,
    required this.gatesMin,
    required this.gatesMax,
    required this.lanesPerGate,
    required this.scoredRunsPerDay,
    required this.stake,
    required this.chanceElement,
    required this.correctPoints,
    required this.comboBonusPerStep,
    required this.comboStepsMax,
    required this.speedBonusMax,
    this.prizeCurrencies = const [],
  });

  int durationSeconds;

  int gatesMin;

  int gatesMax;

  FlameDashRulesLanesPerGate lanesPerGate;

  /// Minimum value: 1
  /// Maximum value: 1
  int scoredRunsPerDay;

  FlameDashRulesStakeEnum stake;

  FlameDashRulesChanceElementEnum chanceElement;

  int correctPoints;

  int comboBonusPerStep;

  int comboStepsMax;

  int speedBonusMax;

  List<FlameDashRulesPrizeCurrenciesEnum> prizeCurrencies;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashRules &&
    other.durationSeconds == durationSeconds &&
    other.gatesMin == gatesMin &&
    other.gatesMax == gatesMax &&
    other.lanesPerGate == lanesPerGate &&
    other.scoredRunsPerDay == scoredRunsPerDay &&
    other.stake == stake &&
    other.chanceElement == chanceElement &&
    other.correctPoints == correctPoints &&
    other.comboBonusPerStep == comboBonusPerStep &&
    other.comboStepsMax == comboStepsMax &&
    other.speedBonusMax == speedBonusMax &&
    _deepEquality.equals(other.prizeCurrencies, prizeCurrencies);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (durationSeconds.hashCode) +
    (gatesMin.hashCode) +
    (gatesMax.hashCode) +
    (lanesPerGate.hashCode) +
    (scoredRunsPerDay.hashCode) +
    (stake.hashCode) +
    (chanceElement.hashCode) +
    (correctPoints.hashCode) +
    (comboBonusPerStep.hashCode) +
    (comboStepsMax.hashCode) +
    (speedBonusMax.hashCode) +
    (prizeCurrencies.hashCode);

  @override
  String toString() => 'FlameDashRules[durationSeconds=$durationSeconds, gatesMin=$gatesMin, gatesMax=$gatesMax, lanesPerGate=$lanesPerGate, scoredRunsPerDay=$scoredRunsPerDay, stake=$stake, chanceElement=$chanceElement, correctPoints=$correctPoints, comboBonusPerStep=$comboBonusPerStep, comboStepsMax=$comboStepsMax, speedBonusMax=$speedBonusMax, prizeCurrencies=$prizeCurrencies]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'durationSeconds'] = this.durationSeconds;
      json[r'gatesMin'] = this.gatesMin;
      json[r'gatesMax'] = this.gatesMax;
      json[r'lanesPerGate'] = this.lanesPerGate;
      json[r'scoredRunsPerDay'] = this.scoredRunsPerDay;
      json[r'stake'] = this.stake;
      json[r'chanceElement'] = this.chanceElement;
      json[r'correctPoints'] = this.correctPoints;
      json[r'comboBonusPerStep'] = this.comboBonusPerStep;
      json[r'comboStepsMax'] = this.comboStepsMax;
      json[r'speedBonusMax'] = this.speedBonusMax;
      json[r'prizeCurrencies'] = this.prizeCurrencies;
    return json;
  }

  /// Returns a new [FlameDashRules] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashRules? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashRules[$key]" is missing from JSON.');
        });
        assert(json[r'durationSeconds'] != null, 'Required key "FlameDashRules[durationSeconds]" has a null value in JSON.');
        assert(json[r'gatesMin'] != null, 'Required key "FlameDashRules[gatesMin]" has a null value in JSON.');
        assert(json[r'gatesMax'] != null, 'Required key "FlameDashRules[gatesMax]" has a null value in JSON.');
        assert(json[r'lanesPerGate'] != null, 'Required key "FlameDashRules[lanesPerGate]" has a null value in JSON.');
        assert(json[r'scoredRunsPerDay'] != null, 'Required key "FlameDashRules[scoredRunsPerDay]" has a null value in JSON.');
        assert(json[r'stake'] != null, 'Required key "FlameDashRules[stake]" has a null value in JSON.');
        assert(json[r'chanceElement'] != null, 'Required key "FlameDashRules[chanceElement]" has a null value in JSON.');
        assert(json[r'correctPoints'] != null, 'Required key "FlameDashRules[correctPoints]" has a null value in JSON.');
        assert(json[r'comboBonusPerStep'] != null, 'Required key "FlameDashRules[comboBonusPerStep]" has a null value in JSON.');
        assert(json[r'comboStepsMax'] != null, 'Required key "FlameDashRules[comboStepsMax]" has a null value in JSON.');
        assert(json[r'speedBonusMax'] != null, 'Required key "FlameDashRules[speedBonusMax]" has a null value in JSON.');
        assert(json[r'prizeCurrencies'] != null, 'Required key "FlameDashRules[prizeCurrencies]" has a null value in JSON.');
        return true;
      }());

      return FlameDashRules(
        durationSeconds: mapValueOfType<int>(json, r'durationSeconds')!,
        gatesMin: mapValueOfType<int>(json, r'gatesMin')!,
        gatesMax: mapValueOfType<int>(json, r'gatesMax')!,
        lanesPerGate: FlameDashRulesLanesPerGate.fromJson(json[r'lanesPerGate'])!,
        scoredRunsPerDay: mapValueOfType<int>(json, r'scoredRunsPerDay')!,
        stake: FlameDashRulesStakeEnum.fromJson(json[r'stake'])!,
        chanceElement: FlameDashRulesChanceElementEnum.fromJson(json[r'chanceElement'])!,
        correctPoints: mapValueOfType<int>(json, r'correctPoints')!,
        comboBonusPerStep: mapValueOfType<int>(json, r'comboBonusPerStep')!,
        comboStepsMax: mapValueOfType<int>(json, r'comboStepsMax')!,
        speedBonusMax: mapValueOfType<int>(json, r'speedBonusMax')!,
        prizeCurrencies: FlameDashRulesPrizeCurrenciesEnum.listFromJson(json[r'prizeCurrencies']),
      );
    }
    return null;
  }

  static List<FlameDashRules> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashRules>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashRules.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashRules> mapFromJson(dynamic json) {
    final map = <String, FlameDashRules>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashRules.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashRules-objects as value to a dart map
  static Map<String, List<FlameDashRules>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashRules>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashRules.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'durationSeconds',
    'gatesMin',
    'gatesMax',
    'lanesPerGate',
    'scoredRunsPerDay',
    'stake',
    'chanceElement',
    'correctPoints',
    'comboBonusPerStep',
    'comboStepsMax',
    'speedBonusMax',
    'prizeCurrencies',
  };
}


class FlameDashRulesStakeEnum {
  /// Instantiate a new enum with the provided [value].
  const FlameDashRulesStakeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const none = FlameDashRulesStakeEnum._(r'none');

  /// List of all possible values in this [enum][FlameDashRulesStakeEnum].
  static const values = <FlameDashRulesStakeEnum>[
    none,
  ];

  static FlameDashRulesStakeEnum? fromJson(dynamic value) => FlameDashRulesStakeEnumTypeTransformer().decode(value);

  static List<FlameDashRulesStakeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashRulesStakeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashRulesStakeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FlameDashRulesStakeEnum] to String,
/// and [decode] dynamic data back to [FlameDashRulesStakeEnum].
class FlameDashRulesStakeEnumTypeTransformer {
  factory FlameDashRulesStakeEnumTypeTransformer() => _instance ??= const FlameDashRulesStakeEnumTypeTransformer._();

  const FlameDashRulesStakeEnumTypeTransformer._();

  String encode(FlameDashRulesStakeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FlameDashRulesStakeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FlameDashRulesStakeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'none': return FlameDashRulesStakeEnum.none;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FlameDashRulesStakeEnumTypeTransformer] instance.
  static FlameDashRulesStakeEnumTypeTransformer? _instance;
}



class FlameDashRulesChanceElementEnum {
  /// Instantiate a new enum with the provided [value].
  const FlameDashRulesChanceElementEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const none = FlameDashRulesChanceElementEnum._(r'none');

  /// List of all possible values in this [enum][FlameDashRulesChanceElementEnum].
  static const values = <FlameDashRulesChanceElementEnum>[
    none,
  ];

  static FlameDashRulesChanceElementEnum? fromJson(dynamic value) => FlameDashRulesChanceElementEnumTypeTransformer().decode(value);

  static List<FlameDashRulesChanceElementEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashRulesChanceElementEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashRulesChanceElementEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FlameDashRulesChanceElementEnum] to String,
/// and [decode] dynamic data back to [FlameDashRulesChanceElementEnum].
class FlameDashRulesChanceElementEnumTypeTransformer {
  factory FlameDashRulesChanceElementEnumTypeTransformer() => _instance ??= const FlameDashRulesChanceElementEnumTypeTransformer._();

  const FlameDashRulesChanceElementEnumTypeTransformer._();

  String encode(FlameDashRulesChanceElementEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FlameDashRulesChanceElementEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FlameDashRulesChanceElementEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'none': return FlameDashRulesChanceElementEnum.none;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FlameDashRulesChanceElementEnumTypeTransformer] instance.
  static FlameDashRulesChanceElementEnumTypeTransformer? _instance;
}



class FlameDashRulesPrizeCurrenciesEnum {
  /// Instantiate a new enum with the provided [value].
  const FlameDashRulesPrizeCurrenciesEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const POINTS = FlameDashRulesPrizeCurrenciesEnum._(r'POINTS');

  /// List of all possible values in this [enum][FlameDashRulesPrizeCurrenciesEnum].
  static const values = <FlameDashRulesPrizeCurrenciesEnum>[
    POINTS,
  ];

  static FlameDashRulesPrizeCurrenciesEnum? fromJson(dynamic value) => FlameDashRulesPrizeCurrenciesEnumTypeTransformer().decode(value);

  static List<FlameDashRulesPrizeCurrenciesEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashRulesPrizeCurrenciesEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashRulesPrizeCurrenciesEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FlameDashRulesPrizeCurrenciesEnum] to String,
/// and [decode] dynamic data back to [FlameDashRulesPrizeCurrenciesEnum].
class FlameDashRulesPrizeCurrenciesEnumTypeTransformer {
  factory FlameDashRulesPrizeCurrenciesEnumTypeTransformer() => _instance ??= const FlameDashRulesPrizeCurrenciesEnumTypeTransformer._();

  const FlameDashRulesPrizeCurrenciesEnumTypeTransformer._();

  String encode(FlameDashRulesPrizeCurrenciesEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FlameDashRulesPrizeCurrenciesEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FlameDashRulesPrizeCurrenciesEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'POINTS': return FlameDashRulesPrizeCurrenciesEnum.POINTS;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FlameDashRulesPrizeCurrenciesEnumTypeTransformer] instance.
  static FlameDashRulesPrizeCurrenciesEnumTypeTransformer? _instance;
}


