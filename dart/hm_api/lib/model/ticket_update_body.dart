//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TicketUpdateBody {
  /// Returns a new [TicketUpdateBody] instance.
  TicketUpdateBody({
    this.ids = const [],
    this.status,
    this.assignToMe,
    this.unassign,
    this.priority,
  });

  List<String> ids;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  TicketStatus? status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? assignToMe;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? unassign;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  TicketPriority? priority;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TicketUpdateBody &&
    _deepEquality.equals(other.ids, ids) &&
    other.status == status &&
    other.assignToMe == assignToMe &&
    other.unassign == unassign &&
    other.priority == priority;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ids.hashCode) +
    (status == null ? 0 : status!.hashCode) +
    (assignToMe == null ? 0 : assignToMe!.hashCode) +
    (unassign == null ? 0 : unassign!.hashCode) +
    (priority == null ? 0 : priority!.hashCode);

  @override
  String toString() => 'TicketUpdateBody[ids=$ids, status=$status, assignToMe=$assignToMe, unassign=$unassign, priority=$priority]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ids'] = this.ids;
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.assignToMe != null) {
      json[r'assignToMe'] = this.assignToMe;
    } else {
      json[r'assignToMe'] = null;
    }
    if (this.unassign != null) {
      json[r'unassign'] = this.unassign;
    } else {
      json[r'unassign'] = null;
    }
    if (this.priority != null) {
      json[r'priority'] = this.priority;
    } else {
      json[r'priority'] = null;
    }
    return json;
  }

  /// Returns a new [TicketUpdateBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TicketUpdateBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TicketUpdateBody[$key]" is missing from JSON.');
        });
        assert(json[r'ids'] != null, 'Required key "TicketUpdateBody[ids]" has a null value in JSON.');
        return true;
      }());

      return TicketUpdateBody(
        ids: json[r'ids'] is Iterable
            ? (json[r'ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        status: TicketStatus.fromJson(json[r'status']),
        assignToMe: mapValueOfType<bool>(json, r'assignToMe'),
        unassign: mapValueOfType<bool>(json, r'unassign'),
        priority: TicketPriority.fromJson(json[r'priority']),
      );
    }
    return null;
  }

  static List<TicketUpdateBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketUpdateBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketUpdateBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TicketUpdateBody> mapFromJson(dynamic json) {
    final map = <String, TicketUpdateBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TicketUpdateBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TicketUpdateBody-objects as value to a dart map
  static Map<String, List<TicketUpdateBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TicketUpdateBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TicketUpdateBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ids',
  };
}

