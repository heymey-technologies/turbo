//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatPrivacy {
  /// Returns a new [ChatPrivacy] instance.
  ChatPrivacy({
    required this.lastSeenVisibility,
    required this.readReceipts,
  });

  ChatPrivacyLastSeenVisibilityEnum lastSeenVisibility;

  bool readReceipts;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatPrivacy &&
    other.lastSeenVisibility == lastSeenVisibility &&
    other.readReceipts == readReceipts;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (lastSeenVisibility.hashCode) +
    (readReceipts.hashCode);

  @override
  String toString() => 'ChatPrivacy[lastSeenVisibility=$lastSeenVisibility, readReceipts=$readReceipts]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'lastSeenVisibility'] = this.lastSeenVisibility;
      json[r'readReceipts'] = this.readReceipts;
    return json;
  }

  /// Returns a new [ChatPrivacy] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatPrivacy? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatPrivacy[$key]" is missing from JSON.');
        });
        assert(json[r'lastSeenVisibility'] != null, 'Required key "ChatPrivacy[lastSeenVisibility]" has a null value in JSON.');
        assert(json[r'readReceipts'] != null, 'Required key "ChatPrivacy[readReceipts]" has a null value in JSON.');
        return true;
      }());

      return ChatPrivacy(
        lastSeenVisibility: ChatPrivacyLastSeenVisibilityEnum.fromJson(json[r'lastSeenVisibility'])!,
        readReceipts: mapValueOfType<bool>(json, r'readReceipts')!,
      );
    }
    return null;
  }

  static List<ChatPrivacy> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatPrivacy>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatPrivacy.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatPrivacy> mapFromJson(dynamic json) {
    final map = <String, ChatPrivacy>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatPrivacy.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatPrivacy-objects as value to a dart map
  static Map<String, List<ChatPrivacy>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatPrivacy>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatPrivacy.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'lastSeenVisibility',
    'readReceipts',
  };
}


class ChatPrivacyLastSeenVisibilityEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatPrivacyLastSeenVisibilityEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const everyone = ChatPrivacyLastSeenVisibilityEnum._(r'everyone');
  static const contacts = ChatPrivacyLastSeenVisibilityEnum._(r'contacts');
  static const nobody = ChatPrivacyLastSeenVisibilityEnum._(r'nobody');

  /// List of all possible values in this [enum][ChatPrivacyLastSeenVisibilityEnum].
  static const values = <ChatPrivacyLastSeenVisibilityEnum>[
    everyone,
    contacts,
    nobody,
  ];

  static ChatPrivacyLastSeenVisibilityEnum? fromJson(dynamic value) => ChatPrivacyLastSeenVisibilityEnumTypeTransformer().decode(value);

  static List<ChatPrivacyLastSeenVisibilityEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatPrivacyLastSeenVisibilityEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatPrivacyLastSeenVisibilityEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatPrivacyLastSeenVisibilityEnum] to String,
/// and [decode] dynamic data back to [ChatPrivacyLastSeenVisibilityEnum].
class ChatPrivacyLastSeenVisibilityEnumTypeTransformer {
  factory ChatPrivacyLastSeenVisibilityEnumTypeTransformer() => _instance ??= const ChatPrivacyLastSeenVisibilityEnumTypeTransformer._();

  const ChatPrivacyLastSeenVisibilityEnumTypeTransformer._();

  String encode(ChatPrivacyLastSeenVisibilityEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatPrivacyLastSeenVisibilityEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatPrivacyLastSeenVisibilityEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'everyone': return ChatPrivacyLastSeenVisibilityEnum.everyone;
        case r'contacts': return ChatPrivacyLastSeenVisibilityEnum.contacts;
        case r'nobody': return ChatPrivacyLastSeenVisibilityEnum.nobody;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatPrivacyLastSeenVisibilityEnumTypeTransformer] instance.
  static ChatPrivacyLastSeenVisibilityEnumTypeTransformer? _instance;
}


