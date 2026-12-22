//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SaveQuestionBody {
  /// Returns a new [SaveQuestionBody] instance.
  SaveQuestionBody({
    this.id,
    required this.draft,
    this.submit = false,
  });

  String? id;

  QuestionDraft draft;

  bool submit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SaveQuestionBody &&
    other.id == id &&
    other.draft == draft &&
    other.submit == submit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id == null ? 0 : id!.hashCode) +
    (draft.hashCode) +
    (submit.hashCode);

  @override
  String toString() => 'SaveQuestionBody[id=$id, draft=$draft, submit=$submit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.id != null) {
      json[r'id'] = this.id;
    } else {
      json[r'id'] = null;
    }
      json[r'draft'] = this.draft;
      json[r'submit'] = this.submit;
    return json;
  }

  /// Returns a new [SaveQuestionBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SaveQuestionBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SaveQuestionBody[$key]" is missing from JSON.');
        });
        assert(json[r'draft'] != null, 'Required key "SaveQuestionBody[draft]" has a null value in JSON.');
        return true;
      }());

      return SaveQuestionBody(
        id: mapValueOfType<String>(json, r'id'),
        draft: QuestionDraft.fromJson(json[r'draft'])!,
        submit: mapValueOfType<bool>(json, r'submit') ?? false,
      );
    }
    return null;
  }

  static List<SaveQuestionBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SaveQuestionBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SaveQuestionBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SaveQuestionBody> mapFromJson(dynamic json) {
    final map = <String, SaveQuestionBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SaveQuestionBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SaveQuestionBody-objects as value to a dart map
  static Map<String, List<SaveQuestionBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SaveQuestionBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SaveQuestionBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'draft',
  };
}

