//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailTickets {
  /// Returns a new [DeskUserDetailTickets] instance.
  DeskUserDetailTickets({
    required this.total,
    required this.open,
  });

  int total;

  int open;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailTickets &&
    other.total == total &&
    other.open == open;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (total.hashCode) +
    (open.hashCode);

  @override
  String toString() => 'DeskUserDetailTickets[total=$total, open=$open]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'total'] = this.total;
      json[r'open'] = this.open;
    return json;
  }

  /// Returns a new [DeskUserDetailTickets] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailTickets? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailTickets[$key]" is missing from JSON.');
        });
        assert(json[r'total'] != null, 'Required key "DeskUserDetailTickets[total]" has a null value in JSON.');
        assert(json[r'open'] != null, 'Required key "DeskUserDetailTickets[open]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailTickets(
        total: mapValueOfType<int>(json, r'total')!,
        open: mapValueOfType<int>(json, r'open')!,
      );
    }
    return null;
  }

  static List<DeskUserDetailTickets> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailTickets>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailTickets.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailTickets> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailTickets>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailTickets.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailTickets-objects as value to a dart map
  static Map<String, List<DeskUserDetailTickets>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailTickets>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailTickets.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'total',
    'open',
  };
}

