//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceViewRefundReceipt {
  /// Returns a new [InvoiceViewRefundReceipt] instance.
  InvoiceViewRefundReceipt({
    required this.number,
    required this.issuedAt,
    required this.totalPaise,
  });

  String number;

  DateTime issuedAt;

  int totalPaise;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceViewRefundReceipt &&
    other.number == number &&
    other.issuedAt == issuedAt &&
    other.totalPaise == totalPaise;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (number.hashCode) +
    (issuedAt.hashCode) +
    (totalPaise.hashCode);

  @override
  String toString() => 'InvoiceViewRefundReceipt[number=$number, issuedAt=$issuedAt, totalPaise=$totalPaise]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'number'] = this.number;
      json[r'issuedAt'] = this.issuedAt.toUtc().toIso8601String();
      json[r'totalPaise'] = this.totalPaise;
    return json;
  }

  /// Returns a new [InvoiceViewRefundReceipt] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceViewRefundReceipt? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InvoiceViewRefundReceipt[$key]" is missing from JSON.');
        });
        assert(json[r'number'] != null, 'Required key "InvoiceViewRefundReceipt[number]" has a null value in JSON.');
        assert(json[r'issuedAt'] != null, 'Required key "InvoiceViewRefundReceipt[issuedAt]" has a null value in JSON.');
        assert(json[r'totalPaise'] != null, 'Required key "InvoiceViewRefundReceipt[totalPaise]" has a null value in JSON.');
        return true;
      }());

      return InvoiceViewRefundReceipt(
        number: mapValueOfType<String>(json, r'number')!,
        issuedAt: mapDateTime(json, r'issuedAt', r'')!,
        totalPaise: mapValueOfType<int>(json, r'totalPaise')!,
      );
    }
    return null;
  }

  static List<InvoiceViewRefundReceipt> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceViewRefundReceipt>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceViewRefundReceipt.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceViewRefundReceipt> mapFromJson(dynamic json) {
    final map = <String, InvoiceViewRefundReceipt>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceViewRefundReceipt.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceViewRefundReceipt-objects as value to a dart map
  static Map<String, List<InvoiceViewRefundReceipt>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceViewRefundReceipt>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceViewRefundReceipt.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'number',
    'issuedAt',
    'totalPaise',
  };
}

