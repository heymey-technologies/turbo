//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskFeedHidden {
  /// Returns a new [DeskFeedHidden] instance.
  DeskFeedHidden({
    required this.caseId,
    required this.status,
  });

  String caseId;

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskFeedHidden &&
    other.caseId == caseId &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (caseId.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'DeskFeedHidden[caseId=$caseId, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'caseId'] = this.caseId;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [DeskFeedHidden] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskFeedHidden? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskFeedHidden[$key]" is missing from JSON.');
        });
        assert(json[r'caseId'] != null, 'Required key "DeskFeedHidden[caseId]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskFeedHidden[status]" has a null value in JSON.');
        return true;
      }());

      return DeskFeedHidden(
        caseId: mapValueOfType<String>(json, r'caseId')!,
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<DeskFeedHidden> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskFeedHidden>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskFeedHidden.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskFeedHidden> mapFromJson(dynamic json) {
    final map = <String, DeskFeedHidden>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskFeedHidden.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskFeedHidden-objects as value to a dart map
  static Map<String, List<DeskFeedHidden>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskFeedHidden>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskFeedHidden.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'caseId',
    'status',
  };
}

