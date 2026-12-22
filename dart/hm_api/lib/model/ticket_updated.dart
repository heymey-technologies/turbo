//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TicketUpdated {
  /// Returns a new [TicketUpdated] instance.
  TicketUpdated({
    required this.updated,
  });

  int updated;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TicketUpdated &&
    other.updated == updated;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (updated.hashCode);

  @override
  String toString() => 'TicketUpdated[updated=$updated]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'updated'] = this.updated;
    return json;
  }

  /// Returns a new [TicketUpdated] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TicketUpdated? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TicketUpdated[$key]" is missing from JSON.');
        });
        assert(json[r'updated'] != null, 'Required key "TicketUpdated[updated]" has a null value in JSON.');
        return true;
      }());

      return TicketUpdated(
        updated: mapValueOfType<int>(json, r'updated')!,
      );
    }
    return null;
  }

  static List<TicketUpdated> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketUpdated>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketUpdated.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TicketUpdated> mapFromJson(dynamic json) {
    final map = <String, TicketUpdated>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TicketUpdated.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TicketUpdated-objects as value to a dart map
  static Map<String, List<TicketUpdated>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TicketUpdated>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TicketUpdated.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'updated',
  };
}

