//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserRow {
  /// Returns a new [DeskUserRow] instance.
  DeskUserRow({
    required this.id,
    required this.displayName,
    required this.avatarKey,
    this.tracks = const [],
    required this.plan,
    required this.joinedAt,
    required this.lastActiveAt,
    required this.restricted,
  });

  String id;

  String displayName;

  String? avatarKey;

  List<String> tracks;

  DeskUserRowPlanEnum plan;

  DateTime joinedAt;

  DateTime? lastActiveAt;

  bool restricted;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserRow &&
    other.id == id &&
    other.displayName == displayName &&
    other.avatarKey == avatarKey &&
    _deepEquality.equals(other.tracks, tracks) &&
    other.plan == plan &&
    other.joinedAt == joinedAt &&
    other.lastActiveAt == lastActiveAt &&
    other.restricted == restricted;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (displayName.hashCode) +
    (avatarKey == null ? 0 : avatarKey!.hashCode) +
    (tracks.hashCode) +
    (plan.hashCode) +
    (joinedAt.hashCode) +
    (lastActiveAt == null ? 0 : lastActiveAt!.hashCode) +
    (restricted.hashCode);

  @override
  String toString() => 'DeskUserRow[id=$id, displayName=$displayName, avatarKey=$avatarKey, tracks=$tracks, plan=$plan, joinedAt=$joinedAt, lastActiveAt=$lastActiveAt, restricted=$restricted]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'displayName'] = this.displayName;
    if (this.avatarKey != null) {
      json[r'avatarKey'] = this.avatarKey;
    } else {
      json[r'avatarKey'] = null;
    }
      json[r'tracks'] = this.tracks;
      json[r'plan'] = this.plan;
      json[r'joinedAt'] = this.joinedAt.toUtc().toIso8601String();
    if (this.lastActiveAt != null) {
      json[r'lastActiveAt'] = this.lastActiveAt!.toUtc().toIso8601String();
    } else {
      json[r'lastActiveAt'] = null;
    }
      json[r'restricted'] = this.restricted;
    return json;
  }

  /// Returns a new [DeskUserRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserRow[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskUserRow[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "DeskUserRow[displayName]" has a null value in JSON.');
        assert(json[r'tracks'] != null, 'Required key "DeskUserRow[tracks]" has a null value in JSON.');
        assert(json[r'plan'] != null, 'Required key "DeskUserRow[plan]" has a null value in JSON.');
        assert(json[r'joinedAt'] != null, 'Required key "DeskUserRow[joinedAt]" has a null value in JSON.');
        assert(json[r'restricted'] != null, 'Required key "DeskUserRow[restricted]" has a null value in JSON.');
        return true;
      }());

      return DeskUserRow(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarKey: mapValueOfType<String>(json, r'avatarKey'),
        tracks: json[r'tracks'] is Iterable
            ? (json[r'tracks'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        plan: DeskUserRowPlanEnum.fromJson(json[r'plan'])!,
        joinedAt: mapDateTime(json, r'joinedAt', r'')!,
        lastActiveAt: mapDateTime(json, r'lastActiveAt', r''),
        restricted: mapValueOfType<bool>(json, r'restricted')!,
      );
    }
    return null;
  }

  static List<DeskUserRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserRow> mapFromJson(dynamic json) {
    final map = <String, DeskUserRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserRow-objects as value to a dart map
  static Map<String, List<DeskUserRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'displayName',
    'avatarKey',
    'tracks',
    'plan',
    'joinedAt',
    'lastActiveAt',
    'restricted',
  };
}


class DeskUserRowPlanEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskUserRowPlanEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const free = DeskUserRowPlanEnum._(r'free');
  static const pro = DeskUserRowPlanEnum._(r'pro');

  /// List of all possible values in this [enum][DeskUserRowPlanEnum].
  static const values = <DeskUserRowPlanEnum>[
    free,
    pro,
  ];

  static DeskUserRowPlanEnum? fromJson(dynamic value) => DeskUserRowPlanEnumTypeTransformer().decode(value);

  static List<DeskUserRowPlanEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserRowPlanEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserRowPlanEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskUserRowPlanEnum] to String,
/// and [decode] dynamic data back to [DeskUserRowPlanEnum].
class DeskUserRowPlanEnumTypeTransformer {
  factory DeskUserRowPlanEnumTypeTransformer() => _instance ??= const DeskUserRowPlanEnumTypeTransformer._();

  const DeskUserRowPlanEnumTypeTransformer._();

  String encode(DeskUserRowPlanEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskUserRowPlanEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskUserRowPlanEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'free': return DeskUserRowPlanEnum.free;
        case r'pro': return DeskUserRowPlanEnum.pro;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskUserRowPlanEnumTypeTransformer] instance.
  static DeskUserRowPlanEnumTypeTransformer? _instance;
}


