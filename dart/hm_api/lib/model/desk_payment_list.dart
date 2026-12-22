//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaymentList {
  /// Returns a new [DeskPaymentList] instance.
  DeskPaymentList({
    this.items = const [],
    required this.totals,
  });

  List<DeskPayment> items;

  DeskPaymentListTotals totals;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaymentList &&
    _deepEquality.equals(other.items, items) &&
    other.totals == totals;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (totals.hashCode);

  @override
  String toString() => 'DeskPaymentList[items=$items, totals=$totals]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'totals'] = this.totals;
    return json;
  }

  /// Returns a new [DeskPaymentList] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaymentList? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaymentList[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "DeskPaymentList[items]" has a null value in JSON.');
        assert(json[r'totals'] != null, 'Required key "DeskPaymentList[totals]" has a null value in JSON.');
        return true;
      }());

      return DeskPaymentList(
        items: DeskPayment.listFromJson(json[r'items']),
        totals: DeskPaymentListTotals.fromJson(json[r'totals'])!,
      );
    }
    return null;
  }

  static List<DeskPaymentList> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaymentList>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaymentList.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaymentList> mapFromJson(dynamic json) {
    final map = <String, DeskPaymentList>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaymentList.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaymentList-objects as value to a dart map
  static Map<String, List<DeskPaymentList>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaymentList>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaymentList.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'totals',
  };
}

