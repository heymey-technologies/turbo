//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BoostStatus {
  /// Returns a new [BoostStatus] instance.
  BoostStatus({
    required this.live,
    required this.endsAt,
    required this.refunded,
  });

  bool live;

  DateTime? endsAt;

  bool refunded;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BoostStatus &&
    other.live == live &&
    other.endsAt == endsAt &&
    other.refunded == refunded;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (live.hashCode) +
    (endsAt == null ? 0 : endsAt!.hashCode) +
    (refunded.hashCode);

  @override
  String toString() => 'BoostStatus[live=$live, endsAt=$endsAt, refunded=$refunded]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'live'] = this.live;
    if (this.endsAt != null) {
      json[r'endsAt'] = this.endsAt!.toUtc().toIso8601String();
    } else {
      json[r'endsAt'] = null;
    }
      json[r'refunded'] = this.refunded;
    return json;
  }

  /// Returns a new [BoostStatus] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BoostStatus? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BoostStatus[$key]" is missing from JSON.');
        });
        assert(json[r'live'] != null, 'Required key "BoostStatus[live]" has a null value in JSON.');
        assert(json[r'refunded'] != null, 'Required key "BoostStatus[refunded]" has a null value in JSON.');
        return true;
      }());

      return BoostStatus(
        live: mapValueOfType<bool>(json, r'live')!,
        endsAt: mapDateTime(json, r'endsAt', r''),
        refunded: mapValueOfType<bool>(json, r'refunded')!,
      );
    }
    return null;
  }

  static List<BoostStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BoostStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BoostStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BoostStatus> mapFromJson(dynamic json) {
    final map = <String, BoostStatus>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BoostStatus.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BoostStatus-objects as value to a dart map
  static Map<String, List<BoostStatus>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BoostStatus>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BoostStatus.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'live',
    'endsAt',
    'refunded',
  };
}

