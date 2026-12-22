//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperAutoApproveResultFailedInner {
  /// Returns a new [DeskPaperAutoApproveResultFailedInner] instance.
  DeskPaperAutoApproveResultFailedInner({
    required this.id,
    required this.reason,
  });

  String id;

  String reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperAutoApproveResultFailedInner &&
    other.id == id &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (reason.hashCode);

  @override
  String toString() => 'DeskPaperAutoApproveResultFailedInner[id=$id, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'reason'] = this.reason;
    return json;
  }

  /// Returns a new [DeskPaperAutoApproveResultFailedInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperAutoApproveResultFailedInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperAutoApproveResultFailedInner[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskPaperAutoApproveResultFailedInner[id]" has a null value in JSON.');
        assert(json[r'reason'] != null, 'Required key "DeskPaperAutoApproveResultFailedInner[reason]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperAutoApproveResultFailedInner(
        id: mapValueOfType<String>(json, r'id')!,
        reason: mapValueOfType<String>(json, r'reason')!,
      );
    }
    return null;
  }

  static List<DeskPaperAutoApproveResultFailedInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperAutoApproveResultFailedInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperAutoApproveResultFailedInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperAutoApproveResultFailedInner> mapFromJson(dynamic json) {
    final map = <String, DeskPaperAutoApproveResultFailedInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperAutoApproveResultFailedInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperAutoApproveResultFailedInner-objects as value to a dart map
  static Map<String, List<DeskPaperAutoApproveResultFailedInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperAutoApproveResultFailedInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperAutoApproveResultFailedInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'reason',
  };
}

