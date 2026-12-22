//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChestState {
  /// Returns a new [ChestState] instance.
  ChestState({
    required this.day,
    required this.status,
    required this.rewardPoints,
    this.odds = const [],
  });

  String day;

  ChestStateStatusEnum status;

  /// Minimum value: 0
  int? rewardPoints;

  List<ChestPrize> odds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChestState &&
    other.day == day &&
    other.status == status &&
    other.rewardPoints == rewardPoints &&
    _deepEquality.equals(other.odds, odds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (day.hashCode) +
    (status.hashCode) +
    (rewardPoints == null ? 0 : rewardPoints!.hashCode) +
    (odds.hashCode);

  @override
  String toString() => 'ChestState[day=$day, status=$status, rewardPoints=$rewardPoints, odds=$odds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'day'] = this.day;
      json[r'status'] = this.status;
    if (this.rewardPoints != null) {
      json[r'rewardPoints'] = this.rewardPoints;
    } else {
      json[r'rewardPoints'] = null;
    }
      json[r'odds'] = this.odds;
    return json;
  }

  /// Returns a new [ChestState] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChestState? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChestState[$key]" is missing from JSON.');
        });
        assert(json[r'day'] != null, 'Required key "ChestState[day]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "ChestState[status]" has a null value in JSON.');
        assert(json[r'odds'] != null, 'Required key "ChestState[odds]" has a null value in JSON.');
        return true;
      }());

      return ChestState(
        day: mapValueOfType<String>(json, r'day')!,
        status: ChestStateStatusEnum.fromJson(json[r'status'])!,
        rewardPoints: mapValueOfType<int>(json, r'rewardPoints'),
        odds: ChestPrize.listFromJson(json[r'odds']),
      );
    }
    return null;
  }

  static List<ChestState> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChestState>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChestState.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChestState> mapFromJson(dynamic json) {
    final map = <String, ChestState>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChestState.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChestState-objects as value to a dart map
  static Map<String, List<ChestState>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChestState>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChestState.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'day',
    'status',
    'rewardPoints',
    'odds',
  };
}


class ChestStateStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const ChestStateStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const ready = ChestStateStatusEnum._(r'ready');
  static const opened = ChestStateStatusEnum._(r'opened');
  static const studyFirst = ChestStateStatusEnum._(r'study_first');

  /// List of all possible values in this [enum][ChestStateStatusEnum].
  static const values = <ChestStateStatusEnum>[
    ready,
    opened,
    studyFirst,
  ];

  static ChestStateStatusEnum? fromJson(dynamic value) => ChestStateStatusEnumTypeTransformer().decode(value);

  static List<ChestStateStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChestStateStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChestStateStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChestStateStatusEnum] to String,
/// and [decode] dynamic data back to [ChestStateStatusEnum].
class ChestStateStatusEnumTypeTransformer {
  factory ChestStateStatusEnumTypeTransformer() => _instance ??= const ChestStateStatusEnumTypeTransformer._();

  const ChestStateStatusEnumTypeTransformer._();

  String encode(ChestStateStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChestStateStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChestStateStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'ready': return ChestStateStatusEnum.ready;
        case r'opened': return ChestStateStatusEnum.opened;
        case r'study_first': return ChestStateStatusEnum.studyFirst;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChestStateStatusEnumTypeTransformer] instance.
  static ChestStateStatusEnumTypeTransformer? _instance;
}


