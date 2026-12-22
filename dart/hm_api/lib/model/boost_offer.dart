//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BoostOffer {
  /// Returns a new [BoostOffer] instance.
  BoostOffer({
    required this.enabled,
    required this.costSparks,
    required this.hours,
    required this.balance,
  });

  bool enabled;

  /// Minimum value: 0
  int costSparks;

  /// Minimum value: 1
  int hours;

  int balance;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BoostOffer &&
    other.enabled == enabled &&
    other.costSparks == costSparks &&
    other.hours == hours &&
    other.balance == balance;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (enabled.hashCode) +
    (costSparks.hashCode) +
    (hours.hashCode) +
    (balance.hashCode);

  @override
  String toString() => 'BoostOffer[enabled=$enabled, costSparks=$costSparks, hours=$hours, balance=$balance]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'enabled'] = this.enabled;
      json[r'costSparks'] = this.costSparks;
      json[r'hours'] = this.hours;
      json[r'balance'] = this.balance;
    return json;
  }

  /// Returns a new [BoostOffer] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BoostOffer? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BoostOffer[$key]" is missing from JSON.');
        });
        assert(json[r'enabled'] != null, 'Required key "BoostOffer[enabled]" has a null value in JSON.');
        assert(json[r'costSparks'] != null, 'Required key "BoostOffer[costSparks]" has a null value in JSON.');
        assert(json[r'hours'] != null, 'Required key "BoostOffer[hours]" has a null value in JSON.');
        assert(json[r'balance'] != null, 'Required key "BoostOffer[balance]" has a null value in JSON.');
        return true;
      }());

      return BoostOffer(
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        costSparks: mapValueOfType<int>(json, r'costSparks')!,
        hours: mapValueOfType<int>(json, r'hours')!,
        balance: mapValueOfType<int>(json, r'balance')!,
      );
    }
    return null;
  }

  static List<BoostOffer> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BoostOffer>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BoostOffer.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BoostOffer> mapFromJson(dynamic json) {
    final map = <String, BoostOffer>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BoostOffer.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BoostOffer-objects as value to a dart map
  static Map<String, List<BoostOffer>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BoostOffer>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BoostOffer.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'enabled',
    'costSparks',
    'hours',
    'balance',
  };
}

