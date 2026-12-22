//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskTopicPatch {
  /// Returns a new [DeskTopicPatch] instance.
  DeskTopicPatch({
    this.name,
    this.level,
    this.order,
    this.retired,
    this.examCodes = const [],
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  TopicLevel? level;

  /// Minimum value: 1
  /// Maximum value: 10000
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? order;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? retired;

  List<String> examCodes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskTopicPatch &&
    other.name == name &&
    other.level == level &&
    other.order == order &&
    other.retired == retired &&
    _deepEquality.equals(other.examCodes, examCodes);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name == null ? 0 : name!.hashCode) +
    (level == null ? 0 : level!.hashCode) +
    (order == null ? 0 : order!.hashCode) +
    (retired == null ? 0 : retired!.hashCode) +
    (examCodes.hashCode);

  @override
  String toString() => 'DeskTopicPatch[name=$name, level=$level, order=$order, retired=$retired, examCodes=$examCodes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
    if (this.level != null) {
      json[r'level'] = this.level;
    } else {
      json[r'level'] = null;
    }
    if (this.order != null) {
      json[r'order'] = this.order;
    } else {
      json[r'order'] = null;
    }
    if (this.retired != null) {
      json[r'retired'] = this.retired;
    } else {
      json[r'retired'] = null;
    }
      json[r'examCodes'] = this.examCodes;
    return json;
  }

  /// Returns a new [DeskTopicPatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskTopicPatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskTopicPatch[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskTopicPatch(
        name: mapValueOfType<String>(json, r'name'),
        level: TopicLevel.fromJson(json[r'level']),
        order: mapValueOfType<int>(json, r'order'),
        retired: mapValueOfType<bool>(json, r'retired'),
        examCodes: json[r'examCodes'] is Iterable
            ? (json[r'examCodes'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<DeskTopicPatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTopicPatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTopicPatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskTopicPatch> mapFromJson(dynamic json) {
    final map = <String, DeskTopicPatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskTopicPatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskTopicPatch-objects as value to a dart map
  static Map<String, List<DeskTopicPatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskTopicPatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskTopicPatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

