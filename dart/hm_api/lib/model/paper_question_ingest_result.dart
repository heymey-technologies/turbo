//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperQuestionIngestResult {
  /// Returns a new [PaperQuestionIngestResult] instance.
  PaperQuestionIngestResult({
    required this.created,
    required this.updated,
    required this.unchanged,
    this.refused = const [],
  });

  int created;

  int updated;

  int unchanged;

  List<String> refused;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperQuestionIngestResult &&
    other.created == created &&
    other.updated == updated &&
    other.unchanged == unchanged &&
    _deepEquality.equals(other.refused, refused);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (created.hashCode) +
    (updated.hashCode) +
    (unchanged.hashCode) +
    (refused.hashCode);

  @override
  String toString() => 'PaperQuestionIngestResult[created=$created, updated=$updated, unchanged=$unchanged, refused=$refused]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created'] = this.created;
      json[r'updated'] = this.updated;
      json[r'unchanged'] = this.unchanged;
      json[r'refused'] = this.refused;
    return json;
  }

  /// Returns a new [PaperQuestionIngestResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperQuestionIngestResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperQuestionIngestResult[$key]" is missing from JSON.');
        });
        assert(json[r'created'] != null, 'Required key "PaperQuestionIngestResult[created]" has a null value in JSON.');
        assert(json[r'updated'] != null, 'Required key "PaperQuestionIngestResult[updated]" has a null value in JSON.');
        assert(json[r'unchanged'] != null, 'Required key "PaperQuestionIngestResult[unchanged]" has a null value in JSON.');
        assert(json[r'refused'] != null, 'Required key "PaperQuestionIngestResult[refused]" has a null value in JSON.');
        return true;
      }());

      return PaperQuestionIngestResult(
        created: mapValueOfType<int>(json, r'created')!,
        updated: mapValueOfType<int>(json, r'updated')!,
        unchanged: mapValueOfType<int>(json, r'unchanged')!,
        refused: json[r'refused'] is Iterable
            ? (json[r'refused'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<PaperQuestionIngestResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestionIngestResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestionIngestResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperQuestionIngestResult> mapFromJson(dynamic json) {
    final map = <String, PaperQuestionIngestResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperQuestionIngestResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperQuestionIngestResult-objects as value to a dart map
  static Map<String, List<PaperQuestionIngestResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperQuestionIngestResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperQuestionIngestResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created',
    'updated',
    'unchanged',
    'refused',
  };
}

