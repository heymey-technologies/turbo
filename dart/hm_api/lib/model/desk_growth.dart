//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskGrowth {
  /// Returns a new [DeskGrowth] instance.
  DeskGrowth({
    this.days = const [],
    this.series = const [],
    required this.generatedAt,
  });

  List<String> days;

  List<DeskGrowthSeries> series;

  DateTime generatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskGrowth &&
    _deepEquality.equals(other.days, days) &&
    _deepEquality.equals(other.series, series) &&
    other.generatedAt == generatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (days.hashCode) +
    (series.hashCode) +
    (generatedAt.hashCode);

  @override
  String toString() => 'DeskGrowth[days=$days, series=$series, generatedAt=$generatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'days'] = this.days;
      json[r'series'] = this.series;
      json[r'generatedAt'] = this.generatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [DeskGrowth] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskGrowth? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskGrowth[$key]" is missing from JSON.');
        });
        assert(json[r'days'] != null, 'Required key "DeskGrowth[days]" has a null value in JSON.');
        assert(json[r'series'] != null, 'Required key "DeskGrowth[series]" has a null value in JSON.');
        assert(json[r'generatedAt'] != null, 'Required key "DeskGrowth[generatedAt]" has a null value in JSON.');
        return true;
      }());

      return DeskGrowth(
        days: json[r'days'] is Iterable
            ? (json[r'days'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        series: DeskGrowthSeries.listFromJson(json[r'series']),
        generatedAt: mapDateTime(json, r'generatedAt', r'')!,
      );
    }
    return null;
  }

  static List<DeskGrowth> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskGrowth>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskGrowth.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskGrowth> mapFromJson(dynamic json) {
    final map = <String, DeskGrowth>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskGrowth.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskGrowth-objects as value to a dart map
  static Map<String, List<DeskGrowth>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskGrowth>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskGrowth.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'days',
    'series',
    'generatedAt',
  };
}

