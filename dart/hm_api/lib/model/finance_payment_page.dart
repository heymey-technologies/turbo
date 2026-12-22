//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinancePaymentPage {
  /// Returns a new [FinancePaymentPage] instance.
  FinancePaymentPage({
    this.items = const [],
    required this.nextBefore,
  });

  List<FinancePayment> items;

  String? nextBefore;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinancePaymentPage &&
    _deepEquality.equals(other.items, items) &&
    other.nextBefore == nextBefore;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (nextBefore == null ? 0 : nextBefore!.hashCode);

  @override
  String toString() => 'FinancePaymentPage[items=$items, nextBefore=$nextBefore]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
    if (this.nextBefore != null) {
      json[r'nextBefore'] = this.nextBefore;
    } else {
      json[r'nextBefore'] = null;
    }
    return json;
  }

  /// Returns a new [FinancePaymentPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinancePaymentPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinancePaymentPage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "FinancePaymentPage[items]" has a null value in JSON.');
        return true;
      }());

      return FinancePaymentPage(
        items: FinancePayment.listFromJson(json[r'items']),
        nextBefore: mapValueOfType<String>(json, r'nextBefore'),
      );
    }
    return null;
  }

  static List<FinancePaymentPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinancePaymentPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinancePaymentPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinancePaymentPage> mapFromJson(dynamic json) {
    final map = <String, FinancePaymentPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinancePaymentPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinancePaymentPage-objects as value to a dart map
  static Map<String, List<FinancePaymentPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinancePaymentPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinancePaymentPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'nextBefore',
  };
}

