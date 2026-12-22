//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperReviewTopic {
  /// Returns a new [DeskPaperReviewTopic] instance.
  DeskPaperReviewTopic({
    required this.id,
    required this.name,
    required this.confidence,
    required this.method,
    required this.confirmed,
  });

  String id;

  String name;

  num? confidence;

  String? method;

  bool confirmed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperReviewTopic &&
    other.id == id &&
    other.name == name &&
    other.confidence == confidence &&
    other.method == method &&
    other.confirmed == confirmed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (confidence == null ? 0 : confidence!.hashCode) +
    (method == null ? 0 : method!.hashCode) +
    (confirmed.hashCode);

  @override
  String toString() => 'DeskPaperReviewTopic[id=$id, name=$name, confidence=$confidence, method=$method, confirmed=$confirmed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
    if (this.confidence != null) {
      json[r'confidence'] = this.confidence;
    } else {
      json[r'confidence'] = null;
    }
    if (this.method != null) {
      json[r'method'] = this.method;
    } else {
      json[r'method'] = null;
    }
      json[r'confirmed'] = this.confirmed;
    return json;
  }

  /// Returns a new [DeskPaperReviewTopic] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperReviewTopic? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperReviewTopic[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskPaperReviewTopic[id]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "DeskPaperReviewTopic[name]" has a null value in JSON.');
        assert(json[r'confirmed'] != null, 'Required key "DeskPaperReviewTopic[confirmed]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperReviewTopic(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        confidence: json[r'confidence'] == null
            ? null
            : num.parse('${json[r'confidence']}'),
        method: mapValueOfType<String>(json, r'method'),
        confirmed: mapValueOfType<bool>(json, r'confirmed')!,
      );
    }
    return null;
  }

  static List<DeskPaperReviewTopic> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReviewTopic>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReviewTopic.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperReviewTopic> mapFromJson(dynamic json) {
    final map = <String, DeskPaperReviewTopic>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperReviewTopic.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperReviewTopic-objects as value to a dart map
  static Map<String, List<DeskPaperReviewTopic>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperReviewTopic>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperReviewTopic.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'confidence',
    'method',
    'confirmed',
  };
}

