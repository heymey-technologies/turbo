//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperNoticeIngestResult {
  /// Returns a new [PaperNoticeIngestResult] instance.
  PaperNoticeIngestResult({
    required this.created,
    required this.duplicates,
    this.refused = const [],
    this.published,
  });

  int created;

  int duplicates;

  List<String> refused;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? published;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperNoticeIngestResult &&
    other.created == created &&
    other.duplicates == duplicates &&
    _deepEquality.equals(other.refused, refused) &&
    other.published == published;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (created.hashCode) +
    (duplicates.hashCode) +
    (refused.hashCode) +
    (published == null ? 0 : published!.hashCode);

  @override
  String toString() => 'PaperNoticeIngestResult[created=$created, duplicates=$duplicates, refused=$refused, published=$published]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created'] = this.created;
      json[r'duplicates'] = this.duplicates;
      json[r'refused'] = this.refused;
    if (this.published != null) {
      json[r'published'] = this.published;
    } else {
      json[r'published'] = null;
    }
    return json;
  }

  /// Returns a new [PaperNoticeIngestResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperNoticeIngestResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperNoticeIngestResult[$key]" is missing from JSON.');
        });
        assert(json[r'created'] != null, 'Required key "PaperNoticeIngestResult[created]" has a null value in JSON.');
        assert(json[r'duplicates'] != null, 'Required key "PaperNoticeIngestResult[duplicates]" has a null value in JSON.');
        assert(json[r'refused'] != null, 'Required key "PaperNoticeIngestResult[refused]" has a null value in JSON.');
        return true;
      }());

      return PaperNoticeIngestResult(
        created: mapValueOfType<int>(json, r'created')!,
        duplicates: mapValueOfType<int>(json, r'duplicates')!,
        refused: json[r'refused'] is Iterable
            ? (json[r'refused'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        published: mapValueOfType<int>(json, r'published'),
      );
    }
    return null;
  }

  static List<PaperNoticeIngestResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperNoticeIngestResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperNoticeIngestResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperNoticeIngestResult> mapFromJson(dynamic json) {
    final map = <String, PaperNoticeIngestResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperNoticeIngestResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperNoticeIngestResult-objects as value to a dart map
  static Map<String, List<PaperNoticeIngestResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperNoticeIngestResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperNoticeIngestResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created',
    'duplicates',
    'refused',
  };
}

