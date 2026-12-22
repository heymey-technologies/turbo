//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class LearningPathItem {
  /// Returns a new [LearningPathItem] instance.
  LearningPathItem({
    required this.topicId,
    required this.name,
    required this.subjectCode,
    required this.subjectName,
    required this.status,
    required this.nextCheck,
    required this.blockedBy,
  });

  String topicId;

  String name;

  String subjectCode;

  String subjectName;

  LearningPathItemStatusEnum status;

  LearningPathItemNextCheckEnum nextCheck;

  LearningPathItemBlockedBy? blockedBy;

  @override
  bool operator ==(Object other) => identical(this, other) || other is LearningPathItem &&
    other.topicId == topicId &&
    other.name == name &&
    other.subjectCode == subjectCode &&
    other.subjectName == subjectName &&
    other.status == status &&
    other.nextCheck == nextCheck &&
    other.blockedBy == blockedBy;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (topicId.hashCode) +
    (name.hashCode) +
    (subjectCode.hashCode) +
    (subjectName.hashCode) +
    (status.hashCode) +
    (nextCheck.hashCode) +
    (blockedBy.hashCode);

  @override
  String toString() => 'LearningPathItem[topicId=$topicId, name=$name, subjectCode=$subjectCode, subjectName=$subjectName, status=$status, nextCheck=$nextCheck, blockedBy=$blockedBy]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'topicId'] = this.topicId;
      json[r'name'] = this.name;
      json[r'subjectCode'] = this.subjectCode;
      json[r'subjectName'] = this.subjectName;
      json[r'status'] = this.status;
      json[r'nextCheck'] = this.nextCheck;
      json[r'blockedBy'] = this.blockedBy;
    return json;
  }

  /// Returns a new [LearningPathItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static LearningPathItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "LearningPathItem[$key]" is missing from JSON.');
        });
        assert(json[r'topicId'] != null, 'Required key "LearningPathItem[topicId]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "LearningPathItem[name]" has a null value in JSON.');
        assert(json[r'subjectCode'] != null, 'Required key "LearningPathItem[subjectCode]" has a null value in JSON.');
        assert(json[r'subjectName'] != null, 'Required key "LearningPathItem[subjectName]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "LearningPathItem[status]" has a null value in JSON.');
        assert(json[r'nextCheck'] != null, 'Required key "LearningPathItem[nextCheck]" has a null value in JSON.');
        return true;
      }());

      return LearningPathItem(
        topicId: mapValueOfType<String>(json, r'topicId')!,
        name: mapValueOfType<String>(json, r'name')!,
        subjectCode: mapValueOfType<String>(json, r'subjectCode')!,
        subjectName: mapValueOfType<String>(json, r'subjectName')!,
        status: LearningPathItemStatusEnum.fromJson(json[r'status'])!,
        nextCheck: LearningPathItemNextCheckEnum.fromJson(json[r'nextCheck'])!,
        blockedBy: LearningPathItemBlockedBy.fromJson(json[r'blockedBy']),
      );
    }
    return null;
  }

  static List<LearningPathItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <LearningPathItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = LearningPathItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, LearningPathItem> mapFromJson(dynamic json) {
    final map = <String, LearningPathItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = LearningPathItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of LearningPathItem-objects as value to a dart map
  static Map<String, List<LearningPathItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<LearningPathItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = LearningPathItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'topicId',
    'name',
    'subjectCode',
    'subjectName',
    'status',
    'nextCheck',
    'blockedBy',
  };
}


class LearningPathItemStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const LearningPathItemStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const done = LearningPathItemStatusEnum._(r'done');
  static const current = LearningPathItemStatusEnum._(r'current');
  static const locked = LearningPathItemStatusEnum._(r'locked');

  /// List of all possible values in this [enum][LearningPathItemStatusEnum].
  static const values = <LearningPathItemStatusEnum>[
    done,
    current,
    locked,
  ];

  static LearningPathItemStatusEnum? fromJson(dynamic value) => LearningPathItemStatusEnumTypeTransformer().decode(value);

  static List<LearningPathItemStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <LearningPathItemStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = LearningPathItemStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [LearningPathItemStatusEnum] to String,
/// and [decode] dynamic data back to [LearningPathItemStatusEnum].
class LearningPathItemStatusEnumTypeTransformer {
  factory LearningPathItemStatusEnumTypeTransformer() => _instance ??= const LearningPathItemStatusEnumTypeTransformer._();

  const LearningPathItemStatusEnumTypeTransformer._();

  String encode(LearningPathItemStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a LearningPathItemStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  LearningPathItemStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'done': return LearningPathItemStatusEnum.done;
        case r'current': return LearningPathItemStatusEnum.current;
        case r'locked': return LearningPathItemStatusEnum.locked;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [LearningPathItemStatusEnumTypeTransformer] instance.
  static LearningPathItemStatusEnumTypeTransformer? _instance;
}



class LearningPathItemNextCheckEnum {
  /// Instantiate a new enum with the provided [value].
  const LearningPathItemNextCheckEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const lesson = LearningPathItemNextCheckEnum._(r'lesson');
  static const lit = LearningPathItemNextCheckEnum._(r'lit');
  static const recall = LearningPathItemNextCheckEnum._(r'recall');
  static const relight = LearningPathItemNextCheckEnum._(r'relight');
  static const gold = LearningPathItemNextCheckEnum._(r'gold');
  static const none = LearningPathItemNextCheckEnum._(r'none');

  /// List of all possible values in this [enum][LearningPathItemNextCheckEnum].
  static const values = <LearningPathItemNextCheckEnum>[
    lesson,
    lit,
    recall,
    relight,
    gold,
    none,
  ];

  static LearningPathItemNextCheckEnum? fromJson(dynamic value) => LearningPathItemNextCheckEnumTypeTransformer().decode(value);

  static List<LearningPathItemNextCheckEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <LearningPathItemNextCheckEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = LearningPathItemNextCheckEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [LearningPathItemNextCheckEnum] to String,
/// and [decode] dynamic data back to [LearningPathItemNextCheckEnum].
class LearningPathItemNextCheckEnumTypeTransformer {
  factory LearningPathItemNextCheckEnumTypeTransformer() => _instance ??= const LearningPathItemNextCheckEnumTypeTransformer._();

  const LearningPathItemNextCheckEnumTypeTransformer._();

  String encode(LearningPathItemNextCheckEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a LearningPathItemNextCheckEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  LearningPathItemNextCheckEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'lesson': return LearningPathItemNextCheckEnum.lesson;
        case r'lit': return LearningPathItemNextCheckEnum.lit;
        case r'recall': return LearningPathItemNextCheckEnum.recall;
        case r'relight': return LearningPathItemNextCheckEnum.relight;
        case r'gold': return LearningPathItemNextCheckEnum.gold;
        case r'none': return LearningPathItemNextCheckEnum.none;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [LearningPathItemNextCheckEnumTypeTransformer] instance.
  static LearningPathItemNextCheckEnumTypeTransformer? _instance;
}


