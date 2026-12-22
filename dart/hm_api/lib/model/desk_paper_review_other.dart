//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperReviewOther {
  /// Returns a new [DeskPaperReviewOther] instance.
  DeskPaperReviewOther({
    required this.script,
    required this.stem,
    this.options = const {},
  });

  String script;

  String stem;

  Map<String, String> options;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperReviewOther &&
    other.script == script &&
    other.stem == stem &&
    _deepEquality.equals(other.options, options);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (script.hashCode) +
    (stem.hashCode) +
    (options.hashCode);

  @override
  String toString() => 'DeskPaperReviewOther[script=$script, stem=$stem, options=$options]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'script'] = this.script;
      json[r'stem'] = this.stem;
      json[r'options'] = this.options;
    return json;
  }

  /// Returns a new [DeskPaperReviewOther] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperReviewOther? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperReviewOther[$key]" is missing from JSON.');
        });
        assert(json[r'script'] != null, 'Required key "DeskPaperReviewOther[script]" has a null value in JSON.');
        assert(json[r'stem'] != null, 'Required key "DeskPaperReviewOther[stem]" has a null value in JSON.');
        assert(json[r'options'] != null, 'Required key "DeskPaperReviewOther[options]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperReviewOther(
        script: mapValueOfType<String>(json, r'script')!,
        stem: mapValueOfType<String>(json, r'stem')!,
        options: mapCastOfType<String, String>(json, r'options')!,
      );
    }
    return null;
  }

  static List<DeskPaperReviewOther> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReviewOther>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReviewOther.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperReviewOther> mapFromJson(dynamic json) {
    final map = <String, DeskPaperReviewOther>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperReviewOther.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperReviewOther-objects as value to a dart map
  static Map<String, List<DeskPaperReviewOther>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperReviewOther>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperReviewOther.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'script',
    'stem',
    'options',
  };
}

