//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ExpoQuestion {
  /// Returns a new [ExpoQuestion] instance.
  ExpoQuestion({
    required this.id,
    required this.setName,
    required this.stem,
    this.imageUrl,
    this.imageAlt,
    this.options = const [],
    required this.correctOptionId,
    required this.explanation,
    required this.active,
    required this.updatedAt,
  });

  String id;

  String setName;

  String stem;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? imageUrl;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? imageAlt;

  List<ExpoQuestionOption> options;

  String correctOptionId;

  String explanation;

  bool active;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ExpoQuestion &&
    other.id == id &&
    other.setName == setName &&
    other.stem == stem &&
    other.imageUrl == imageUrl &&
    other.imageAlt == imageAlt &&
    _deepEquality.equals(other.options, options) &&
    other.correctOptionId == correctOptionId &&
    other.explanation == explanation &&
    other.active == active &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (setName.hashCode) +
    (stem.hashCode) +
    (imageUrl == null ? 0 : imageUrl!.hashCode) +
    (imageAlt == null ? 0 : imageAlt!.hashCode) +
    (options.hashCode) +
    (correctOptionId.hashCode) +
    (explanation.hashCode) +
    (active.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'ExpoQuestion[id=$id, setName=$setName, stem=$stem, imageUrl=$imageUrl, imageAlt=$imageAlt, options=$options, correctOptionId=$correctOptionId, explanation=$explanation, active=$active, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'setName'] = this.setName;
      json[r'stem'] = this.stem;
    if (this.imageUrl != null) {
      json[r'imageUrl'] = this.imageUrl;
    } else {
      json[r'imageUrl'] = null;
    }
    if (this.imageAlt != null) {
      json[r'imageAlt'] = this.imageAlt;
    } else {
      json[r'imageAlt'] = null;
    }
      json[r'options'] = this.options;
      json[r'correctOptionId'] = this.correctOptionId;
      json[r'explanation'] = this.explanation;
      json[r'active'] = this.active;
      json[r'updatedAt'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ExpoQuestion] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ExpoQuestion? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ExpoQuestion[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ExpoQuestion[id]" has a null value in JSON.');
        assert(json[r'setName'] != null, 'Required key "ExpoQuestion[setName]" has a null value in JSON.');
        assert(json[r'stem'] != null, 'Required key "ExpoQuestion[stem]" has a null value in JSON.');
        assert(json[r'options'] != null, 'Required key "ExpoQuestion[options]" has a null value in JSON.');
        assert(json[r'correctOptionId'] != null, 'Required key "ExpoQuestion[correctOptionId]" has a null value in JSON.');
        assert(json[r'explanation'] != null, 'Required key "ExpoQuestion[explanation]" has a null value in JSON.');
        assert(json[r'active'] != null, 'Required key "ExpoQuestion[active]" has a null value in JSON.');
        assert(json[r'updatedAt'] != null, 'Required key "ExpoQuestion[updatedAt]" has a null value in JSON.');
        return true;
      }());

      return ExpoQuestion(
        id: mapValueOfType<String>(json, r'id')!,
        setName: mapValueOfType<String>(json, r'setName')!,
        stem: mapValueOfType<String>(json, r'stem')!,
        imageUrl: mapValueOfType<String>(json, r'imageUrl'),
        imageAlt: mapValueOfType<String>(json, r'imageAlt'),
        options: ExpoQuestionOption.listFromJson(json[r'options']),
        correctOptionId: mapValueOfType<String>(json, r'correctOptionId')!,
        explanation: mapValueOfType<String>(json, r'explanation')!,
        active: mapValueOfType<bool>(json, r'active')!,
        updatedAt: mapDateTime(json, r'updatedAt', r'')!,
      );
    }
    return null;
  }

  static List<ExpoQuestion> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoQuestion>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoQuestion.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ExpoQuestion> mapFromJson(dynamic json) {
    final map = <String, ExpoQuestion>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ExpoQuestion.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ExpoQuestion-objects as value to a dart map
  static Map<String, List<ExpoQuestion>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ExpoQuestion>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ExpoQuestion.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'setName',
    'stem',
    'options',
    'correctOptionId',
    'explanation',
    'active',
    'updatedAt',
  };
}

