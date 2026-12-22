//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianApproved {
  /// Returns a new [GuardianApproved] instance.
  GuardianApproved({
    required this.approved,
  });

  bool approved;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianApproved &&
    other.approved == approved;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (approved.hashCode);

  @override
  String toString() => 'GuardianApproved[approved=$approved]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'approved'] = this.approved;
    return json;
  }

  /// Returns a new [GuardianApproved] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianApproved? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianApproved[$key]" is missing from JSON.');
        });
        assert(json[r'approved'] != null, 'Required key "GuardianApproved[approved]" has a null value in JSON.');
        return true;
      }());

      return GuardianApproved(
        approved: mapValueOfType<bool>(json, r'approved')!,
      );
    }
    return null;
  }

  static List<GuardianApproved> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianApproved>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianApproved.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianApproved> mapFromJson(dynamic json) {
    final map = <String, GuardianApproved>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianApproved.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianApproved-objects as value to a dart map
  static Map<String, List<GuardianApproved>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianApproved>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianApproved.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'approved',
  };
}

