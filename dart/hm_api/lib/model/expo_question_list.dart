//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ExpoQuestionList {
  /// Returns a new [ExpoQuestionList] instance.
  ExpoQuestionList({
    this.items = const [],
    this.sets = const [],
  });

  List<ExpoQuestion> items;

  List<ExpoSetCount> sets;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ExpoQuestionList &&
    _deepEquality.equals(other.items, items) &&
    _deepEquality.equals(other.sets, sets);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (sets.hashCode);

  @override
  String toString() => 'ExpoQuestionList[items=$items, sets=$sets]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'sets'] = this.sets;
    return json;
  }

  /// Returns a new [ExpoQuestionList] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ExpoQuestionList? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ExpoQuestionList[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "ExpoQuestionList[items]" has a null value in JSON.');
        assert(json[r'sets'] != null, 'Required key "ExpoQuestionList[sets]" has a null value in JSON.');
        return true;
      }());

      return ExpoQuestionList(
        items: ExpoQuestion.listFromJson(json[r'items']),
        sets: ExpoSetCount.listFromJson(json[r'sets']),
      );
    }
    return null;
  }

  static List<ExpoQuestionList> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoQuestionList>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoQuestionList.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ExpoQuestionList> mapFromJson(dynamic json) {
    final map = <String, ExpoQuestionList>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ExpoQuestionList.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ExpoQuestionList-objects as value to a dart map
  static Map<String, List<ExpoQuestionList>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ExpoQuestionList>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ExpoQuestionList.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'sets',
  };
}

