//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Room {
  /// Returns a new [Room] instance.
  Room({
    required this.id,
    required this.title,
    required this.squadId,
    required this.maxPeople,
    required this.inviteCode,
    required this.status,
    required this.isOwner,
    required this.createdAt,
    required this.endsAt,
  });

  String id;

  String title;

  String? squadId;

  int maxPeople;

  String? inviteCode;

  RoomStatusEnum status;

  bool isOwner;

  DateTime createdAt;

  DateTime endsAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Room &&
    other.id == id &&
    other.title == title &&
    other.squadId == squadId &&
    other.maxPeople == maxPeople &&
    other.inviteCode == inviteCode &&
    other.status == status &&
    other.isOwner == isOwner &&
    other.createdAt == createdAt &&
    other.endsAt == endsAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (squadId == null ? 0 : squadId!.hashCode) +
    (maxPeople.hashCode) +
    (inviteCode == null ? 0 : inviteCode!.hashCode) +
    (status.hashCode) +
    (isOwner.hashCode) +
    (createdAt.hashCode) +
    (endsAt.hashCode);

  @override
  String toString() => 'Room[id=$id, title=$title, squadId=$squadId, maxPeople=$maxPeople, inviteCode=$inviteCode, status=$status, isOwner=$isOwner, createdAt=$createdAt, endsAt=$endsAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
    if (this.squadId != null) {
      json[r'squadId'] = this.squadId;
    } else {
      json[r'squadId'] = null;
    }
      json[r'maxPeople'] = this.maxPeople;
    if (this.inviteCode != null) {
      json[r'inviteCode'] = this.inviteCode;
    } else {
      json[r'inviteCode'] = null;
    }
      json[r'status'] = this.status;
      json[r'isOwner'] = this.isOwner;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'endsAt'] = this.endsAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [Room] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Room? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Room[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "Room[id]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "Room[title]" has a null value in JSON.');
        assert(json[r'maxPeople'] != null, 'Required key "Room[maxPeople]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "Room[status]" has a null value in JSON.');
        assert(json[r'isOwner'] != null, 'Required key "Room[isOwner]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "Room[createdAt]" has a null value in JSON.');
        assert(json[r'endsAt'] != null, 'Required key "Room[endsAt]" has a null value in JSON.');
        return true;
      }());

      return Room(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        squadId: mapValueOfType<String>(json, r'squadId'),
        maxPeople: mapValueOfType<int>(json, r'maxPeople')!,
        inviteCode: mapValueOfType<String>(json, r'inviteCode'),
        status: RoomStatusEnum.fromJson(json[r'status'])!,
        isOwner: mapValueOfType<bool>(json, r'isOwner')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        endsAt: mapDateTime(json, r'endsAt', r'')!,
      );
    }
    return null;
  }

  static List<Room> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Room>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Room.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Room> mapFromJson(dynamic json) {
    final map = <String, Room>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Room.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Room-objects as value to a dart map
  static Map<String, List<Room>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Room>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Room.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'title',
    'squadId',
    'maxPeople',
    'inviteCode',
    'status',
    'isOwner',
    'createdAt',
    'endsAt',
  };
}


class RoomStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const RoomStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const open = RoomStatusEnum._(r'open');
  static const closed = RoomStatusEnum._(r'closed');

  /// List of all possible values in this [enum][RoomStatusEnum].
  static const values = <RoomStatusEnum>[
    open,
    closed,
  ];

  static RoomStatusEnum? fromJson(dynamic value) => RoomStatusEnumTypeTransformer().decode(value);

  static List<RoomStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoomStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoomStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RoomStatusEnum] to String,
/// and [decode] dynamic data back to [RoomStatusEnum].
class RoomStatusEnumTypeTransformer {
  factory RoomStatusEnumTypeTransformer() => _instance ??= const RoomStatusEnumTypeTransformer._();

  const RoomStatusEnumTypeTransformer._();

  String encode(RoomStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a RoomStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RoomStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'open': return RoomStatusEnum.open;
        case r'closed': return RoomStatusEnum.closed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RoomStatusEnumTypeTransformer] instance.
  static RoomStatusEnumTypeTransformer? _instance;
}


