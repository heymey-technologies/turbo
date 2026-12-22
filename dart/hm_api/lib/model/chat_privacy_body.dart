//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatPrivacyBody {
  /// Returns a new [ChatPrivacyBody] instance.
  ChatPrivacyBody({
    this.lastSeenVisibility,
    this.readReceipts,
  });

  ChatPrivacyBodyLastSeenVisibilityEnum? lastSeenVisibility;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? readReceipts;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatPrivacyBody &&
    other.lastSeenVisibility == lastSeenVisibility &&
    other.readReceipts == readReceipts;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (lastSeenVisibility == null ? 0 : lastSeenVisibility!.hashCode) +
    (readReceipts == null ? 0 : readReceipts!.hashCode);

  @override
  String toString() => 'ChatPrivacyBody[lastSeenVisibility=$lastSeenVisibility, readReceipts=$readReceipts]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.lastSeenVisibility != null) {
      json[r'lastSeenVisibility'] = this.lastSeenVisibility;
    } else {
      json[r'lastSeenVisibility'] = null;
    }
    if (this.readReceipts != null) {
      json[r'readReceipts'] = this.readReceipts;
    } else {
      json[r'readReceipts'] = null;
    }
    return json;
  }

  /// Returns a new [ChatPrivacyBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatPrivacyBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatPrivacyBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return ChatPrivacyBody(
        lastSeenVisibility: ChatPrivacyBodyLastSeenVisibilityEnum.fromJson(json[r'lastSeenVisibility']),
        readReceipts: mapValueOfType<bool>(json, r'readReceipts'),
      );
    }
    return null;
  }

  static List<ChatPrivacyBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatPrivacyBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatPrivacyBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatPrivacyBody> mapFromJson(dynamic json) {
    final map = <String, ChatPrivacyBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatPrivacyBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatPrivacyBody-objects as value to a dart map
  static Map<String, List<ChatPrivacyBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatPrivacyBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatPrivacyBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class ChatPrivacyBodyLastSeenVisibilityEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatPrivacyBodyLastSeenVisibilityEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const everyone = ChatPrivacyBodyLastSeenVisibilityEnum._(r'everyone');
  static const contacts = ChatPrivacyBodyLastSeenVisibilityEnum._(r'contacts');
  static const nobody = ChatPrivacyBodyLastSeenVisibilityEnum._(r'nobody');

  /// List of all possible values in this [enum][ChatPrivacyBodyLastSeenVisibilityEnum].
  static const values = <ChatPrivacyBodyLastSeenVisibilityEnum>[
    everyone,
    contacts,
    nobody,
  ];

  static ChatPrivacyBodyLastSeenVisibilityEnum? fromJson(dynamic value) => ChatPrivacyBodyLastSeenVisibilityEnumTypeTransformer().decode(value);

  static List<ChatPrivacyBodyLastSeenVisibilityEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatPrivacyBodyLastSeenVisibilityEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatPrivacyBodyLastSeenVisibilityEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatPrivacyBodyLastSeenVisibilityEnum] to String,
/// and [decode] dynamic data back to [ChatPrivacyBodyLastSeenVisibilityEnum].
class ChatPrivacyBodyLastSeenVisibilityEnumTypeTransformer {
  factory ChatPrivacyBodyLastSeenVisibilityEnumTypeTransformer() => _instance ??= const ChatPrivacyBodyLastSeenVisibilityEnumTypeTransformer._();

  const ChatPrivacyBodyLastSeenVisibilityEnumTypeTransformer._();

  String encode(ChatPrivacyBodyLastSeenVisibilityEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatPrivacyBodyLastSeenVisibilityEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatPrivacyBodyLastSeenVisibilityEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'everyone': return ChatPrivacyBodyLastSeenVisibilityEnum.everyone;
        case r'contacts': return ChatPrivacyBodyLastSeenVisibilityEnum.contacts;
        case r'nobody': return ChatPrivacyBodyLastSeenVisibilityEnum.nobody;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatPrivacyBodyLastSeenVisibilityEnumTypeTransformer] instance.
  static ChatPrivacyBodyLastSeenVisibilityEnumTypeTransformer? _instance;
}


