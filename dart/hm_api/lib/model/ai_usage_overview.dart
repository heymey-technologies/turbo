//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AiUsageOverview {
  /// Returns a new [AiUsageOverview] instance.
  AiUsageOverview({
    required this.from,
    required this.to,
    this.byFeature = const [],
    required this.topConsumers,
    required this.spend,
    required this.budgetAlerts,
    required this.providerConfigured,
    this.breakers = const [],
  });

  String from;

  String to;

  List<AiUsageOverviewByFeatureInner> byFeature;

  AiUsageOverviewTopConsumers topConsumers;

  AiUsageOverviewSpend spend;

  AiUsageOverviewBudgetAlerts budgetAlerts;

  bool providerConfigured;

  List<AiUsageOverviewBreakersInner> breakers;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiUsageOverview &&
    other.from == from &&
    other.to == to &&
    _deepEquality.equals(other.byFeature, byFeature) &&
    other.topConsumers == topConsumers &&
    other.spend == spend &&
    other.budgetAlerts == budgetAlerts &&
    other.providerConfigured == providerConfigured &&
    _deepEquality.equals(other.breakers, breakers);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (from.hashCode) +
    (to.hashCode) +
    (byFeature.hashCode) +
    (topConsumers.hashCode) +
    (spend.hashCode) +
    (budgetAlerts.hashCode) +
    (providerConfigured.hashCode) +
    (breakers.hashCode);

  @override
  String toString() => 'AiUsageOverview[from=$from, to=$to, byFeature=$byFeature, topConsumers=$topConsumers, spend=$spend, budgetAlerts=$budgetAlerts, providerConfigured=$providerConfigured, breakers=$breakers]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'from'] = this.from;
      json[r'to'] = this.to;
      json[r'byFeature'] = this.byFeature;
      json[r'topConsumers'] = this.topConsumers;
      json[r'spend'] = this.spend;
      json[r'budgetAlerts'] = this.budgetAlerts;
      json[r'providerConfigured'] = this.providerConfigured;
      json[r'breakers'] = this.breakers;
    return json;
  }

  /// Returns a new [AiUsageOverview] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiUsageOverview? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AiUsageOverview[$key]" is missing from JSON.');
        });
        assert(json[r'from'] != null, 'Required key "AiUsageOverview[from]" has a null value in JSON.');
        assert(json[r'to'] != null, 'Required key "AiUsageOverview[to]" has a null value in JSON.');
        assert(json[r'byFeature'] != null, 'Required key "AiUsageOverview[byFeature]" has a null value in JSON.');
        assert(json[r'topConsumers'] != null, 'Required key "AiUsageOverview[topConsumers]" has a null value in JSON.');
        assert(json[r'spend'] != null, 'Required key "AiUsageOverview[spend]" has a null value in JSON.');
        assert(json[r'budgetAlerts'] != null, 'Required key "AiUsageOverview[budgetAlerts]" has a null value in JSON.');
        assert(json[r'providerConfigured'] != null, 'Required key "AiUsageOverview[providerConfigured]" has a null value in JSON.');
        assert(json[r'breakers'] != null, 'Required key "AiUsageOverview[breakers]" has a null value in JSON.');
        return true;
      }());

      return AiUsageOverview(
        from: mapValueOfType<String>(json, r'from')!,
        to: mapValueOfType<String>(json, r'to')!,
        byFeature: AiUsageOverviewByFeatureInner.listFromJson(json[r'byFeature']),
        topConsumers: AiUsageOverviewTopConsumers.fromJson(json[r'topConsumers'])!,
        spend: AiUsageOverviewSpend.fromJson(json[r'spend'])!,
        budgetAlerts: AiUsageOverviewBudgetAlerts.fromJson(json[r'budgetAlerts'])!,
        providerConfigured: mapValueOfType<bool>(json, r'providerConfigured')!,
        breakers: AiUsageOverviewBreakersInner.listFromJson(json[r'breakers']),
      );
    }
    return null;
  }

  static List<AiUsageOverview> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverview>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverview.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiUsageOverview> mapFromJson(dynamic json) {
    final map = <String, AiUsageOverview>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiUsageOverview.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiUsageOverview-objects as value to a dart map
  static Map<String, List<AiUsageOverview>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiUsageOverview>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiUsageOverview.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'from',
    'to',
    'byFeature',
    'topConsumers',
    'spend',
    'budgetAlerts',
    'providerConfigured',
    'breakers',
  };
}

