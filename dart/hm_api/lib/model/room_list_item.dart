//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoomListItem {
  /// Returns a new [RoomListItem] instance.
  RoomListItem({
    required this.id,
    required this.title,
    required this.squadId,
    required this.maxPeople,
    required this.inviteCode,
    required this.status,
    required this.isOwner,
    required this.createdAt,
    required this.endsAt,
    required this.peopleNow,
    required this.joined,
  });

  String id;

  String title;

  String squadId;

  int maxPeople;

  String inviteCode;

  RoomListItemStatusEnum status;

  bool isOwner;

  DateTime createdAt;

  DateTime endsAt;

  int peopleNow;

  bool joined;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoomListItem &&
    other.id == id &&
    other.title == title &&
    other.squadId == squadId &&
    other.maxPeople == maxPeople &&
    other.inviteCode == inviteCode &&
    other.status == status &&
    other.isOwner == isOwner &&
    other.createdAt == createdAt &&
    other.endsAt == endsAt &&
    other.peopleNow == peopleNow &&
    other.joined == joined;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (squadId.hashCode) +
    (maxPeople.hashCode) +
    (inviteCode.hashCode) +
    (status.hashCode) +
    (isOwner.hashCode) +
    (createdAt.hashCode) +
    (endsAt.hashCode) +
    (peopleNow.hashCode) +
    (joined.hashCode);

  @override
  String toString() => 'RoomListItem[id=$id, title=$title, squadId=$squadId, maxPeople=$maxPeople, inviteCode=$inviteCode, status=$status, isOwner=$isOwner, createdAt=$createdAt, endsAt=$endsAt, peopleNow=$peopleNow, joined=$joined]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
      json[r'squadId'] = this.squadId;
      json[r'maxPeople'] = this.maxPeople;
      json[r'inviteCode'] = this.inviteCode;
      json[r'status'] = this.status;
      json[r'isOwner'] = this.isOwner;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'endsAt'] = this.endsAt.toUtc().toIso8601String();
      json[r'peopleNow'] = this.peopleNow;
      json[r'joined'] = this.joined;
    return json;
  }

  /// Returns a new [RoomListItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoomListItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RoomListItem[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "RoomListItem[id]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "RoomListItem[title]" has a null value in JSON.');
        assert(json[r'squadId'] != null, 'Required key "RoomListItem[squadId]" has a null value in JSON.');
        assert(json[r'maxPeople'] != null, 'Required key "RoomListItem[maxPeople]" has a null value in JSON.');
        assert(json[r'inviteCode'] != null, 'Required key "RoomListItem[inviteCode]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "RoomListItem[status]" has a null value in JSON.');
        assert(json[r'isOwner'] != null, 'Required key "RoomListItem[isOwner]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "RoomListItem[createdAt]" has a null value in JSON.');
        assert(json[r'endsAt'] != null, 'Required key "RoomListItem[endsAt]" has a null value in JSON.');
        assert(json[r'peopleNow'] != null, 'Required key "RoomListItem[peopleNow]" has a null value in JSON.');
        assert(json[r'joined'] != null, 'Required key "RoomListItem[joined]" has a null value in JSON.');
        return true;
      }());

      return RoomListItem(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        squadId: mapValueOfType<String>(json, r'squadId')!,
        maxPeople: mapValueOfType<int>(json, r'maxPeople')!,
        inviteCode: mapValueOfType<String>(json, r'inviteCode')!,
        status: RoomListItemStatusEnum.fromJson(json[r'status'])!,
        isOwner: mapValueOfType<bool>(json, r'isOwner')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        endsAt: mapDateTime(json, r'endsAt', r'')!,
        peopleNow: mapValueOfType<int>(json, r'peopleNow')!,
        joined: mapValueOfType<bool>(json, r'joined')!,
      );
    }
    return null;
  }

  static List<RoomListItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoomListItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoomListItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoomListItem> mapFromJson(dynamic json) {
    final map = <String, RoomListItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoomListItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoomListItem-objects as value to a dart map
  static Map<String, List<RoomListItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoomListItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoomListItem.listFromJson(entry.value, growable: growable,);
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
    'peopleNow',
    'joined',
  };
}


class RoomListItemStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const RoomListItemStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const open = RoomListItemStatusEnum._(r'open');
  static const closed = RoomListItemStatusEnum._(r'closed');

  /// List of all possible values in this [enum][RoomListItemStatusEnum].
  static const values = <RoomListItemStatusEnum>[
    open,
    closed,
  ];

  static RoomListItemStatusEnum? fromJson(dynamic value) => RoomListItemStatusEnumTypeTransformer().decode(value);

  static List<RoomListItemStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoomListItemStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoomListItemStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RoomListItemStatusEnum] to String,
/// and [decode] dynamic data back to [RoomListItemStatusEnum].
class RoomListItemStatusEnumTypeTransformer {
  factory RoomListItemStatusEnumTypeTransformer() => _instance ??= const RoomListItemStatusEnumTypeTransformer._();

  const RoomListItemStatusEnumTypeTransformer._();

  String encode(RoomListItemStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a RoomListItemStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RoomListItemStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'open': return RoomListItemStatusEnum.open;
        case r'closed': return RoomListItemStatusEnum.closed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RoomListItemStatusEnumTypeTransformer] instance.
  static RoomListItemStatusEnumTypeTransformer? _instance;
}


