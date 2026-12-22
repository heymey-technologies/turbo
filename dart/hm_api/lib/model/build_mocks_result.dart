//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BuildMocksResult {
  /// Returns a new [BuildMocksResult] instance.
  BuildMocksResult({
    required this.done,
    required this.exams,
    required this.created,
    required this.archived,
    required this.blocked,
  });

  bool done;

  int exams;

  int created;

  int archived;

  /// Exams skipped because their pattern fails the quality check.
  int blocked;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BuildMocksResult &&
    other.done == done &&
    other.exams == exams &&
    other.created == created &&
    other.archived == archived &&
    other.blocked == blocked;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (done.hashCode) +
    (exams.hashCode) +
    (created.hashCode) +
    (archived.hashCode) +
    (blocked.hashCode);

  @override
  String toString() => 'BuildMocksResult[done=$done, exams=$exams, created=$created, archived=$archived, blocked=$blocked]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'done'] = this.done;
      json[r'exams'] = this.exams;
      json[r'created'] = this.created;
      json[r'archived'] = this.archived;
      json[r'blocked'] = this.blocked;
    return json;
  }

  /// Returns a new [BuildMocksResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BuildMocksResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BuildMocksResult[$key]" is missing from JSON.');
        });
        assert(json[r'done'] != null, 'Required key "BuildMocksResult[done]" has a null value in JSON.');
        assert(json[r'exams'] != null, 'Required key "BuildMocksResult[exams]" has a null value in JSON.');
        assert(json[r'created'] != null, 'Required key "BuildMocksResult[created]" has a null value in JSON.');
        assert(json[r'archived'] != null, 'Required key "BuildMocksResult[archived]" has a null value in JSON.');
        assert(json[r'blocked'] != null, 'Required key "BuildMocksResult[blocked]" has a null value in JSON.');
        return true;
      }());

      return BuildMocksResult(
        done: mapValueOfType<bool>(json, r'done')!,
        exams: mapValueOfType<int>(json, r'exams')!,
        created: mapValueOfType<int>(json, r'created')!,
        archived: mapValueOfType<int>(json, r'archived')!,
        blocked: mapValueOfType<int>(json, r'blocked')!,
      );
    }
    return null;
  }

  static List<BuildMocksResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BuildMocksResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BuildMocksResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BuildMocksResult> mapFromJson(dynamic json) {
    final map = <String, BuildMocksResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BuildMocksResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BuildMocksResult-objects as value to a dart map
  static Map<String, List<BuildMocksResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BuildMocksResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BuildMocksResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'done',
    'exams',
    'created',
    'archived',
    'blocked',
  };
}

