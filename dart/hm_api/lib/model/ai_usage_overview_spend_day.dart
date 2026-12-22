//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AiUsageOverviewSpendDay {
  /// Returns a new [AiUsageOverviewSpendDay] instance.
  AiUsageOverviewSpendDay({
    required this.tokens,
    required this.costMicroUsd,
    required this.tokenCap,
    required this.costCapMicroUsd,
  });

  num tokens;

  num costMicroUsd;

  num tokenCap;

  num costCapMicroUsd;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiUsageOverviewSpendDay &&
    other.tokens == tokens &&
    other.costMicroUsd == costMicroUsd &&
    other.tokenCap == tokenCap &&
    other.costCapMicroUsd == costCapMicroUsd;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (tokens.hashCode) +
    (costMicroUsd.hashCode) +
    (tokenCap.hashCode) +
    (costCapMicroUsd.hashCode);

  @override
  String toString() => 'AiUsageOverviewSpendDay[tokens=$tokens, costMicroUsd=$costMicroUsd, tokenCap=$tokenCap, costCapMicroUsd=$costCapMicroUsd]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'tokens'] = this.tokens;
      json[r'costMicroUsd'] = this.costMicroUsd;
      json[r'tokenCap'] = this.tokenCap;
      json[r'costCapMicroUsd'] = this.costCapMicroUsd;
    return json;
  }

  /// Returns a new [AiUsageOverviewSpendDay] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiUsageOverviewSpendDay? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AiUsageOverviewSpendDay[$key]" is missing from JSON.');
        });
        assert(json[r'tokens'] != null, 'Required key "AiUsageOverviewSpendDay[tokens]" has a null value in JSON.');
        assert(json[r'costMicroUsd'] != null, 'Required key "AiUsageOverviewSpendDay[costMicroUsd]" has a null value in JSON.');
        assert(json[r'tokenCap'] != null, 'Required key "AiUsageOverviewSpendDay[tokenCap]" has a null value in JSON.');
        assert(json[r'costCapMicroUsd'] != null, 'Required key "AiUsageOverviewSpendDay[costCapMicroUsd]" has a null value in JSON.');
        return true;
      }());

      return AiUsageOverviewSpendDay(
        tokens: num.parse('${json[r'tokens']}'),
        costMicroUsd: num.parse('${json[r'costMicroUsd']}'),
        tokenCap: num.parse('${json[r'tokenCap']}'),
        costCapMicroUsd: num.parse('${json[r'costCapMicroUsd']}'),
      );
    }
    return null;
  }

  static List<AiUsageOverviewSpendDay> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewSpendDay>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewSpendDay.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiUsageOverviewSpendDay> mapFromJson(dynamic json) {
    final map = <String, AiUsageOverviewSpendDay>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiUsageOverviewSpendDay.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiUsageOverviewSpendDay-objects as value to a dart map
  static Map<String, List<AiUsageOverviewSpendDay>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiUsageOverviewSpendDay>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiUsageOverviewSpendDay.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'tokens',
    'costMicroUsd',
    'tokenCap',
    'costCapMicroUsd',
  };
}

