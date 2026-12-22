//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModAppeal {
  /// Returns a new [ModAppeal] instance.
  ModAppeal({
    required this.id,
    required this.sanctionId,
    required this.userId,
    required this.message,
    required this.status,
    required this.note,
    required this.decidedAt,
    required this.createdAt,
  });

  String id;

  String sanctionId;

  String userId;

  String message;

  String status;

  String? note;

  DateTime? decidedAt;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModAppeal &&
    other.id == id &&
    other.sanctionId == sanctionId &&
    other.userId == userId &&
    other.message == message &&
    other.status == status &&
    other.note == note &&
    other.decidedAt == decidedAt &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (sanctionId.hashCode) +
    (userId.hashCode) +
    (message.hashCode) +
    (status.hashCode) +
    (note == null ? 0 : note!.hashCode) +
    (decidedAt == null ? 0 : decidedAt!.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'ModAppeal[id=$id, sanctionId=$sanctionId, userId=$userId, message=$message, status=$status, note=$note, decidedAt=$decidedAt, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'sanctionId'] = this.sanctionId;
      json[r'userId'] = this.userId;
      json[r'message'] = this.message;
      json[r'status'] = this.status;
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
    if (this.decidedAt != null) {
      json[r'decidedAt'] = this.decidedAt!.toUtc().toIso8601String();
    } else {
      json[r'decidedAt'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ModAppeal] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModAppeal? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModAppeal[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ModAppeal[id]" has a null value in JSON.');
        assert(json[r'sanctionId'] != null, 'Required key "ModAppeal[sanctionId]" has a null value in JSON.');
        assert(json[r'userId'] != null, 'Required key "ModAppeal[userId]" has a null value in JSON.');
        assert(json[r'message'] != null, 'Required key "ModAppeal[message]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "ModAppeal[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "ModAppeal[createdAt]" has a null value in JSON.');
        return true;
      }());

      return ModAppeal(
        id: mapValueOfType<String>(json, r'id')!,
        sanctionId: mapValueOfType<String>(json, r'sanctionId')!,
        userId: mapValueOfType<String>(json, r'userId')!,
        message: mapValueOfType<String>(json, r'message')!,
        status: mapValueOfType<String>(json, r'status')!,
        note: mapValueOfType<String>(json, r'note'),
        decidedAt: mapDateTime(json, r'decidedAt', r''),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<ModAppeal> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModAppeal>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModAppeal.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModAppeal> mapFromJson(dynamic json) {
    final map = <String, ModAppeal>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModAppeal.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModAppeal-objects as value to a dart map
  static Map<String, List<ModAppeal>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModAppeal>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModAppeal.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'sanctionId',
    'userId',
    'message',
    'status',
    'note',
    'decidedAt',
    'createdAt',
  };
}

