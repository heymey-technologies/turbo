//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AlertDraftDecided {
  /// Returns a new [AlertDraftDecided] instance.
  AlertDraftDecided({
    required this.id,
    required this.status,
    required this.alertId,
  });

  String id;

  String status;

  String? alertId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AlertDraftDecided &&
    other.id == id &&
    other.status == status &&
    other.alertId == alertId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (status.hashCode) +
    (alertId == null ? 0 : alertId!.hashCode);

  @override
  String toString() => 'AlertDraftDecided[id=$id, status=$status, alertId=$alertId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'status'] = this.status;
    if (this.alertId != null) {
      json[r'alertId'] = this.alertId;
    } else {
      json[r'alertId'] = null;
    }
    return json;
  }

  /// Returns a new [AlertDraftDecided] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AlertDraftDecided? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AlertDraftDecided[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "AlertDraftDecided[id]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "AlertDraftDecided[status]" has a null value in JSON.');
        return true;
      }());

      return AlertDraftDecided(
        id: mapValueOfType<String>(json, r'id')!,
        status: mapValueOfType<String>(json, r'status')!,
        alertId: mapValueOfType<String>(json, r'alertId'),
      );
    }
    return null;
  }

  static List<AlertDraftDecided> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AlertDraftDecided>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AlertDraftDecided.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AlertDraftDecided> mapFromJson(dynamic json) {
    final map = <String, AlertDraftDecided>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AlertDraftDecided.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AlertDraftDecided-objects as value to a dart map
  static Map<String, List<AlertDraftDecided>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AlertDraftDecided>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AlertDraftDecided.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'status',
    'alertId',
  };
}

