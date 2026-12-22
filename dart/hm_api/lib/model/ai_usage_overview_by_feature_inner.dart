//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AiUsageOverviewByFeatureInner {
  /// Returns a new [AiUsageOverviewByFeatureInner] instance.
  AiUsageOverviewByFeatureInner({
    required this.day,
    required this.task,
    required this.requests,
    required this.failures,
    required this.cached,
    required this.inputTokens,
    required this.outputTokens,
    required this.costMicroUsd,
  });

  String day;

  String task;

  int requests;

  int failures;

  int cached;

  num inputTokens;

  num outputTokens;

  num costMicroUsd;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiUsageOverviewByFeatureInner &&
    other.day == day &&
    other.task == task &&
    other.requests == requests &&
    other.failures == failures &&
    other.cached == cached &&
    other.inputTokens == inputTokens &&
    other.outputTokens == outputTokens &&
    other.costMicroUsd == costMicroUsd;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (day.hashCode) +
    (task.hashCode) +
    (requests.hashCode) +
    (failures.hashCode) +
    (cached.hashCode) +
    (inputTokens.hashCode) +
    (outputTokens.hashCode) +
    (costMicroUsd.hashCode);

  @override
  String toString() => 'AiUsageOverviewByFeatureInner[day=$day, task=$task, requests=$requests, failures=$failures, cached=$cached, inputTokens=$inputTokens, outputTokens=$outputTokens, costMicroUsd=$costMicroUsd]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'day'] = this.day;
      json[r'task'] = this.task;
      json[r'requests'] = this.requests;
      json[r'failures'] = this.failures;
      json[r'cached'] = this.cached;
      json[r'inputTokens'] = this.inputTokens;
      json[r'outputTokens'] = this.outputTokens;
      json[r'costMicroUsd'] = this.costMicroUsd;
    return json;
  }

  /// Returns a new [AiUsageOverviewByFeatureInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiUsageOverviewByFeatureInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AiUsageOverviewByFeatureInner[$key]" is missing from JSON.');
        });
        assert(json[r'day'] != null, 'Required key "AiUsageOverviewByFeatureInner[day]" has a null value in JSON.');
        assert(json[r'task'] != null, 'Required key "AiUsageOverviewByFeatureInner[task]" has a null value in JSON.');
        assert(json[r'requests'] != null, 'Required key "AiUsageOverviewByFeatureInner[requests]" has a null value in JSON.');
        assert(json[r'failures'] != null, 'Required key "AiUsageOverviewByFeatureInner[failures]" has a null value in JSON.');
        assert(json[r'cached'] != null, 'Required key "AiUsageOverviewByFeatureInner[cached]" has a null value in JSON.');
        assert(json[r'inputTokens'] != null, 'Required key "AiUsageOverviewByFeatureInner[inputTokens]" has a null value in JSON.');
        assert(json[r'outputTokens'] != null, 'Required key "AiUsageOverviewByFeatureInner[outputTokens]" has a null value in JSON.');
        assert(json[r'costMicroUsd'] != null, 'Required key "AiUsageOverviewByFeatureInner[costMicroUsd]" has a null value in JSON.');
        return true;
      }());

      return AiUsageOverviewByFeatureInner(
        day: mapValueOfType<String>(json, r'day')!,
        task: mapValueOfType<String>(json, r'task')!,
        requests: mapValueOfType<int>(json, r'requests')!,
        failures: mapValueOfType<int>(json, r'failures')!,
        cached: mapValueOfType<int>(json, r'cached')!,
        inputTokens: num.parse('${json[r'inputTokens']}'),
        outputTokens: num.parse('${json[r'outputTokens']}'),
        costMicroUsd: num.parse('${json[r'costMicroUsd']}'),
      );
    }
    return null;
  }

  static List<AiUsageOverviewByFeatureInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewByFeatureInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewByFeatureInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiUsageOverviewByFeatureInner> mapFromJson(dynamic json) {
    final map = <String, AiUsageOverviewByFeatureInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiUsageOverviewByFeatureInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiUsageOverviewByFeatureInner-objects as value to a dart map
  static Map<String, List<AiUsageOverviewByFeatureInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiUsageOverviewByFeatureInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiUsageOverviewByFeatureInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'day',
    'task',
    'requests',
    'failures',
    'cached',
    'inputTokens',
    'outputTokens',
    'costMicroUsd',
  };
}

