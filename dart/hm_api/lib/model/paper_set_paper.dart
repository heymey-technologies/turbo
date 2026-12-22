//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperSetPaper {
  /// Returns a new [PaperSetPaper] instance.
  PaperSetPaper({
    required this.id,
    required this.part_,
    required this.title,
    required this.fileUrl,
    required this.sourceUrl,
    required this.language,
  });

  String id;

  String part_;

  String title;

  String fileUrl;

  String sourceUrl;

  String? language;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperSetPaper &&
    other.id == id &&
    other.part_ == part_ &&
    other.title == title &&
    other.fileUrl == fileUrl &&
    other.sourceUrl == sourceUrl &&
    other.language == language;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (part_.hashCode) +
    (title.hashCode) +
    (fileUrl.hashCode) +
    (sourceUrl.hashCode) +
    (language == null ? 0 : language!.hashCode);

  @override
  String toString() => 'PaperSetPaper[id=$id, part_=$part_, title=$title, fileUrl=$fileUrl, sourceUrl=$sourceUrl, language=$language]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'part'] = this.part_;
      json[r'title'] = this.title;
      json[r'fileUrl'] = this.fileUrl;
      json[r'sourceUrl'] = this.sourceUrl;
    if (this.language != null) {
      json[r'language'] = this.language;
    } else {
      json[r'language'] = null;
    }
    return json;
  }

  /// Returns a new [PaperSetPaper] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperSetPaper? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperSetPaper[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "PaperSetPaper[id]" has a null value in JSON.');
        assert(json[r'part'] != null, 'Required key "PaperSetPaper[part]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "PaperSetPaper[title]" has a null value in JSON.');
        assert(json[r'fileUrl'] != null, 'Required key "PaperSetPaper[fileUrl]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "PaperSetPaper[sourceUrl]" has a null value in JSON.');
        return true;
      }());

      return PaperSetPaper(
        id: mapValueOfType<String>(json, r'id')!,
        part_: mapValueOfType<String>(json, r'part')!,
        title: mapValueOfType<String>(json, r'title')!,
        fileUrl: mapValueOfType<String>(json, r'fileUrl')!,
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
        language: mapValueOfType<String>(json, r'language'),
      );
    }
    return null;
  }

  static List<PaperSetPaper> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperSetPaper>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperSetPaper.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperSetPaper> mapFromJson(dynamic json) {
    final map = <String, PaperSetPaper>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperSetPaper.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperSetPaper-objects as value to a dart map
  static Map<String, List<PaperSetPaper>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperSetPaper>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperSetPaper.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'part',
    'title',
    'fileUrl',
    'sourceUrl',
    'language',
  };
}

