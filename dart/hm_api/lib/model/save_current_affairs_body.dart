//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SaveCurrentAffairsBody {
  /// Returns a new [SaveCurrentAffairsBody] instance.
  SaveCurrentAffairsBody({
    required this.title,
    required this.summary,
    required this.category,
    required this.eventDate,
    required this.sourceName,
    required this.sourceUrl,
    this.examCodes = const [],
  });

  String title;

  String summary;

  CurrentAffairsCategory category;

  DateTime eventDate;

  String sourceName;

  String sourceUrl;

  List<String> examCodes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SaveCurrentAffairsBody &&
    other.title == title &&
    other.summary == summary &&
    other.category == category &&
    other.eventDate == eventDate &&
    other.sourceName == sourceName &&
    other.sourceUrl == sourceUrl &&
    _deepEquality.equals(other.examCodes, examCodes);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (title.hashCode) +
    (summary.hashCode) +
    (category.hashCode) +
    (eventDate.hashCode) +
    (sourceName.hashCode) +
    (sourceUrl.hashCode) +
    (examCodes.hashCode);

  @override
  String toString() => 'SaveCurrentAffairsBody[title=$title, summary=$summary, category=$category, eventDate=$eventDate, sourceName=$sourceName, sourceUrl=$sourceUrl, examCodes=$examCodes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'title'] = this.title;
      json[r'summary'] = this.summary;
      json[r'category'] = this.category;
      json[r'eventDate'] = _dateFormatter.format(this.eventDate.toUtc());
      json[r'sourceName'] = this.sourceName;
      json[r'sourceUrl'] = this.sourceUrl;
      json[r'examCodes'] = this.examCodes;
    return json;
  }

  /// Returns a new [SaveCurrentAffairsBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SaveCurrentAffairsBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SaveCurrentAffairsBody[$key]" is missing from JSON.');
        });
        assert(json[r'title'] != null, 'Required key "SaveCurrentAffairsBody[title]" has a null value in JSON.');
        assert(json[r'summary'] != null, 'Required key "SaveCurrentAffairsBody[summary]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "SaveCurrentAffairsBody[category]" has a null value in JSON.');
        assert(json[r'eventDate'] != null, 'Required key "SaveCurrentAffairsBody[eventDate]" has a null value in JSON.');
        assert(json[r'sourceName'] != null, 'Required key "SaveCurrentAffairsBody[sourceName]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "SaveCurrentAffairsBody[sourceUrl]" has a null value in JSON.');
        return true;
      }());

      return SaveCurrentAffairsBody(
        title: mapValueOfType<String>(json, r'title')!,
        summary: mapValueOfType<String>(json, r'summary')!,
        category: CurrentAffairsCategory.fromJson(json[r'category'])!,
        eventDate: mapDateTime(json, r'eventDate', r'')!,
        sourceName: mapValueOfType<String>(json, r'sourceName')!,
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
        examCodes: json[r'examCodes'] is Iterable
            ? (json[r'examCodes'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<SaveCurrentAffairsBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SaveCurrentAffairsBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SaveCurrentAffairsBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SaveCurrentAffairsBody> mapFromJson(dynamic json) {
    final map = <String, SaveCurrentAffairsBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SaveCurrentAffairsBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SaveCurrentAffairsBody-objects as value to a dart map
  static Map<String, List<SaveCurrentAffairsBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SaveCurrentAffairsBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SaveCurrentAffairsBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'title',
    'summary',
    'category',
    'eventDate',
    'sourceName',
    'sourceUrl',
  };
}

