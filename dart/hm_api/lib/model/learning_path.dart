//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class LearningPath {
  /// Returns a new [LearningPath] instance.
  LearningPath({
    required this.examCode,
    this.items = const [],
    required this.continueTopicId,
    required this.serverNow,
  });

  String examCode;

  List<LearningPathItem> items;

  String? continueTopicId;

  DateTime serverNow;

  @override
  bool operator ==(Object other) => identical(this, other) || other is LearningPath &&
    other.examCode == examCode &&
    _deepEquality.equals(other.items, items) &&
    other.continueTopicId == continueTopicId &&
    other.serverNow == serverNow;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (items.hashCode) +
    (continueTopicId == null ? 0 : continueTopicId!.hashCode) +
    (serverNow.hashCode);

  @override
  String toString() => 'LearningPath[examCode=$examCode, items=$items, continueTopicId=$continueTopicId, serverNow=$serverNow]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'items'] = this.items;
    if (this.continueTopicId != null) {
      json[r'continueTopicId'] = this.continueTopicId;
    } else {
      json[r'continueTopicId'] = null;
    }
      json[r'serverNow'] = this.serverNow.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [LearningPath] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static LearningPath? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "LearningPath[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "LearningPath[examCode]" has a null value in JSON.');
        assert(json[r'items'] != null, 'Required key "LearningPath[items]" has a null value in JSON.');
        assert(json[r'serverNow'] != null, 'Required key "LearningPath[serverNow]" has a null value in JSON.');
        return true;
      }());

      return LearningPath(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        items: LearningPathItem.listFromJson(json[r'items']),
        continueTopicId: mapValueOfType<String>(json, r'continueTopicId'),
        serverNow: mapDateTime(json, r'serverNow', r'')!,
      );
    }
    return null;
  }

  static List<LearningPath> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <LearningPath>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = LearningPath.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, LearningPath> mapFromJson(dynamic json) {
    final map = <String, LearningPath>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = LearningPath.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of LearningPath-objects as value to a dart map
  static Map<String, List<LearningPath>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<LearningPath>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = LearningPath.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'items',
    'continueTopicId',
    'serverNow',
  };
}

