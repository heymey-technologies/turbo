//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatImageUploadBody {
  /// Returns a new [ChatImageUploadBody] instance.
  ChatImageUploadBody({
    required this.contentType,
  });

  ChatImageUploadBodyContentTypeEnum contentType;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatImageUploadBody &&
    other.contentType == contentType;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (contentType.hashCode);

  @override
  String toString() => 'ChatImageUploadBody[contentType=$contentType]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'contentType'] = this.contentType;
    return json;
  }

  /// Returns a new [ChatImageUploadBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatImageUploadBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatImageUploadBody[$key]" is missing from JSON.');
        });
        assert(json[r'contentType'] != null, 'Required key "ChatImageUploadBody[contentType]" has a null value in JSON.');
        return true;
      }());

      return ChatImageUploadBody(
        contentType: ChatImageUploadBodyContentTypeEnum.fromJson(json[r'contentType'])!,
      );
    }
    return null;
  }

  static List<ChatImageUploadBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatImageUploadBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatImageUploadBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatImageUploadBody> mapFromJson(dynamic json) {
    final map = <String, ChatImageUploadBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatImageUploadBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatImageUploadBody-objects as value to a dart map
  static Map<String, List<ChatImageUploadBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatImageUploadBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatImageUploadBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'contentType',
  };
}


class ChatImageUploadBodyContentTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatImageUploadBodyContentTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const imageSlashJpeg = ChatImageUploadBodyContentTypeEnum._(r'image/jpeg');
  static const imageSlashPng = ChatImageUploadBodyContentTypeEnum._(r'image/png');
  static const imageSlashWebp = ChatImageUploadBodyContentTypeEnum._(r'image/webp');

  /// List of all possible values in this [enum][ChatImageUploadBodyContentTypeEnum].
  static const values = <ChatImageUploadBodyContentTypeEnum>[
    imageSlashJpeg,
    imageSlashPng,
    imageSlashWebp,
  ];

  static ChatImageUploadBodyContentTypeEnum? fromJson(dynamic value) => ChatImageUploadBodyContentTypeEnumTypeTransformer().decode(value);

  static List<ChatImageUploadBodyContentTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatImageUploadBodyContentTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatImageUploadBodyContentTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatImageUploadBodyContentTypeEnum] to String,
/// and [decode] dynamic data back to [ChatImageUploadBodyContentTypeEnum].
class ChatImageUploadBodyContentTypeEnumTypeTransformer {
  factory ChatImageUploadBodyContentTypeEnumTypeTransformer() => _instance ??= const ChatImageUploadBodyContentTypeEnumTypeTransformer._();

  const ChatImageUploadBodyContentTypeEnumTypeTransformer._();

  String encode(ChatImageUploadBodyContentTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatImageUploadBodyContentTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatImageUploadBodyContentTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'image/jpeg': return ChatImageUploadBodyContentTypeEnum.imageSlashJpeg;
        case r'image/png': return ChatImageUploadBodyContentTypeEnum.imageSlashPng;
        case r'image/webp': return ChatImageUploadBodyContentTypeEnum.imageSlashWebp;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatImageUploadBodyContentTypeEnumTypeTransformer] instance.
  static ChatImageUploadBodyContentTypeEnumTypeTransformer? _instance;
}


