//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskCurrentAffairsCard {
  /// Returns a new [DeskCurrentAffairsCard] instance.
  DeskCurrentAffairsCard({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.eventDate,
    required this.sourceName,
    required this.sourceUrl,
    this.examCodes = const [],
    required this.status,
    required this.publishedAt,
    required this.updatedAt,
  });

  String id;

  String title;

  String summary;

  CurrentAffairsCategory category;

  DateTime eventDate;

  String sourceName;

  String sourceUrl;

  List<String> examCodes;

  CurrentAffairsStatus status;

  DateTime? publishedAt;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskCurrentAffairsCard &&
    other.id == id &&
    other.title == title &&
    other.summary == summary &&
    other.category == category &&
    other.eventDate == eventDate &&
    other.sourceName == sourceName &&
    other.sourceUrl == sourceUrl &&
    _deepEquality.equals(other.examCodes, examCodes) &&
    other.status == status &&
    other.publishedAt == publishedAt &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (summary.hashCode) +
    (category.hashCode) +
    (eventDate.hashCode) +
    (sourceName.hashCode) +
    (sourceUrl.hashCode) +
    (examCodes.hashCode) +
    (status.hashCode) +
    (publishedAt == null ? 0 : publishedAt!.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'DeskCurrentAffairsCard[id=$id, title=$title, summary=$summary, category=$category, eventDate=$eventDate, sourceName=$sourceName, sourceUrl=$sourceUrl, examCodes=$examCodes, status=$status, publishedAt=$publishedAt, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
      json[r'summary'] = this.summary;
      json[r'category'] = this.category;
      json[r'eventDate'] = _dateFormatter.format(this.eventDate.toUtc());
      json[r'sourceName'] = this.sourceName;
      json[r'sourceUrl'] = this.sourceUrl;
      json[r'examCodes'] = this.examCodes;
      json[r'status'] = this.status;
    if (this.publishedAt != null) {
      json[r'publishedAt'] = this.publishedAt!.toUtc().toIso8601String();
    } else {
      json[r'publishedAt'] = null;
    }
      json[r'updatedAt'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [DeskCurrentAffairsCard] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskCurrentAffairsCard? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskCurrentAffairsCard[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskCurrentAffairsCard[id]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "DeskCurrentAffairsCard[title]" has a null value in JSON.');
        assert(json[r'summary'] != null, 'Required key "DeskCurrentAffairsCard[summary]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "DeskCurrentAffairsCard[category]" has a null value in JSON.');
        assert(json[r'eventDate'] != null, 'Required key "DeskCurrentAffairsCard[eventDate]" has a null value in JSON.');
        assert(json[r'sourceName'] != null, 'Required key "DeskCurrentAffairsCard[sourceName]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "DeskCurrentAffairsCard[sourceUrl]" has a null value in JSON.');
        assert(json[r'examCodes'] != null, 'Required key "DeskCurrentAffairsCard[examCodes]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskCurrentAffairsCard[status]" has a null value in JSON.');
        assert(json[r'updatedAt'] != null, 'Required key "DeskCurrentAffairsCard[updatedAt]" has a null value in JSON.');
        return true;
      }());

      return DeskCurrentAffairsCard(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        summary: mapValueOfType<String>(json, r'summary')!,
        category: CurrentAffairsCategory.fromJson(json[r'category'])!,
        eventDate: mapDateTime(json, r'eventDate', r'')!,
        sourceName: mapValueOfType<String>(json, r'sourceName')!,
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
        examCodes: json[r'examCodes'] is Iterable
            ? (json[r'examCodes'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        status: CurrentAffairsStatus.fromJson(json[r'status'])!,
        publishedAt: mapDateTime(json, r'publishedAt', r''),
        updatedAt: mapDateTime(json, r'updatedAt', r'')!,
      );
    }
    return null;
  }

  static List<DeskCurrentAffairsCard> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskCurrentAffairsCard>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskCurrentAffairsCard.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskCurrentAffairsCard> mapFromJson(dynamic json) {
    final map = <String, DeskCurrentAffairsCard>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskCurrentAffairsCard.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskCurrentAffairsCard-objects as value to a dart map
  static Map<String, List<DeskCurrentAffairsCard>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskCurrentAffairsCard>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskCurrentAffairsCard.listFromJson(entry.value, growable: growable,);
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
    'examCodes',
    'status',
    'publishedAt',
    'updatedAt',
  };
}

