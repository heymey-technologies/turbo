//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoomSignal {
  /// Returns a new [RoomSignal] instance.
  RoomSignal({
    required this.id,
    required this.fromUserId,
    required this.kind,
    required this.payload,
    required this.createdAt,
  });

  String id;

  String fromUserId;

  RoomSignalKind kind;

  String payload;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoomSignal &&
    other.id == id &&
    other.fromUserId == fromUserId &&
    other.kind == kind &&
    other.payload == payload &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (fromUserId.hashCode) +
    (kind.hashCode) +
    (payload.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'RoomSignal[id=$id, fromUserId=$fromUserId, kind=$kind, payload=$payload, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'fromUserId'] = this.fromUserId;
      json[r'kind'] = this.kind;
      json[r'payload'] = this.payload;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [RoomSignal] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoomSignal? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RoomSignal[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "RoomSignal[id]" has a null value in JSON.');
        assert(json[r'fromUserId'] != null, 'Required key "RoomSignal[fromUserId]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "RoomSignal[kind]" has a null value in JSON.');
        assert(json[r'payload'] != null, 'Required key "RoomSignal[payload]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "RoomSignal[createdAt]" has a null value in JSON.');
        return true;
      }());

      return RoomSignal(
        id: mapValueOfType<String>(json, r'id')!,
        fromUserId: mapValueOfType<String>(json, r'fromUserId')!,
        kind: RoomSignalKind.fromJson(json[r'kind'])!,
        payload: mapValueOfType<String>(json, r'payload')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<RoomSignal> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoomSignal>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoomSignal.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoomSignal> mapFromJson(dynamic json) {
    final map = <String, RoomSignal>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoomSignal.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoomSignal-objects as value to a dart map
  static Map<String, List<RoomSignal>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoomSignal>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoomSignal.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'fromUserId',
    'kind',
    'payload',
    'createdAt',
  };
}

