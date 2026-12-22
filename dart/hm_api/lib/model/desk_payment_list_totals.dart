//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaymentListTotals {
  /// Returns a new [DeskPaymentListTotals] instance.
  DeskPaymentListTotals({
    required this.paidPaise,
    required this.paidCount,
    required this.todayPaise,
    required this.todayCount,
  });

  int paidPaise;

  int paidCount;

  int todayPaise;

  int todayCount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaymentListTotals &&
    other.paidPaise == paidPaise &&
    other.paidCount == paidCount &&
    other.todayPaise == todayPaise &&
    other.todayCount == todayCount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (paidPaise.hashCode) +
    (paidCount.hashCode) +
    (todayPaise.hashCode) +
    (todayCount.hashCode);

  @override
  String toString() => 'DeskPaymentListTotals[paidPaise=$paidPaise, paidCount=$paidCount, todayPaise=$todayPaise, todayCount=$todayCount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'paidPaise'] = this.paidPaise;
      json[r'paidCount'] = this.paidCount;
      json[r'todayPaise'] = this.todayPaise;
      json[r'todayCount'] = this.todayCount;
    return json;
  }

  /// Returns a new [DeskPaymentListTotals] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaymentListTotals? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaymentListTotals[$key]" is missing from JSON.');
        });
        assert(json[r'paidPaise'] != null, 'Required key "DeskPaymentListTotals[paidPaise]" has a null value in JSON.');
        assert(json[r'paidCount'] != null, 'Required key "DeskPaymentListTotals[paidCount]" has a null value in JSON.');
        assert(json[r'todayPaise'] != null, 'Required key "DeskPaymentListTotals[todayPaise]" has a null value in JSON.');
        assert(json[r'todayCount'] != null, 'Required key "DeskPaymentListTotals[todayCount]" has a null value in JSON.');
        return true;
      }());

      return DeskPaymentListTotals(
        paidPaise: mapValueOfType<int>(json, r'paidPaise')!,
        paidCount: mapValueOfType<int>(json, r'paidCount')!,
        todayPaise: mapValueOfType<int>(json, r'todayPaise')!,
        todayCount: mapValueOfType<int>(json, r'todayCount')!,
      );
    }
    return null;
  }

  static List<DeskPaymentListTotals> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaymentListTotals>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaymentListTotals.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaymentListTotals> mapFromJson(dynamic json) {
    final map = <String, DeskPaymentListTotals>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaymentListTotals.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaymentListTotals-objects as value to a dart map
  static Map<String, List<DeskPaymentListTotals>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaymentListTotals>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaymentListTotals.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'paidPaise',
    'paidCount',
    'todayPaise',
    'todayCount',
  };
}

