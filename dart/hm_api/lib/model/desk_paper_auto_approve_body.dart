//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperAutoApproveBody {
  /// Returns a new [DeskPaperAutoApproveBody] instance.
  DeskPaperAutoApproveBody({
    this.examCode,
    this.limit = 100,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? examCode;

  /// Minimum value: 1
  /// Maximum value: 200
  int limit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperAutoApproveBody &&
    other.examCode == examCode &&
    other.limit == limit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode == null ? 0 : examCode!.hashCode) +
    (limit.hashCode);

  @override
  String toString() => 'DeskPaperAutoApproveBody[examCode=$examCode, limit=$limit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.examCode != null) {
      json[r'examCode'] = this.examCode;
    } else {
      json[r'examCode'] = null;
    }
      json[r'limit'] = this.limit;
    return json;
  }

  /// Returns a new [DeskPaperAutoApproveBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperAutoApproveBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperAutoApproveBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskPaperAutoApproveBody(
        examCode: mapValueOfType<String>(json, r'examCode'),
        limit: mapValueOfType<int>(json, r'limit') ?? 100,
      );
    }
    return null;
  }

  static List<DeskPaperAutoApproveBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperAutoApproveBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperAutoApproveBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperAutoApproveBody> mapFromJson(dynamic json) {
    final map = <String, DeskPaperAutoApproveBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperAutoApproveBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperAutoApproveBody-objects as value to a dart map
  static Map<String, List<DeskPaperAutoApproveBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperAutoApproveBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperAutoApproveBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

