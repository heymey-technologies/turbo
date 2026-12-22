//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SparksOverview {
  /// Returns a new [SparksOverview] instance.
  SparksOverview({
    required this.sold,
    required this.spent,
    required this.reversed,
    required this.outstanding,
    required this.holders,
    required this.last30Days,
    this.topItems = const [],
  });

  /// Sparks credited by verified purchases, all time
  int sold;

  /// Sparks spent on cosmetics, all time
  int spent;

  /// Sparks taken back after refunds
  int reversed;

  /// Sparks held by learners now
  int outstanding;

  /// Learners with a Sparks balance above zero
  int holders;

  SparksOverviewLast30Days last30Days;

  List<SparksOverviewTopItemsInner> topItems;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SparksOverview &&
    other.sold == sold &&
    other.spent == spent &&
    other.reversed == reversed &&
    other.outstanding == outstanding &&
    other.holders == holders &&
    other.last30Days == last30Days &&
    _deepEquality.equals(other.topItems, topItems);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (sold.hashCode) +
    (spent.hashCode) +
    (reversed.hashCode) +
    (outstanding.hashCode) +
    (holders.hashCode) +
    (last30Days.hashCode) +
    (topItems.hashCode);

  @override
  String toString() => 'SparksOverview[sold=$sold, spent=$spent, reversed=$reversed, outstanding=$outstanding, holders=$holders, last30Days=$last30Days, topItems=$topItems]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'sold'] = this.sold;
      json[r'spent'] = this.spent;
      json[r'reversed'] = this.reversed;
      json[r'outstanding'] = this.outstanding;
      json[r'holders'] = this.holders;
      json[r'last30Days'] = this.last30Days;
      json[r'topItems'] = this.topItems;
    return json;
  }

  /// Returns a new [SparksOverview] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SparksOverview? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SparksOverview[$key]" is missing from JSON.');
        });
        assert(json[r'sold'] != null, 'Required key "SparksOverview[sold]" has a null value in JSON.');
        assert(json[r'spent'] != null, 'Required key "SparksOverview[spent]" has a null value in JSON.');
        assert(json[r'reversed'] != null, 'Required key "SparksOverview[reversed]" has a null value in JSON.');
        assert(json[r'outstanding'] != null, 'Required key "SparksOverview[outstanding]" has a null value in JSON.');
        assert(json[r'holders'] != null, 'Required key "SparksOverview[holders]" has a null value in JSON.');
        assert(json[r'last30Days'] != null, 'Required key "SparksOverview[last30Days]" has a null value in JSON.');
        assert(json[r'topItems'] != null, 'Required key "SparksOverview[topItems]" has a null value in JSON.');
        return true;
      }());

      return SparksOverview(
        sold: mapValueOfType<int>(json, r'sold')!,
        spent: mapValueOfType<int>(json, r'spent')!,
        reversed: mapValueOfType<int>(json, r'reversed')!,
        outstanding: mapValueOfType<int>(json, r'outstanding')!,
        holders: mapValueOfType<int>(json, r'holders')!,
        last30Days: SparksOverviewLast30Days.fromJson(json[r'last30Days'])!,
        topItems: SparksOverviewTopItemsInner.listFromJson(json[r'topItems']),
      );
    }
    return null;
  }

  static List<SparksOverview> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SparksOverview>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SparksOverview.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SparksOverview> mapFromJson(dynamic json) {
    final map = <String, SparksOverview>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SparksOverview.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SparksOverview-objects as value to a dart map
  static Map<String, List<SparksOverview>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SparksOverview>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SparksOverview.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'sold',
    'spent',
    'reversed',
    'outstanding',
    'holders',
    'last30Days',
    'topItems',
  };
}

