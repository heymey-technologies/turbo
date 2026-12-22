//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperTopicBody {
  /// Returns a new [DeskPaperTopicBody] instance.
  DeskPaperTopicBody({
    required this.topicId,
  });

  String? topicId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperTopicBody &&
    other.topicId == topicId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (topicId == null ? 0 : topicId!.hashCode);

  @override
  String toString() => 'DeskPaperTopicBody[topicId=$topicId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.topicId != null) {
      json[r'topicId'] = this.topicId;
    } else {
      json[r'topicId'] = null;
    }
    return json;
  }

  /// Returns a new [DeskPaperTopicBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperTopicBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperTopicBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskPaperTopicBody(
        topicId: mapValueOfType<String>(json, r'topicId'),
      );
    }
    return null;
  }

  static List<DeskPaperTopicBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperTopicBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperTopicBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperTopicBody> mapFromJson(dynamic json) {
    final map = <String, DeskPaperTopicBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperTopicBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperTopicBody-objects as value to a dart map
  static Map<String, List<DeskPaperTopicBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperTopicBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperTopicBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'topicId',
  };
}

