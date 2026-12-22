//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ShareToChatBody {
  /// Returns a new [ShareToChatBody] instance.
  ShareToChatBody({
    required this.targetType,
    required this.targetId,
    required this.objectType,
    required this.objectId,
    required this.title,
    this.subtitle,
    this.note,
  });

  ShareToChatBodyTargetTypeEnum targetType;

  String targetId;

  String objectType;

  String objectId;

  String title;

  String? subtitle;

  String? note;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShareToChatBody &&
    other.targetType == targetType &&
    other.targetId == targetId &&
    other.objectType == objectType &&
    other.objectId == objectId &&
    other.title == title &&
    other.subtitle == subtitle &&
    other.note == note;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (targetType.hashCode) +
    (targetId.hashCode) +
    (objectType.hashCode) +
    (objectId.hashCode) +
    (title.hashCode) +
    (subtitle == null ? 0 : subtitle!.hashCode) +
    (note == null ? 0 : note!.hashCode);

  @override
  String toString() => 'ShareToChatBody[targetType=$targetType, targetId=$targetId, objectType=$objectType, objectId=$objectId, title=$title, subtitle=$subtitle, note=$note]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'targetType'] = this.targetType;
      json[r'targetId'] = this.targetId;
      json[r'objectType'] = this.objectType;
      json[r'objectId'] = this.objectId;
      json[r'title'] = this.title;
    if (this.subtitle != null) {
      json[r'subtitle'] = this.subtitle;
    } else {
      json[r'subtitle'] = null;
    }
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
    return json;
  }

  /// Returns a new [ShareToChatBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShareToChatBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ShareToChatBody[$key]" is missing from JSON.');
        });
        assert(json[r'targetType'] != null, 'Required key "ShareToChatBody[targetType]" has a null value in JSON.');
        assert(json[r'targetId'] != null, 'Required key "ShareToChatBody[targetId]" has a null value in JSON.');
        assert(json[r'objectType'] != null, 'Required key "ShareToChatBody[objectType]" has a null value in JSON.');
        assert(json[r'objectId'] != null, 'Required key "ShareToChatBody[objectId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "ShareToChatBody[title]" has a null value in JSON.');
        return true;
      }());

      return ShareToChatBody(
        targetType: ShareToChatBodyTargetTypeEnum.fromJson(json[r'targetType'])!,
        targetId: mapValueOfType<String>(json, r'targetId')!,
        objectType: mapValueOfType<String>(json, r'objectType')!,
        objectId: mapValueOfType<String>(json, r'objectId')!,
        title: mapValueOfType<String>(json, r'title')!,
        subtitle: mapValueOfType<String>(json, r'subtitle'),
        note: mapValueOfType<String>(json, r'note'),
      );
    }
    return null;
  }

  static List<ShareToChatBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShareToChatBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShareToChatBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShareToChatBody> mapFromJson(dynamic json) {
    final map = <String, ShareToChatBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShareToChatBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShareToChatBody-objects as value to a dart map
  static Map<String, List<ShareToChatBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShareToChatBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShareToChatBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'targetType',
    'targetId',
    'objectType',
    'objectId',
    'title',
  };
}


class ShareToChatBodyTargetTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ShareToChatBodyTargetTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const squad = ShareToChatBodyTargetTypeEnum._(r'squad');
  static const direct = ShareToChatBodyTargetTypeEnum._(r'direct');
  static const person = ShareToChatBodyTargetTypeEnum._(r'person');

  /// List of all possible values in this [enum][ShareToChatBodyTargetTypeEnum].
  static const values = <ShareToChatBodyTargetTypeEnum>[
    squad,
    direct,
    person,
  ];

  static ShareToChatBodyTargetTypeEnum? fromJson(dynamic value) => ShareToChatBodyTargetTypeEnumTypeTransformer().decode(value);

  static List<ShareToChatBodyTargetTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShareToChatBodyTargetTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShareToChatBodyTargetTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ShareToChatBodyTargetTypeEnum] to String,
/// and [decode] dynamic data back to [ShareToChatBodyTargetTypeEnum].
class ShareToChatBodyTargetTypeEnumTypeTransformer {
  factory ShareToChatBodyTargetTypeEnumTypeTransformer() => _instance ??= const ShareToChatBodyTargetTypeEnumTypeTransformer._();

  const ShareToChatBodyTargetTypeEnumTypeTransformer._();

  String encode(ShareToChatBodyTargetTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ShareToChatBodyTargetTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ShareToChatBodyTargetTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'squad': return ShareToChatBodyTargetTypeEnum.squad;
        case r'direct': return ShareToChatBodyTargetTypeEnum.direct;
        case r'person': return ShareToChatBodyTargetTypeEnum.person;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ShareToChatBodyTargetTypeEnumTypeTransformer] instance.
  static ShareToChatBodyTargetTypeEnumTypeTransformer? _instance;
}


