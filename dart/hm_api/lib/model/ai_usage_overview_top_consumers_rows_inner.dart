//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AiUsageOverviewTopConsumersRowsInner {
  /// Returns a new [AiUsageOverviewTopConsumersRowsInner] instance.
  AiUsageOverviewTopConsumersRowsInner({
    required this.pseudonym,
    required this.requests,
    required this.tokens,
    required this.costMicroUsd,
  });

  String pseudonym;

  int requests;

  num tokens;

  num costMicroUsd;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiUsageOverviewTopConsumersRowsInner &&
    other.pseudonym == pseudonym &&
    other.requests == requests &&
    other.tokens == tokens &&
    other.costMicroUsd == costMicroUsd;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (pseudonym.hashCode) +
    (requests.hashCode) +
    (tokens.hashCode) +
    (costMicroUsd.hashCode);

  @override
  String toString() => 'AiUsageOverviewTopConsumersRowsInner[pseudonym=$pseudonym, requests=$requests, tokens=$tokens, costMicroUsd=$costMicroUsd]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'pseudonym'] = this.pseudonym;
      json[r'requests'] = this.requests;
      json[r'tokens'] = this.tokens;
      json[r'costMicroUsd'] = this.costMicroUsd;
    return json;
  }

  /// Returns a new [AiUsageOverviewTopConsumersRowsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiUsageOverviewTopConsumersRowsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AiUsageOverviewTopConsumersRowsInner[$key]" is missing from JSON.');
        });
        assert(json[r'pseudonym'] != null, 'Required key "AiUsageOverviewTopConsumersRowsInner[pseudonym]" has a null value in JSON.');
        assert(json[r'requests'] != null, 'Required key "AiUsageOverviewTopConsumersRowsInner[requests]" has a null value in JSON.');
        assert(json[r'tokens'] != null, 'Required key "AiUsageOverviewTopConsumersRowsInner[tokens]" has a null value in JSON.');
        assert(json[r'costMicroUsd'] != null, 'Required key "AiUsageOverviewTopConsumersRowsInner[costMicroUsd]" has a null value in JSON.');
        return true;
      }());

      return AiUsageOverviewTopConsumersRowsInner(
        pseudonym: mapValueOfType<String>(json, r'pseudonym')!,
        requests: mapValueOfType<int>(json, r'requests')!,
        tokens: num.parse('${json[r'tokens']}'),
        costMicroUsd: num.parse('${json[r'costMicroUsd']}'),
      );
    }
    return null;
  }

  static List<AiUsageOverviewTopConsumersRowsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewTopConsumersRowsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewTopConsumersRowsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiUsageOverviewTopConsumersRowsInner> mapFromJson(dynamic json) {
    final map = <String, AiUsageOverviewTopConsumersRowsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiUsageOverviewTopConsumersRowsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiUsageOverviewTopConsumersRowsInner-objects as value to a dart map
  static Map<String, List<AiUsageOverviewTopConsumersRowsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiUsageOverviewTopConsumersRowsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiUsageOverviewTopConsumersRowsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'pseudonym',
    'requests',
    'tokens',
    'costMicroUsd',
  };
}

