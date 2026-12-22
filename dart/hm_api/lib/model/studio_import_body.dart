//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudioImportBody {
  /// Returns a new [StudioImportBody] instance.
  StudioImportBody({
    this.questions = const [],
  });

  List<QuestionDraft> questions;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudioImportBody &&
    _deepEquality.equals(other.questions, questions);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (questions.hashCode);

  @override
  String toString() => 'StudioImportBody[questions=$questions]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'questions'] = this.questions;
    return json;
  }

  /// Returns a new [StudioImportBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudioImportBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudioImportBody[$key]" is missing from JSON.');
        });
        assert(json[r'questions'] != null, 'Required key "StudioImportBody[questions]" has a null value in JSON.');
        return true;
      }());

      return StudioImportBody(
        questions: QuestionDraft.listFromJson(json[r'questions']),
      );
    }
    return null;
  }

  static List<StudioImportBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioImportBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioImportBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudioImportBody> mapFromJson(dynamic json) {
    final map = <String, StudioImportBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudioImportBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudioImportBody-objects as value to a dart map
  static Map<String, List<StudioImportBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudioImportBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudioImportBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'questions',
  };
}

