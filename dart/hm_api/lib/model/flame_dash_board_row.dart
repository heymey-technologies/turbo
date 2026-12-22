//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashBoardRow {
  /// Returns a new [FlameDashBoardRow] instance.
  FlameDashBoardRow({
    required this.displayName,
    required this.score,
    required this.isMe,
  });

  String displayName;

  /// Minimum value: 0
  int score;

  bool isMe;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashBoardRow &&
    other.displayName == displayName &&
    other.score == score &&
    other.isMe == isMe;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (displayName.hashCode) +
    (score.hashCode) +
    (isMe.hashCode);

  @override
  String toString() => 'FlameDashBoardRow[displayName=$displayName, score=$score, isMe=$isMe]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'displayName'] = this.displayName;
      json[r'score'] = this.score;
      json[r'isMe'] = this.isMe;
    return json;
  }

  /// Returns a new [FlameDashBoardRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashBoardRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashBoardRow[$key]" is missing from JSON.');
        });
        assert(json[r'displayName'] != null, 'Required key "FlameDashBoardRow[displayName]" has a null value in JSON.');
        assert(json[r'score'] != null, 'Required key "FlameDashBoardRow[score]" has a null value in JSON.');
        assert(json[r'isMe'] != null, 'Required key "FlameDashBoardRow[isMe]" has a null value in JSON.');
        return true;
      }());

      return FlameDashBoardRow(
        displayName: mapValueOfType<String>(json, r'displayName')!,
        score: mapValueOfType<int>(json, r'score')!,
        isMe: mapValueOfType<bool>(json, r'isMe')!,
      );
    }
    return null;
  }

  static List<FlameDashBoardRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashBoardRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashBoardRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashBoardRow> mapFromJson(dynamic json) {
    final map = <String, FlameDashBoardRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashBoardRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashBoardRow-objects as value to a dart map
  static Map<String, List<FlameDashBoardRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashBoardRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashBoardRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'displayName',
    'score',
    'isMe',
  };
}

