//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Rankings {
  /// Returns a new [Rankings] instance.
  Rankings({
    required this.board,
    required this.period,
    required this.scope,
    required this.from,
    required this.to,
    required this.scopeKey,
    required this.scopeLabel,
    required this.unavailable,
    this.squads = const [],
    required this.optedIn,
    this.entries = const [],
    required this.me,
    required this.total,
  });

  RankingsBoardEnum board;

  RankingsPeriodEnum period;

  RankingsScopeEnum scope;

  DateTime from;

  DateTime to;

  String? scopeKey;

  String? scopeLabel;

  RankingsUnavailableEnum? unavailable;

  List<RankingsSquadsInner> squads;

  bool optedIn;

  List<RankingEntry> entries;

  RankingsMe? me;

  int total;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Rankings &&
    other.board == board &&
    other.period == period &&
    other.scope == scope &&
    other.from == from &&
    other.to == to &&
    other.scopeKey == scopeKey &&
    other.scopeLabel == scopeLabel &&
    other.unavailable == unavailable &&
    _deepEquality.equals(other.squads, squads) &&
    other.optedIn == optedIn &&
    _deepEquality.equals(other.entries, entries) &&
    other.me == me &&
    other.total == total;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (board.hashCode) +
    (period.hashCode) +
    (scope.hashCode) +
    (from.hashCode) +
    (to.hashCode) +
    (scopeKey == null ? 0 : scopeKey!.hashCode) +
    (scopeLabel == null ? 0 : scopeLabel!.hashCode) +
    (unavailable == null ? 0 : unavailable!.hashCode) +
    (squads.hashCode) +
    (optedIn.hashCode) +
    (entries.hashCode) +
    (me.hashCode) +
    (total.hashCode);

  @override
  String toString() => 'Rankings[board=$board, period=$period, scope=$scope, from=$from, to=$to, scopeKey=$scopeKey, scopeLabel=$scopeLabel, unavailable=$unavailable, squads=$squads, optedIn=$optedIn, entries=$entries, me=$me, total=$total]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'board'] = this.board;
      json[r'period'] = this.period;
      json[r'scope'] = this.scope;
      json[r'from'] = this.from.toUtc().toIso8601String();
      json[r'to'] = this.to.toUtc().toIso8601String();
    if (this.scopeKey != null) {
      json[r'scopeKey'] = this.scopeKey;
    } else {
      json[r'scopeKey'] = null;
    }
    if (this.scopeLabel != null) {
      json[r'scopeLabel'] = this.scopeLabel;
    } else {
      json[r'scopeLabel'] = null;
    }
    if (this.unavailable != null) {
      json[r'unavailable'] = this.unavailable;
    } else {
      json[r'unavailable'] = null;
    }
      json[r'squads'] = this.squads;
      json[r'optedIn'] = this.optedIn;
      json[r'entries'] = this.entries;
      json[r'me'] = this.me;
      json[r'total'] = this.total;
    return json;
  }

  /// Returns a new [Rankings] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Rankings? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Rankings[$key]" is missing from JSON.');
        });
        assert(json[r'board'] != null, 'Required key "Rankings[board]" has a null value in JSON.');
        assert(json[r'period'] != null, 'Required key "Rankings[period]" has a null value in JSON.');
        assert(json[r'scope'] != null, 'Required key "Rankings[scope]" has a null value in JSON.');
        assert(json[r'from'] != null, 'Required key "Rankings[from]" has a null value in JSON.');
        assert(json[r'to'] != null, 'Required key "Rankings[to]" has a null value in JSON.');
        assert(json[r'squads'] != null, 'Required key "Rankings[squads]" has a null value in JSON.');
        assert(json[r'optedIn'] != null, 'Required key "Rankings[optedIn]" has a null value in JSON.');
        assert(json[r'entries'] != null, 'Required key "Rankings[entries]" has a null value in JSON.');
        assert(json[r'total'] != null, 'Required key "Rankings[total]" has a null value in JSON.');
        return true;
      }());

      return Rankings(
        board: RankingsBoardEnum.fromJson(json[r'board'])!,
        period: RankingsPeriodEnum.fromJson(json[r'period'])!,
        scope: RankingsScopeEnum.fromJson(json[r'scope'])!,
        from: mapDateTime(json, r'from', r'')!,
        to: mapDateTime(json, r'to', r'')!,
        scopeKey: mapValueOfType<String>(json, r'scopeKey'),
        scopeLabel: mapValueOfType<String>(json, r'scopeLabel'),
        unavailable: RankingsUnavailableEnum.fromJson(json[r'unavailable']),
        squads: RankingsSquadsInner.listFromJson(json[r'squads']),
        optedIn: mapValueOfType<bool>(json, r'optedIn')!,
        entries: RankingEntry.listFromJson(json[r'entries']),
        me: RankingsMe.fromJson(json[r'me']),
        total: mapValueOfType<int>(json, r'total')!,
      );
    }
    return null;
  }

  static List<Rankings> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Rankings>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Rankings.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Rankings> mapFromJson(dynamic json) {
    final map = <String, Rankings>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Rankings.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Rankings-objects as value to a dart map
  static Map<String, List<Rankings>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Rankings>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Rankings.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'board',
    'period',
    'scope',
    'from',
    'to',
    'scopeKey',
    'scopeLabel',
    'unavailable',
    'squads',
    'optedIn',
    'entries',
    'me',
    'total',
  };
}


