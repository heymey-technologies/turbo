//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatTarget {
  /// Returns a new [ChatTarget] instance.
  ChatTarget({
    required this.targetType,
    required this.targetId,
  });

  ChatTargetTargetTypeEnum targetType;

  String targetId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatTarget &&
    other.targetType == targetType &&
    other.targetId == targetId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (targetType.hashCode) +
    (targetId.hashCode);

  @override
  String toString() => 'ChatTarget[targetType=$targetType, targetId=$targetId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'targetType'] = this.targetType;
      json[r'targetId'] = this.targetId;
    return json;
  }

  /// Returns a new [ChatTarget] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatTarget? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatTarget[$key]" is missing from JSON.');
        });
        assert(json[r'targetType'] != null, 'Required key "ChatTarget[targetType]" has a null value in JSON.');
        assert(json[r'targetId'] != null, 'Required key "ChatTarget[targetId]" has a null value in JSON.');
        return true;
      }());

      return ChatTarget(
        targetType: ChatTargetTargetTypeEnum.fromJson(json[r'targetType'])!,
        targetId: mapValueOfType<String>(json, r'targetId')!,
      );
    }
    return null;
  }

  static List<ChatTarget> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatTarget>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatTarget.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatTarget> mapFromJson(dynamic json) {
    final map = <String, ChatTarget>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatTarget.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatTarget-objects as value to a dart map
  static Map<String, List<ChatTarget>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatTarget>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatTarget.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'targetType',
    'targetId',
  };
}


class ChatTargetTargetTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatTargetTargetTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const squad = ChatTargetTargetTypeEnum._(r'squad');
  static const direct = ChatTargetTargetTypeEnum._(r'direct');
  static const person = ChatTargetTargetTypeEnum._(r'person');

  /// List of all possible values in this [enum][ChatTargetTargetTypeEnum].
  static const values = <ChatTargetTargetTypeEnum>[
    squad,
    direct,
    person,
  ];

  static ChatTargetTargetTypeEnum? fromJson(dynamic value) => ChatTargetTargetTypeEnumTypeTransformer().decode(value);

  static List<ChatTargetTargetTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatTargetTargetTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatTargetTargetTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatTargetTargetTypeEnum] to String,
/// and [decode] dynamic data back to [ChatTargetTargetTypeEnum].
class ChatTargetTargetTypeEnumTypeTransformer {
  factory ChatTargetTargetTypeEnumTypeTransformer() => _instance ??= const ChatTargetTargetTypeEnumTypeTransformer._();

  const ChatTargetTargetTypeEnumTypeTransformer._();

  String encode(ChatTargetTargetTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatTargetTargetTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatTargetTargetTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'squad': return ChatTargetTargetTypeEnum.squad;
        case r'direct': return ChatTargetTargetTypeEnum.direct;
        case r'person': return ChatTargetTargetTypeEnum.person;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatTargetTargetTypeEnumTypeTransformer] instance.
  static ChatTargetTargetTypeEnumTypeTransformer? _instance;
}


