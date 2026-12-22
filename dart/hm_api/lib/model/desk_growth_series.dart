//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskGrowthSeries {
  /// Returns a new [DeskGrowthSeries] instance.
  DeskGrowthSeries({
    required this.key,
    required this.label,
    this.points = const [],
    required this.total,
    required this.totalKind,
  });

  DeskGrowthSeriesKeyEnum key;

  String label;

  List<int> points;

  int total;

  DeskGrowthSeriesTotalKindEnum totalKind;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskGrowthSeries &&
    other.key == key &&
    other.label == label &&
    _deepEquality.equals(other.points, points) &&
    other.total == total &&
    other.totalKind == totalKind;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (label.hashCode) +
    (points.hashCode) +
    (total.hashCode) +
    (totalKind.hashCode);

  @override
  String toString() => 'DeskGrowthSeries[key=$key, label=$label, points=$points, total=$total, totalKind=$totalKind]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'label'] = this.label;
      json[r'points'] = this.points;
      json[r'total'] = this.total;
      json[r'totalKind'] = this.totalKind;
    return json;
  }

  /// Returns a new [DeskGrowthSeries] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskGrowthSeries? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskGrowthSeries[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "DeskGrowthSeries[key]" has a null value in JSON.');
        assert(json[r'label'] != null, 'Required key "DeskGrowthSeries[label]" has a null value in JSON.');
        assert(json[r'points'] != null, 'Required key "DeskGrowthSeries[points]" has a null value in JSON.');
        assert(json[r'total'] != null, 'Required key "DeskGrowthSeries[total]" has a null value in JSON.');
        assert(json[r'totalKind'] != null, 'Required key "DeskGrowthSeries[totalKind]" has a null value in JSON.');
        return true;
      }());

      return DeskGrowthSeries(
        key: DeskGrowthSeriesKeyEnum.fromJson(json[r'key'])!,
        label: mapValueOfType<String>(json, r'label')!,
        points: json[r'points'] is Iterable
            ? (json[r'points'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        total: mapValueOfType<int>(json, r'total')!,
        totalKind: DeskGrowthSeriesTotalKindEnum.fromJson(json[r'totalKind'])!,
      );
    }
    return null;
  }

  static List<DeskGrowthSeries> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskGrowthSeries>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskGrowthSeries.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskGrowthSeries> mapFromJson(dynamic json) {
    final map = <String, DeskGrowthSeries>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskGrowthSeries.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskGrowthSeries-objects as value to a dart map
  static Map<String, List<DeskGrowthSeries>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskGrowthSeries>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskGrowthSeries.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'label',
    'points',
    'total',
    'totalKind',
  };
}


class DeskGrowthSeriesKeyEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskGrowthSeriesKeyEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const signups = DeskGrowthSeriesKeyEnum._(r'signups');
  static const activeLearners = DeskGrowthSeriesKeyEnum._(r'activeLearners');
  static const posts = DeskGrowthSeriesKeyEnum._(r'posts');
  static const comments = DeskGrowthSeriesKeyEnum._(r'comments');
  static const focusMinutes = DeskGrowthSeriesKeyEnum._(r'focusMinutes');
  static const proPurchases = DeskGrowthSeriesKeyEnum._(r'proPurchases');

  /// List of all possible values in this [enum][DeskGrowthSeriesKeyEnum].
  static const values = <DeskGrowthSeriesKeyEnum>[
    signups,
    activeLearners,
    posts,
    comments,
    focusMinutes,
    proPurchases,
  ];

  static DeskGrowthSeriesKeyEnum? fromJson(dynamic value) => DeskGrowthSeriesKeyEnumTypeTransformer().decode(value);

  static List<DeskGrowthSeriesKeyEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskGrowthSeriesKeyEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskGrowthSeriesKeyEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskGrowthSeriesKeyEnum] to String,
/// and [decode] dynamic data back to [DeskGrowthSeriesKeyEnum].
class DeskGrowthSeriesKeyEnumTypeTransformer {
  factory DeskGrowthSeriesKeyEnumTypeTransformer() => _instance ??= const DeskGrowthSeriesKeyEnumTypeTransformer._();

  const DeskGrowthSeriesKeyEnumTypeTransformer._();

  String encode(DeskGrowthSeriesKeyEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskGrowthSeriesKeyEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskGrowthSeriesKeyEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'signups': return DeskGrowthSeriesKeyEnum.signups;
        case r'activeLearners': return DeskGrowthSeriesKeyEnum.activeLearners;
        case r'posts': return DeskGrowthSeriesKeyEnum.posts;
        case r'comments': return DeskGrowthSeriesKeyEnum.comments;
        case r'focusMinutes': return DeskGrowthSeriesKeyEnum.focusMinutes;
        case r'proPurchases': return DeskGrowthSeriesKeyEnum.proPurchases;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskGrowthSeriesKeyEnumTypeTransformer] instance.
  static DeskGrowthSeriesKeyEnumTypeTransformer? _instance;
}



class DeskGrowthSeriesTotalKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskGrowthSeriesTotalKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const sum = DeskGrowthSeriesTotalKindEnum._(r'sum');
  static const peak = DeskGrowthSeriesTotalKindEnum._(r'peak');

  /// List of all possible values in this [enum][DeskGrowthSeriesTotalKindEnum].
  static const values = <DeskGrowthSeriesTotalKindEnum>[
    sum,
    peak,
  ];

  static DeskGrowthSeriesTotalKindEnum? fromJson(dynamic value) => DeskGrowthSeriesTotalKindEnumTypeTransformer().decode(value);

  static List<DeskGrowthSeriesTotalKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskGrowthSeriesTotalKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskGrowthSeriesTotalKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskGrowthSeriesTotalKindEnum] to String,
/// and [decode] dynamic data back to [DeskGrowthSeriesTotalKindEnum].
class DeskGrowthSeriesTotalKindEnumTypeTransformer {
  factory DeskGrowthSeriesTotalKindEnumTypeTransformer() => _instance ??= const DeskGrowthSeriesTotalKindEnumTypeTransformer._();

  const DeskGrowthSeriesTotalKindEnumTypeTransformer._();

  String encode(DeskGrowthSeriesTotalKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskGrowthSeriesTotalKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskGrowthSeriesTotalKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'sum': return DeskGrowthSeriesTotalKindEnum.sum;
        case r'peak': return DeskGrowthSeriesTotalKindEnum.peak;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskGrowthSeriesTotalKindEnumTypeTransformer] instance.
  static DeskGrowthSeriesTotalKindEnumTypeTransformer? _instance;
}


