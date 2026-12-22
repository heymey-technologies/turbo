//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModDecided {
  /// Returns a new [ModDecided] instance.
  ModDecided({
    required this.id,
    required this.status,
    required this.sanction,
  });

  String id;

  String status;

  ModDecidedSanction? sanction;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModDecided &&
    other.id == id &&
    other.status == status &&
    other.sanction == sanction;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (status.hashCode) +
    (sanction.hashCode);

  @override
  String toString() => 'ModDecided[id=$id, status=$status, sanction=$sanction]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'status'] = this.status;
      json[r'sanction'] = this.sanction;
    return json;
  }

  /// Returns a new [ModDecided] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModDecided? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModDecided[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ModDecided[id]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "ModDecided[status]" has a null value in JSON.');
        return true;
      }());

      return ModDecided(
        id: mapValueOfType<String>(json, r'id')!,
        status: mapValueOfType<String>(json, r'status')!,
        sanction: ModDecidedSanction.fromJson(json[r'sanction']),
      );
    }
    return null;
  }

  static List<ModDecided> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModDecided>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModDecided.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModDecided> mapFromJson(dynamic json) {
    final map = <String, ModDecided>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModDecided.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModDecided-objects as value to a dart map
  static Map<String, List<ModDecided>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModDecided>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModDecided.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'status',
    'sanction',
  };
}

