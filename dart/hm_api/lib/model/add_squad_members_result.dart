//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AddSquadMembersResult {
  /// Returns a new [AddSquadMembersResult] instance.
  AddSquadMembersResult({
    this.added = const [],
    this.skipped = const [],
  });

  List<String> added;

  List<AddSquadMembersResultSkippedInner> skipped;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AddSquadMembersResult &&
    _deepEquality.equals(other.added, added) &&
    _deepEquality.equals(other.skipped, skipped);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (added.hashCode) +
    (skipped.hashCode);

  @override
  String toString() => 'AddSquadMembersResult[added=$added, skipped=$skipped]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'added'] = this.added;
      json[r'skipped'] = this.skipped;
    return json;
  }

  /// Returns a new [AddSquadMembersResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AddSquadMembersResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AddSquadMembersResult[$key]" is missing from JSON.');
        });
        assert(json[r'added'] != null, 'Required key "AddSquadMembersResult[added]" has a null value in JSON.');
        assert(json[r'skipped'] != null, 'Required key "AddSquadMembersResult[skipped]" has a null value in JSON.');
        return true;
      }());

      return AddSquadMembersResult(
        added: json[r'added'] is Iterable
            ? (json[r'added'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        skipped: AddSquadMembersResultSkippedInner.listFromJson(json[r'skipped']),
      );
    }
    return null;
  }

  static List<AddSquadMembersResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AddSquadMembersResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AddSquadMembersResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AddSquadMembersResult> mapFromJson(dynamic json) {
    final map = <String, AddSquadMembersResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AddSquadMembersResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AddSquadMembersResult-objects as value to a dart map
  static Map<String, List<AddSquadMembersResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AddSquadMembersResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AddSquadMembersResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'added',
    'skipped',
  };
}

