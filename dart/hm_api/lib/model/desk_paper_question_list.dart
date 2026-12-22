//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperQuestionList {
  /// Returns a new [DeskPaperQuestionList] instance.
  DeskPaperQuestionList({
    this.items = const [],
    required this.nextCursor,
    required this.counts,
  });

  List<DeskPaperQuestion> items;

  String? nextCursor;

  DeskPaperQuestionListCounts counts;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperQuestionList &&
    _deepEquality.equals(other.items, items) &&
    other.nextCursor == nextCursor &&
    other.counts == counts;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (nextCursor == null ? 0 : nextCursor!.hashCode) +
    (counts.hashCode);

  @override
  String toString() => 'DeskPaperQuestionList[items=$items, nextCursor=$nextCursor, counts=$counts]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
    if (this.nextCursor != null) {
      json[r'nextCursor'] = this.nextCursor;
    } else {
      json[r'nextCursor'] = null;
    }
      json[r'counts'] = this.counts;
    return json;
  }

  /// Returns a new [DeskPaperQuestionList] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperQuestionList? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperQuestionList[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "DeskPaperQuestionList[items]" has a null value in JSON.');
        assert(json[r'counts'] != null, 'Required key "DeskPaperQuestionList[counts]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperQuestionList(
        items: DeskPaperQuestion.listFromJson(json[r'items']),
        nextCursor: mapValueOfType<String>(json, r'nextCursor'),
        counts: DeskPaperQuestionListCounts.fromJson(json[r'counts'])!,
      );
    }
    return null;
  }

  static List<DeskPaperQuestionList> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperQuestionList>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperQuestionList.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperQuestionList> mapFromJson(dynamic json) {
    final map = <String, DeskPaperQuestionList>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperQuestionList.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperQuestionList-objects as value to a dart map
  static Map<String, List<DeskPaperQuestionList>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperQuestionList>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperQuestionList.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'nextCursor',
    'counts',
  };
}

