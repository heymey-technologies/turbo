//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceSummary {
  /// Returns a new [FinanceSummary] instance.
  FinanceSummary({
    required this.from,
    required this.to,
    required this.count,
    required this.grossPaise,
    required this.refundedPaise,
    required this.keptPaise,
    this.lines = const [],
  });

  DateTime from;

  DateTime to;

  int count;

  int grossPaise;

  int refundedPaise;

  int keptPaise;

  List<FinanceSummaryLinesInner> lines;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceSummary &&
    other.from == from &&
    other.to == to &&
    other.count == count &&
    other.grossPaise == grossPaise &&
    other.refundedPaise == refundedPaise &&
    other.keptPaise == keptPaise &&
    _deepEquality.equals(other.lines, lines);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (from.hashCode) +
    (to.hashCode) +
    (count.hashCode) +
    (grossPaise.hashCode) +
    (refundedPaise.hashCode) +
    (keptPaise.hashCode) +
    (lines.hashCode);

  @override
  String toString() => 'FinanceSummary[from=$from, to=$to, count=$count, grossPaise=$grossPaise, refundedPaise=$refundedPaise, keptPaise=$keptPaise, lines=$lines]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'from'] = this.from.toUtc().toIso8601String();
      json[r'to'] = this.to.toUtc().toIso8601String();
      json[r'count'] = this.count;
      json[r'grossPaise'] = this.grossPaise;
      json[r'refundedPaise'] = this.refundedPaise;
      json[r'keptPaise'] = this.keptPaise;
      json[r'lines'] = this.lines;
    return json;
  }

  /// Returns a new [FinanceSummary] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceSummary? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceSummary[$key]" is missing from JSON.');
        });
        assert(json[r'from'] != null, 'Required key "FinanceSummary[from]" has a null value in JSON.');
        assert(json[r'to'] != null, 'Required key "FinanceSummary[to]" has a null value in JSON.');
        assert(json[r'count'] != null, 'Required key "FinanceSummary[count]" has a null value in JSON.');
        assert(json[r'grossPaise'] != null, 'Required key "FinanceSummary[grossPaise]" has a null value in JSON.');
        assert(json[r'refundedPaise'] != null, 'Required key "FinanceSummary[refundedPaise]" has a null value in JSON.');
        assert(json[r'keptPaise'] != null, 'Required key "FinanceSummary[keptPaise]" has a null value in JSON.');
        assert(json[r'lines'] != null, 'Required key "FinanceSummary[lines]" has a null value in JSON.');
        return true;
      }());

      return FinanceSummary(
        from: mapDateTime(json, r'from', r'')!,
        to: mapDateTime(json, r'to', r'')!,
        count: mapValueOfType<int>(json, r'count')!,
        grossPaise: mapValueOfType<int>(json, r'grossPaise')!,
        refundedPaise: mapValueOfType<int>(json, r'refundedPaise')!,
        keptPaise: mapValueOfType<int>(json, r'keptPaise')!,
        lines: FinanceSummaryLinesInner.listFromJson(json[r'lines']),
      );
    }
    return null;
  }

  static List<FinanceSummary> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceSummary>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceSummary.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceSummary> mapFromJson(dynamic json) {
    final map = <String, FinanceSummary>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceSummary.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceSummary-objects as value to a dart map
  static Map<String, List<FinanceSummary>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceSummary>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceSummary.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'from',
    'to',
    'count',
    'grossPaise',
    'refundedPaise',
    'keptPaise',
    'lines',
  };
}

