//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GrowthCard {
  /// Returns a new [GrowthCard] instance.
  GrowthCard({
    required this.key,
    required this.ok,
    required this.reason,
    this.data = const {},
  });

  String key;

  bool ok;

  String? reason;

  Map<String, Object>? data;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GrowthCard &&
    other.key == key &&
    other.ok == ok &&
    other.reason == reason &&
    _deepEquality.equals(other.data, data);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (ok.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (data.hashCode);

  @override
  String toString() => 'GrowthCard[key=$key, ok=$ok, reason=$reason, data=$data]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'ok'] = this.ok;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
      json[r'data'] = this.data;
    return json;
  }

  /// Returns a new [GrowthCard] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GrowthCard? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GrowthCard[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "GrowthCard[key]" has a null value in JSON.');
        assert(json[r'ok'] != null, 'Required key "GrowthCard[ok]" has a null value in JSON.');
        return true;
      }());

      return GrowthCard(
        key: mapValueOfType<String>(json, r'key')!,
        ok: mapValueOfType<bool>(json, r'ok')!,
        reason: mapValueOfType<String>(json, r'reason'),
        data: mapCastOfType<String, Object>(json, r'data'),
      );
    }
    return null;
  }

  static List<GrowthCard> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GrowthCard>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GrowthCard.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GrowthCard> mapFromJson(dynamic json) {
    final map = <String, GrowthCard>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GrowthCard.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GrowthCard-objects as value to a dart map
  static Map<String, List<GrowthCard>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GrowthCard>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GrowthCard.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'ok',
    'reason',
    'data',
  };
}

