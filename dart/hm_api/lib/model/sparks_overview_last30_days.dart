//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SparksOverviewLast30Days {
  /// Returns a new [SparksOverviewLast30Days] instance.
  SparksOverviewLast30Days({
    required this.sold,
    required this.spent,
  });

  int sold;

  int spent;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SparksOverviewLast30Days &&
    other.sold == sold &&
    other.spent == spent;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (sold.hashCode) +
    (spent.hashCode);

  @override
  String toString() => 'SparksOverviewLast30Days[sold=$sold, spent=$spent]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'sold'] = this.sold;
      json[r'spent'] = this.spent;
    return json;
  }

  /// Returns a new [SparksOverviewLast30Days] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SparksOverviewLast30Days? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SparksOverviewLast30Days[$key]" is missing from JSON.');
        });
        assert(json[r'sold'] != null, 'Required key "SparksOverviewLast30Days[sold]" has a null value in JSON.');
        assert(json[r'spent'] != null, 'Required key "SparksOverviewLast30Days[spent]" has a null value in JSON.');
        return true;
      }());

      return SparksOverviewLast30Days(
        sold: mapValueOfType<int>(json, r'sold')!,
        spent: mapValueOfType<int>(json, r'spent')!,
      );
    }
    return null;
  }

  static List<SparksOverviewLast30Days> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SparksOverviewLast30Days>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SparksOverviewLast30Days.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SparksOverviewLast30Days> mapFromJson(dynamic json) {
    final map = <String, SparksOverviewLast30Days>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SparksOverviewLast30Days.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SparksOverviewLast30Days-objects as value to a dart map
  static Map<String, List<SparksOverviewLast30Days>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SparksOverviewLast30Days>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SparksOverviewLast30Days.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'sold',
    'spent',
  };
}

