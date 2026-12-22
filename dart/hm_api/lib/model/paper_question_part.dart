//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperQuestionPart {
  /// Returns a new [PaperQuestionPart] instance.
  PaperQuestionPart({
    required this.label,
    required this.text,
    required this.marks,
  });

  String label;

  String text;

  /// Minimum value: 0
  /// Maximum value: 100
  num? marks;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperQuestionPart &&
    other.label == label &&
    other.text == text &&
    other.marks == marks;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (label.hashCode) +
    (text.hashCode) +
    (marks == null ? 0 : marks!.hashCode);

  @override
  String toString() => 'PaperQuestionPart[label=$label, text=$text, marks=$marks]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'label'] = this.label;
      json[r'text'] = this.text;
    if (this.marks != null) {
      json[r'marks'] = this.marks;
    } else {
      json[r'marks'] = null;
    }
    return json;
  }

  /// Returns a new [PaperQuestionPart] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperQuestionPart? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperQuestionPart[$key]" is missing from JSON.');
        });
        assert(json[r'label'] != null, 'Required key "PaperQuestionPart[label]" has a null value in JSON.');
        assert(json[r'text'] != null, 'Required key "PaperQuestionPart[text]" has a null value in JSON.');
        return true;
      }());

      return PaperQuestionPart(
        label: mapValueOfType<String>(json, r'label')!,
        text: mapValueOfType<String>(json, r'text')!,
        marks: json[r'marks'] == null
            ? null
            : num.parse('${json[r'marks']}'),
      );
    }
    return null;
  }

  static List<PaperQuestionPart> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestionPart>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestionPart.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperQuestionPart> mapFromJson(dynamic json) {
    final map = <String, PaperQuestionPart>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperQuestionPart.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperQuestionPart-objects as value to a dart map
  static Map<String, List<PaperQuestionPart>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperQuestionPart>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperQuestionPart.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'label',
    'text',
    'marks',
  };
}

