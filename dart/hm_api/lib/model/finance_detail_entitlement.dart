//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceDetailEntitlement {
  /// Returns a new [FinanceDetailEntitlement] instance.
  FinanceDetailEntitlement({
    required this.kind,
    required this.startsAt,
    required this.endsAt,
    required this.revokedAt,
  });

  String kind;

  DateTime startsAt;

  DateTime? endsAt;

  DateTime? revokedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceDetailEntitlement &&
    other.kind == kind &&
    other.startsAt == startsAt &&
    other.endsAt == endsAt &&
    other.revokedAt == revokedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (startsAt.hashCode) +
    (endsAt == null ? 0 : endsAt!.hashCode) +
    (revokedAt == null ? 0 : revokedAt!.hashCode);

  @override
  String toString() => 'FinanceDetailEntitlement[kind=$kind, startsAt=$startsAt, endsAt=$endsAt, revokedAt=$revokedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'startsAt'] = this.startsAt.toUtc().toIso8601String();
    if (this.endsAt != null) {
      json[r'endsAt'] = this.endsAt!.toUtc().toIso8601String();
    } else {
      json[r'endsAt'] = null;
    }
    if (this.revokedAt != null) {
      json[r'revokedAt'] = this.revokedAt!.toUtc().toIso8601String();
    } else {
      json[r'revokedAt'] = null;
    }
    return json;
  }

  /// Returns a new [FinanceDetailEntitlement] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceDetailEntitlement? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceDetailEntitlement[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "FinanceDetailEntitlement[kind]" has a null value in JSON.');
        assert(json[r'startsAt'] != null, 'Required key "FinanceDetailEntitlement[startsAt]" has a null value in JSON.');
        return true;
      }());

      return FinanceDetailEntitlement(
        kind: mapValueOfType<String>(json, r'kind')!,
        startsAt: mapDateTime(json, r'startsAt', r'')!,
        endsAt: mapDateTime(json, r'endsAt', r''),
        revokedAt: mapDateTime(json, r'revokedAt', r''),
      );
    }
    return null;
  }

  static List<FinanceDetailEntitlement> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceDetailEntitlement>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceDetailEntitlement.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceDetailEntitlement> mapFromJson(dynamic json) {
    final map = <String, FinanceDetailEntitlement>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceDetailEntitlement.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceDetailEntitlement-objects as value to a dart map
  static Map<String, List<FinanceDetailEntitlement>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceDetailEntitlement>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceDetailEntitlement.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'startsAt',
    'endsAt',
    'revokedAt',
  };
}

