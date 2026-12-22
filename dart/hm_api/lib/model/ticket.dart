//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Ticket {
  /// Returns a new [Ticket] instance.
  Ticket({
    required this.id,
    required this.number,
    required this.subject,
    required this.category,
    required this.priority,
    required this.status,
    required this.assigneeId,
    required this.firstReplyAt,
    required this.solvedAt,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
  });

  String id;

  int number;

  String subject;

  String category;

  String priority;

  String status;

  String? assigneeId;

  DateTime? firstReplyAt;

  DateTime? solvedAt;

  DateTime createdAt;

  DateTime updatedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? userName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Ticket &&
    other.id == id &&
    other.number == number &&
    other.subject == subject &&
    other.category == category &&
    other.priority == priority &&
    other.status == status &&
    other.assigneeId == assigneeId &&
    other.firstReplyAt == firstReplyAt &&
    other.solvedAt == solvedAt &&
    other.createdAt == createdAt &&
    other.updatedAt == updatedAt &&
    other.userName == userName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (number.hashCode) +
    (subject.hashCode) +
    (category.hashCode) +
    (priority.hashCode) +
    (status.hashCode) +
    (assigneeId == null ? 0 : assigneeId!.hashCode) +
    (firstReplyAt == null ? 0 : firstReplyAt!.hashCode) +
    (solvedAt == null ? 0 : solvedAt!.hashCode) +
    (createdAt.hashCode) +
    (updatedAt.hashCode) +
    (userName == null ? 0 : userName!.hashCode);

  @override
  String toString() => 'Ticket[id=$id, number=$number, subject=$subject, category=$category, priority=$priority, status=$status, assigneeId=$assigneeId, firstReplyAt=$firstReplyAt, solvedAt=$solvedAt, createdAt=$createdAt, updatedAt=$updatedAt, userName=$userName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'number'] = this.number;
      json[r'subject'] = this.subject;
      json[r'category'] = this.category;
      json[r'priority'] = this.priority;
      json[r'status'] = this.status;
    if (this.assigneeId != null) {
      json[r'assigneeId'] = this.assigneeId;
    } else {
      json[r'assigneeId'] = null;
    }
    if (this.firstReplyAt != null) {
      json[r'firstReplyAt'] = this.firstReplyAt!.toUtc().toIso8601String();
    } else {
      json[r'firstReplyAt'] = null;
    }
    if (this.solvedAt != null) {
      json[r'solvedAt'] = this.solvedAt!.toUtc().toIso8601String();
    } else {
      json[r'solvedAt'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'updatedAt'] = this.updatedAt.toUtc().toIso8601String();
    if (this.userName != null) {
      json[r'userName'] = this.userName;
    } else {
      json[r'userName'] = null;
    }
    return json;
  }

  /// Returns a new [Ticket] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Ticket? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Ticket[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "Ticket[id]" has a null value in JSON.');
        assert(json[r'number'] != null, 'Required key "Ticket[number]" has a null value in JSON.');
        assert(json[r'subject'] != null, 'Required key "Ticket[subject]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "Ticket[category]" has a null value in JSON.');
        assert(json[r'priority'] != null, 'Required key "Ticket[priority]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "Ticket[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "Ticket[createdAt]" has a null value in JSON.');
        assert(json[r'updatedAt'] != null, 'Required key "Ticket[updatedAt]" has a null value in JSON.');
        return true;
      }());

      return Ticket(
        id: mapValueOfType<String>(json, r'id')!,
        number: mapValueOfType<int>(json, r'number')!,
        subject: mapValueOfType<String>(json, r'subject')!,
        category: mapValueOfType<String>(json, r'category')!,
        priority: mapValueOfType<String>(json, r'priority')!,
        status: mapValueOfType<String>(json, r'status')!,
        assigneeId: mapValueOfType<String>(json, r'assigneeId'),
        firstReplyAt: mapDateTime(json, r'firstReplyAt', r''),
        solvedAt: mapDateTime(json, r'solvedAt', r''),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        updatedAt: mapDateTime(json, r'updatedAt', r'')!,
        userName: mapValueOfType<String>(json, r'userName'),
      );
    }
    return null;
  }

  static List<Ticket> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Ticket>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Ticket.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Ticket> mapFromJson(dynamic json) {
    final map = <String, Ticket>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Ticket.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Ticket-objects as value to a dart map
  static Map<String, List<Ticket>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Ticket>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Ticket.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'number',
    'subject',
    'category',
    'priority',
    'status',
    'assigneeId',
    'firstReplyAt',
    'solvedAt',
    'createdAt',
    'updatedAt',
  };
}

