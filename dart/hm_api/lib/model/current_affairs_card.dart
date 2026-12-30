//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CurrentAffairsCard {
  /// Returns a new [CurrentAffairsCard] instance.
  CurrentAffairsCard({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.eventDate,
    required this.sourceName,
    required this.sourceUrl,
  });

  String id;

  String title;

  String summary;

  CurrentAffairsCategory category;

  DateTime eventDate;

  String sourceName;

  String sourceUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CurrentAffairsCard &&
    other.id == id &&
    other.title == title &&
    other.summary == summary &&
    other.category == category &&
    other.eventDate == eventDate &&
    other.sourceName == sourceName &&
    other.sourceUrl == sourceUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (summary.hashCode) +
    (category.hashCode) +
    (eventDate.hashCode) +
    (sourceName.hashCode) +
    (sourceUrl.hashCode);

  @override
  String toString() => 'CurrentAffairsCard[id=$id, title=$title, summary=$summary, category=$category, eventDate=$eventDate, sourceName=$sourceName, sourceUrl=$sourceUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
      json[r'summary'] = this.summary;
      json[r'category'] = this.category;
      json[r'eventDate'] = _dateFormatter.format(this.eventDate.toUtc());
      json[r'sourceName'] = this.sourceName;
      json[r'sourceUrl'] = this.sourceUrl;
    return json;
  }

  /// Returns a new [CurrentAffairsCard] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CurrentAffairsCard? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CurrentAffairsCard[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "CurrentAffairsCard[id]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "CurrentAffairsCard[title]" has a null value in JSON.');
        assert(json[r'summary'] != null, 'Required key "CurrentAffairsCard[summary]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "CurrentAffairsCard[category]" has a null value in JSON.');
        assert(json[r'eventDate'] != null, 'Required key "CurrentAffairsCard[eventDate]" has a null value in JSON.');
        assert(json[r'sourceName'] != null, 'Required key "CurrentAffairsCard[sourceName]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "CurrentAffairsCard[sourceUrl]" has a null value in JSON.');
        return true;
      }());

      return CurrentAffairsCard(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        summary: mapValueOfType<String>(json, r'summary')!,
        category: CurrentAffairsCategory.fromJson(json[r'category'])!,
        eventDate: mapDateTime(json, r'eventDate', r'')!,
        sourceName: mapValueOfType<String>(json, r'sourceName')!,
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
      );
    }
    return null;
  }

  static List<CurrentAffairsCard> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CurrentAffairsCard>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CurrentAffairsCard.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CurrentAffairsCard> mapFromJson(dynamic json) {
    final map = <String, CurrentAffairsCard>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CurrentAffairsCard.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CurrentAffairsCard-objects as value to a dart map
  static Map<String, List<CurrentAffairsCard>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CurrentAffairsCard>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CurrentAffairsCard.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'title',
    'summary',
    'category',
    'eventDate',
    'sourceName',
    'sourceUrl',
  };
}