class RankingsBoardEnum {
  /// Instantiate a new enum with the provided [value].
  const RankingsBoardEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const hours = RankingsBoardEnum._(r'hours');
  static const points = RankingsBoardEnum._(r'points');

  /// List of all possible values in this [enum][RankingsBoardEnum].
  static const values = <RankingsBoardEnum>[
    hours,
    points,
  ];

  static RankingsBoardEnum? fromJson(dynamic value) => RankingsBoardEnumTypeTransformer().decode(value);

  static List<RankingsBoardEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RankingsBoardEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RankingsBoardEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RankingsBoardEnum] to String,
/// and [decode] dynamic data back to [RankingsBoardEnum].
class RankingsBoardEnumTypeTransformer {
  factory RankingsBoardEnumTypeTransformer() => _instance ??= const RankingsBoardEnumTypeTransformer._();

  const RankingsBoardEnumTypeTransformer._();

  String encode(RankingsBoardEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a RankingsBoardEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RankingsBoardEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'hours': return RankingsBoardEnum.hours;
        case r'points': return RankingsBoardEnum.points;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RankingsBoardEnumTypeTransformer] instance.
  static RankingsBoardEnumTypeTransformer? _instance;
}



class RankingsPeriodEnum {
  /// Instantiate a new enum with the provided [value].
  const RankingsPeriodEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const week = RankingsPeriodEnum._(r'week');
  static const month = RankingsPeriodEnum._(r'month');

  /// List of all possible values in this [enum][RankingsPeriodEnum].
  static const values = <RankingsPeriodEnum>[
    week,
    month,
  ];

  static RankingsPeriodEnum? fromJson(dynamic value) => RankingsPeriodEnumTypeTransformer().decode(value);

  static List<RankingsPeriodEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RankingsPeriodEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RankingsPeriodEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RankingsPeriodEnum] to String,
/// and [decode] dynamic data back to [RankingsPeriodEnum].
class RankingsPeriodEnumTypeTransformer {
  factory RankingsPeriodEnumTypeTransformer() => _instance ??= const RankingsPeriodEnumTypeTransformer._();

  const RankingsPeriodEnumTypeTransformer._();

  String encode(RankingsPeriodEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a RankingsPeriodEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RankingsPeriodEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'week': return RankingsPeriodEnum.week;
        case r'month': return RankingsPeriodEnum.month;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RankingsPeriodEnumTypeTransformer] instance.
  static RankingsPeriodEnumTypeTransformer? _instance;
}



class RankingsScopeEnum {
  /// Instantiate a new enum with the provided [value].
  const RankingsScopeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const exam = RankingsScopeEnum._(r'exam');
  static const district = RankingsScopeEnum._(r'district');
  static const squad = RankingsScopeEnum._(r'squad');
  static const all = RankingsScopeEnum._(r'all');

  /// List of all possible values in this [enum][RankingsScopeEnum].
  static const values = <RankingsScopeEnum>[
    exam,
    district,
    squad,
    all,
  ];

  static RankingsScopeEnum? fromJson(dynamic value) => RankingsScopeEnumTypeTransformer().decode(value);

  static List<RankingsScopeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RankingsScopeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RankingsScopeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RankingsScopeEnum] to String,
/// and [decode] dynamic data back to [RankingsScopeEnum].
class RankingsScopeEnumTypeTransformer {
  factory RankingsScopeEnumTypeTransformer() => _instance ??= const RankingsScopeEnumTypeTransformer._();

  const RankingsScopeEnumTypeTransformer._();

  String encode(RankingsScopeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a RankingsScopeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RankingsScopeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'exam': return RankingsScopeEnum.exam;
        case r'district': return RankingsScopeEnum.district;
        case r'squad': return RankingsScopeEnum.squad;
        case r'all': return RankingsScopeEnum.all;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RankingsScopeEnumTypeTransformer] instance.
  static RankingsScopeEnumTypeTransformer? _instance;
}



class RankingsUnavailableEnum {
  /// Instantiate a new enum with the provided [value].
  const RankingsUnavailableEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const noExam = RankingsUnavailableEnum._(r'no_exam');
  static const noDistrict = RankingsUnavailableEnum._(r'no_district');
  static const noSquad = RankingsUnavailableEnum._(r'no_squad');

  /// List of all possible values in this [enum][RankingsUnavailableEnum].
  static const values = <RankingsUnavailableEnum>[
    noExam,
    noDistrict,
    noSquad,
  ];

  static RankingsUnavailableEnum? fromJson(dynamic value) => RankingsUnavailableEnumTypeTransformer().decode(value);

  static List<RankingsUnavailableEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RankingsUnavailableEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RankingsUnavailableEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RankingsUnavailableEnum] to String,
/// and [decode] dynamic data back to [RankingsUnavailableEnum].
class RankingsUnavailableEnumTypeTransformer {
  factory RankingsUnavailableEnumTypeTransformer() => _instance ??= const RankingsUnavailableEnumTypeTransformer._();

  const RankingsUnavailableEnumTypeTransformer._();

  String encode(RankingsUnavailableEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a RankingsUnavailableEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RankingsUnavailableEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'no_exam': return RankingsUnavailableEnum.noExam;
        case r'no_district': return RankingsUnavailableEnum.noDistrict;
        case r'no_squad': return RankingsUnavailableEnum.noSquad;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RankingsUnavailableEnumTypeTransformer] instance.
  static RankingsUnavailableEnumTypeTransformer? _instance;
}


