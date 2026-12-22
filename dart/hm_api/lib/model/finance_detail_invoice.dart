//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceDetailInvoice {
  /// Returns a new [FinanceDetailInvoice] instance.
  FinanceDetailInvoice({
    required this.id,
    required this.number,
    required this.totalPaise,
  });

  String id;

  String number;

  int totalPaise;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceDetailInvoice &&
    other.id == id &&
    other.number == number &&
    other.totalPaise == totalPaise;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (number.hashCode) +
    (totalPaise.hashCode);

  @override
  String toString() => 'FinanceDetailInvoice[id=$id, number=$number, totalPaise=$totalPaise]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'number'] = this.number;
      json[r'totalPaise'] = this.totalPaise;
    return json;
  }

  /// Returns a new [FinanceDetailInvoice] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceDetailInvoice? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceDetailInvoice[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "FinanceDetailInvoice[id]" has a null value in JSON.');
        assert(json[r'number'] != null, 'Required key "FinanceDetailInvoice[number]" has a null value in JSON.');
        assert(json[r'totalPaise'] != null, 'Required key "FinanceDetailInvoice[totalPaise]" has a null value in JSON.');
        return true;
      }());

      return FinanceDetailInvoice(
        id: mapValueOfType<String>(json, r'id')!,
        number: mapValueOfType<String>(json, r'number')!,
        totalPaise: mapValueOfType<int>(json, r'totalPaise')!,
      );
    }
    return null;
  }

  static List<FinanceDetailInvoice> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceDetailInvoice>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceDetailInvoice.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceDetailInvoice> mapFromJson(dynamic json) {
    final map = <String, FinanceDetailInvoice>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceDetailInvoice.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceDetailInvoice-objects as value to a dart map
  static Map<String, List<FinanceDetailInvoice>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceDetailInvoice>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceDetailInvoice.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'number',
    'totalPaise',
  };
}

