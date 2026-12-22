//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceSummaryLinesInner {
  /// Returns a new [FinanceSummaryLinesInner] instance.
  FinanceSummaryLinesInner({
    required this.productId,
    required this.title,
    required this.count,
    required this.grossPaise,
    required this.refundedPaise,
    required this.keptPaise,
  });

  String productId;

  String title;

  int count;

  int grossPaise;

  int refundedPaise;

  int keptPaise;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceSummaryLinesInner &&
    other.productId == productId &&
    other.title == title &&
    other.count == count &&
    other.grossPaise == grossPaise &&
    other.refundedPaise == refundedPaise &&
    other.keptPaise == keptPaise;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (productId.hashCode) +
    (title.hashCode) +
    (count.hashCode) +
    (grossPaise.hashCode) +
    (refundedPaise.hashCode) +
    (keptPaise.hashCode);

  @override
  String toString() => 'FinanceSummaryLinesInner[productId=$productId, title=$title, count=$count, grossPaise=$grossPaise, refundedPaise=$refundedPaise, keptPaise=$keptPaise]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'productId'] = this.productId;
      json[r'title'] = this.title;
      json[r'count'] = this.count;
      json[r'grossPaise'] = this.grossPaise;
      json[r'refundedPaise'] = this.refundedPaise;
      json[r'keptPaise'] = this.keptPaise;
    return json;
  }

  /// Returns a new [FinanceSummaryLinesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceSummaryLinesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceSummaryLinesInner[$key]" is missing from JSON.');
        });
        assert(json[r'productId'] != null, 'Required key "FinanceSummaryLinesInner[productId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "FinanceSummaryLinesInner[title]" has a null value in JSON.');
        assert(json[r'count'] != null, 'Required key "FinanceSummaryLinesInner[count]" has a null value in JSON.');
        assert(json[r'grossPaise'] != null, 'Required key "FinanceSummaryLinesInner[grossPaise]" has a null value in JSON.');
        assert(json[r'refundedPaise'] != null, 'Required key "FinanceSummaryLinesInner[refundedPaise]" has a null value in JSON.');
        assert(json[r'keptPaise'] != null, 'Required key "FinanceSummaryLinesInner[keptPaise]" has a null value in JSON.');
        return true;
      }());

      return FinanceSummaryLinesInner(
        productId: mapValueOfType<String>(json, r'productId')!,
        title: mapValueOfType<String>(json, r'title')!,
        count: mapValueOfType<int>(json, r'count')!,
        grossPaise: mapValueOfType<int>(json, r'grossPaise')!,
        refundedPaise: mapValueOfType<int>(json, r'refundedPaise')!,
        keptPaise: mapValueOfType<int>(json, r'keptPaise')!,
      );
    }
    return null;
  }

  static List<FinanceSummaryLinesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceSummaryLinesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceSummaryLinesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceSummaryLinesInner> mapFromJson(dynamic json) {
    final map = <String, FinanceSummaryLinesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceSummaryLinesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceSummaryLinesInner-objects as value to a dart map
  static Map<String, List<FinanceSummaryLinesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceSummaryLinesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceSummaryLinesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'productId',
    'title',
    'count',
    'grossPaise',
    'refundedPaise',
    'keptPaise',
  };
}

