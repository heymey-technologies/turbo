//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StallStatsRecentRedemptionsInner {
  /// Returns a new [StallStatsRecentRedemptionsInner] instance.
  StallStatsRecentRedemptionsInner({
    required this.code,
    required this.redeemedAt,
  });

  String? code;

  DateTime redeemedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StallStatsRecentRedemptionsInner &&
    other.code == code &&
    other.redeemedAt == redeemedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code == null ? 0 : code!.hashCode) +
    (redeemedAt.hashCode);

  @override
  String toString() => 'StallStatsRecentRedemptionsInner[code=$code, redeemedAt=$redeemedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.code != null) {
      json[r'code'] = this.code;
    } else {
      json[r'code'] = null;
    }
      json[r'redeemedAt'] = this.redeemedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [StallStatsRecentRedemptionsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StallStatsRecentRedemptionsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StallStatsRecentRedemptionsInner[$key]" is missing from JSON.');
        });
        assert(json[r'redeemedAt'] != null, 'Required key "StallStatsRecentRedemptionsInner[redeemedAt]" has a null value in JSON.');
        return true;
      }());

      return StallStatsRecentRedemptionsInner(
        code: mapValueOfType<String>(json, r'code'),
        redeemedAt: mapDateTime(json, r'redeemedAt', r'')!,
      );
    }
    return null;
  }

  static List<StallStatsRecentRedemptionsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StallStatsRecentRedemptionsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StallStatsRecentRedemptionsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StallStatsRecentRedemptionsInner> mapFromJson(dynamic json) {
    final map = <String, StallStatsRecentRedemptionsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StallStatsRecentRedemptionsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StallStatsRecentRedemptionsInner-objects as value to a dart map
  static Map<String, List<StallStatsRecentRedemptionsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StallStatsRecentRedemptionsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StallStatsRecentRedemptionsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'redeemedAt',
  };
}

