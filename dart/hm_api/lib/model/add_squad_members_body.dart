//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AddSquadMembersBody {
  /// Returns a new [AddSquadMembersBody] instance.
  AddSquadMembersBody({
    this.userIds = const [],
  });

  List<String> userIds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AddSquadMembersBody &&
    _deepEquality.equals(other.userIds, userIds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userIds.hashCode);

  @override
  String toString() => 'AddSquadMembersBody[userIds=$userIds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userIds'] = this.userIds;
    return json;
  }

  /// Returns a new [AddSquadMembersBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AddSquadMembersBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AddSquadMembersBody[$key]" is missing from JSON.');
        });
        assert(json[r'userIds'] != null, 'Required key "AddSquadMembersBody[userIds]" has a null value in JSON.');
        return true;
      }());

      return AddSquadMembersBody(
        userIds: json[r'userIds'] is Iterable
            ? (json[r'userIds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<AddSquadMembersBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AddSquadMembersBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AddSquadMembersBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AddSquadMembersBody> mapFromJson(dynamic json) {
    final map = <String, AddSquadMembersBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AddSquadMembersBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AddSquadMembersBody-objects as value to a dart map
  static Map<String, List<AddSquadMembersBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AddSquadMembersBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AddSquadMembersBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userIds',
  };
}

