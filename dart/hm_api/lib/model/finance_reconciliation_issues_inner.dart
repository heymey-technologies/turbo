//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceReconciliationIssuesInner {
  /// Returns a new [FinanceReconciliationIssuesInner] instance.
  FinanceReconciliationIssuesInner({
    required this.purchaseId,
    required this.orderId,
    required this.problem,
    required this.detail,
  });

  String purchaseId;

  String orderId;

  String problem;

  String detail;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceReconciliationIssuesInner &&
    other.purchaseId == purchaseId &&
    other.orderId == orderId &&
    other.problem == problem &&
    other.detail == detail;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (purchaseId.hashCode) +
    (orderId.hashCode) +
    (problem.hashCode) +
    (detail.hashCode);

  @override
  String toString() => 'FinanceReconciliationIssuesInner[purchaseId=$purchaseId, orderId=$orderId, problem=$problem, detail=$detail]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'purchaseId'] = this.purchaseId;
      json[r'orderId'] = this.orderId;
      json[r'problem'] = this.problem;
      json[r'detail'] = this.detail;
    return json;
  }

  /// Returns a new [FinanceReconciliationIssuesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceReconciliationIssuesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceReconciliationIssuesInner[$key]" is missing from JSON.');
        });
        assert(json[r'purchaseId'] != null, 'Required key "FinanceReconciliationIssuesInner[purchaseId]" has a null value in JSON.');
        assert(json[r'orderId'] != null, 'Required key "FinanceReconciliationIssuesInner[orderId]" has a null value in JSON.');
        assert(json[r'problem'] != null, 'Required key "FinanceReconciliationIssuesInner[problem]" has a null value in JSON.');
        assert(json[r'detail'] != null, 'Required key "FinanceReconciliationIssuesInner[detail]" has a null value in JSON.');
        return true;
      }());

      return FinanceReconciliationIssuesInner(
        purchaseId: mapValueOfType<String>(json, r'purchaseId')!,
        orderId: mapValueOfType<String>(json, r'orderId')!,
        problem: mapValueOfType<String>(json, r'problem')!,
        detail: mapValueOfType<String>(json, r'detail')!,
      );
    }
    return null;
  }

  static List<FinanceReconciliationIssuesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceReconciliationIssuesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceReconciliationIssuesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceReconciliationIssuesInner> mapFromJson(dynamic json) {
    final map = <String, FinanceReconciliationIssuesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceReconciliationIssuesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceReconciliationIssuesInner-objects as value to a dart map
  static Map<String, List<FinanceReconciliationIssuesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceReconciliationIssuesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceReconciliationIssuesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'purchaseId',
    'orderId',
    'problem',
    'detail',
  };
}

