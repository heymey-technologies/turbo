//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ShareToChatResult {
  /// Returns a new [ShareToChatResult] instance.
  ShareToChatResult({
    required this.targetType,
    required this.targetId,
    required this.messageId,
  });

  ShareToChatResultTargetTypeEnum targetType;

  String targetId;

  String messageId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShareToChatResult &&
    other.targetType == targetType &&
    other.targetId == targetId &&
    other.messageId == messageId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (targetType.hashCode) +
    (targetId.hashCode) +
    (messageId.hashCode);

  @override
  String toString() => 'ShareToChatResult[targetType=$targetType, targetId=$targetId, messageId=$messageId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'targetType'] = this.targetType;
      json[r'targetId'] = this.targetId;
      json[r'messageId'] = this.messageId;
    return json;
  }

  /// Returns a new [ShareToChatResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShareToChatResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ShareToChatResult[$key]" is missing from JSON.');
        });
        assert(json[r'targetType'] != null, 'Required key "ShareToChatResult[targetType]" has a null value in JSON.');
        assert(json[r'targetId'] != null, 'Required key "ShareToChatResult[targetId]" has a null value in JSON.');
        assert(json[r'messageId'] != null, 'Required key "ShareToChatResult[messageId]" has a null value in JSON.');
        return true;
      }());

      return ShareToChatResult(
        targetType: ShareToChatResultTargetTypeEnum.fromJson(json[r'targetType'])!,
        targetId: mapValueOfType<String>(json, r'targetId')!,
        messageId: mapValueOfType<String>(json, r'messageId')!,
      );
    }
    return null;
  }

  static List<ShareToChatResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShareToChatResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShareToChatResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShareToChatResult> mapFromJson(dynamic json) {
    final map = <String, ShareToChatResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShareToChatResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShareToChatResult-objects as value to a dart map
  static Map<String, List<ShareToChatResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShareToChatResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShareToChatResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'targetType',
    'targetId',
    'messageId',
  };
}


class ShareToChatResultTargetTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ShareToChatResultTargetTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const squad = ShareToChatResultTargetTypeEnum._(r'squad');
  static const direct = ShareToChatResultTargetTypeEnum._(r'direct');

  /// List of all possible values in this [enum][ShareToChatResultTargetTypeEnum].
  static const values = <ShareToChatResultTargetTypeEnum>[
    squad,
    direct,
  ];

  static ShareToChatResultTargetTypeEnum? fromJson(dynamic value) => ShareToChatResultTargetTypeEnumTypeTransformer().decode(value);

  static List<ShareToChatResultTargetTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShareToChatResultTargetTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShareToChatResultTargetTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ShareToChatResultTargetTypeEnum] to String,
/// and [decode] dynamic data back to [ShareToChatResultTargetTypeEnum].
class ShareToChatResultTargetTypeEnumTypeTransformer {
  factory ShareToChatResultTargetTypeEnumTypeTransformer() => _instance ??= const ShareToChatResultTargetTypeEnumTypeTransformer._();

  const ShareToChatResultTargetTypeEnumTypeTransformer._();

  String encode(ShareToChatResultTargetTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ShareToChatResultTargetTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ShareToChatResultTargetTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'squad': return ShareToChatResultTargetTypeEnum.squad;
        case r'direct': return ShareToChatResultTargetTypeEnum.direct;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ShareToChatResultTargetTypeEnumTypeTransformer] instance.
  static ShareToChatResultTargetTypeEnumTypeTransformer? _instance;
}


