//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class LeaveSquadResult {
  /// Returns a new [LeaveSquadResult] instance.
  LeaveSquadResult({
    required this.ok,
    required this.squadDeleted,
  });

  bool ok;

  bool squadDeleted;

  @override
  bool operator ==(Object other) => identical(this, other) || other is LeaveSquadResult &&
    other.ok == ok &&
    other.squadDeleted == squadDeleted;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ok.hashCode) +
    (squadDeleted.hashCode);

  @override
  String toString() => 'LeaveSquadResult[ok=$ok, squadDeleted=$squadDeleted]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ok'] = this.ok;
      json[r'squadDeleted'] = this.squadDeleted;
    return json;
  }

  /// Returns a new [LeaveSquadResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static LeaveSquadResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "LeaveSquadResult[$key]" is missing from JSON.');
        });
        assert(json[r'ok'] != null, 'Required key "LeaveSquadResult[ok]" has a null value in JSON.');
        assert(json[r'squadDeleted'] != null, 'Required key "LeaveSquadResult[squadDeleted]" has a null value in JSON.');
        return true;
      }());

      return LeaveSquadResult(
        ok: mapValueOfType<bool>(json, r'ok')!,
        squadDeleted: mapValueOfType<bool>(json, r'squadDeleted')!,
      );
    }
    return null;
  }

  static List<LeaveSquadResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <LeaveSquadResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = LeaveSquadResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, LeaveSquadResult> mapFromJson(dynamic json) {
    final map = <String, LeaveSquadResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = LeaveSquadResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of LeaveSquadResult-objects as value to a dart map
  static Map<String, List<LeaveSquadResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<LeaveSquadResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = LeaveSquadResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ok',
    'squadDeleted',
  };
}

