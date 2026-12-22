//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModUserRecord {
  /// Returns a new [ModUserRecord] instance.
  ModUserRecord({
    required this.user,
    this.cases = const [],
    this.sanctions = const [],
    this.appeals = const [],
  });

  ModUserRecordUser user;

  List<ModCase> cases;

  List<ModSanction> sanctions;

  List<ModAppeal> appeals;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModUserRecord &&
    other.user == user &&
    _deepEquality.equals(other.cases, cases) &&
    _deepEquality.equals(other.sanctions, sanctions) &&
    _deepEquality.equals(other.appeals, appeals);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (user.hashCode) +
    (cases.hashCode) +
    (sanctions.hashCode) +
    (appeals.hashCode);

  @override
  String toString() => 'ModUserRecord[user=$user, cases=$cases, sanctions=$sanctions, appeals=$appeals]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'user'] = this.user;
      json[r'cases'] = this.cases;
      json[r'sanctions'] = this.sanctions;
      json[r'appeals'] = this.appeals;
    return json;
  }

  /// Returns a new [ModUserRecord] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModUserRecord? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModUserRecord[$key]" is missing from JSON.');
        });
        assert(json[r'user'] != null, 'Required key "ModUserRecord[user]" has a null value in JSON.');
        assert(json[r'cases'] != null, 'Required key "ModUserRecord[cases]" has a null value in JSON.');
        assert(json[r'sanctions'] != null, 'Required key "ModUserRecord[sanctions]" has a null value in JSON.');
        assert(json[r'appeals'] != null, 'Required key "ModUserRecord[appeals]" has a null value in JSON.');
        return true;
      }());

      return ModUserRecord(
        user: ModUserRecordUser.fromJson(json[r'user'])!,
        cases: ModCase.listFromJson(json[r'cases']),
        sanctions: ModSanction.listFromJson(json[r'sanctions']),
        appeals: ModAppeal.listFromJson(json[r'appeals']),
      );
    }
    return null;
  }

  static List<ModUserRecord> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModUserRecord>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModUserRecord.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModUserRecord> mapFromJson(dynamic json) {
    final map = <String, ModUserRecord>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModUserRecord.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModUserRecord-objects as value to a dart map
  static Map<String, List<ModUserRecord>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModUserRecord>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModUserRecord.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'user',
    'cases',
    'sanctions',
    'appeals',
  };
}

