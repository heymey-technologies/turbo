//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskQuestionPage {
  /// Returns a new [DeskQuestionPage] instance.
  DeskQuestionPage({
    this.items = const [],
    required this.total,
    this.counts = const {},
  });

  List<DeskQuestionRow> items;

  int total;

  Map<String, int> counts;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskQuestionPage &&
    _deepEquality.equals(other.items, items) &&
    other.total == total &&
    _deepEquality.equals(other.counts, counts);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (total.hashCode) +
    (counts.hashCode);

  @override
  String toString() => 'DeskQuestionPage[items=$items, total=$total, counts=$counts]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'total'] = this.total;
      json[r'counts'] = this.counts;
    return json;
  }

  /// Returns a new [DeskQuestionPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskQuestionPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskQuestionPage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "DeskQuestionPage[items]" has a null value in JSON.');
        assert(json[r'total'] != null, 'Required key "DeskQuestionPage[total]" has a null value in JSON.');
        assert(json[r'counts'] != null, 'Required key "DeskQuestionPage[counts]" has a null value in JSON.');
        return true;
      }());

      return DeskQuestionPage(
        items: DeskQuestionRow.listFromJson(json[r'items']),
        total: mapValueOfType<int>(json, r'total')!,
        counts: mapCastOfType<String, int>(json, r'counts')!,
      );
    }
    return null;
  }

  static List<DeskQuestionPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskQuestionPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskQuestionPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskQuestionPage> mapFromJson(dynamic json) {
    final map = <String, DeskQuestionPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskQuestionPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskQuestionPage-objects as value to a dart map
  static Map<String, List<DeskQuestionPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskQuestionPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskQuestionPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'total',
    'counts',
  };
}

