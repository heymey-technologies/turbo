//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatQuote {
  /// Returns a new [ChatQuote] instance.
  ChatQuote({
    required this.id,
    required this.displayName,
    required this.snippet,
    required this.kind,
  });

  String id;

  String displayName;

  String snippet;

  ChatQuoteKindEnum kind;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatQuote &&
    other.id == id &&
    other.displayName == displayName &&
    other.snippet == snippet &&
    other.kind == kind;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (displayName.hashCode) +
    (snippet.hashCode) +
    (kind.hashCode);

  @override
  String toString() => 'ChatQuote[id=$id, displayName=$displayName, snippet=$snippet, kind=$kind]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'displayName'] = this.displayName;
      json[r'snippet'] = this.snippet;
      json[r'kind'] = this.kind;
    return json;
  }

  /// Returns a new [ChatQuote] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatQuote? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatQuote[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ChatQuote[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "ChatQuote[displayName]" has a null value in JSON.');
        assert(json[r'snippet'] != null, 'Required key "ChatQuote[snippet]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "ChatQuote[kind]" has a null value in JSON.');
        return true;
      }());

      return ChatQuote(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        snippet: mapValueOfType<String>(json, r'snippet')!,
        kind: ChatQuoteKindEnum.fromJson(json[r'kind'])!,
      );
    }
    return null;
  }

  static List<ChatQuote> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatQuote>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatQuote.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatQuote> mapFromJson(dynamic json) {
    final map = <String, ChatQuote>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatQuote.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatQuote-objects as value to a dart map
  static Map<String, List<ChatQuote>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatQuote>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatQuote.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'displayName',
    'snippet',
    'kind',
  };
}


class ChatQuoteKindEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatQuoteKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = ChatQuoteKindEnum._(r'text');
  static const image = ChatQuoteKindEnum._(r'image');
  static const share = ChatQuoteKindEnum._(r'share');
  static const system = ChatQuoteKindEnum._(r'system');

  /// List of all possible values in this [enum][ChatQuoteKindEnum].
  static const values = <ChatQuoteKindEnum>[
    text,
    image,
    share,
    system,
  ];

  static ChatQuoteKindEnum? fromJson(dynamic value) => ChatQuoteKindEnumTypeTransformer().decode(value);

  static List<ChatQuoteKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatQuoteKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatQuoteKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatQuoteKindEnum] to String,
/// and [decode] dynamic data back to [ChatQuoteKindEnum].
class ChatQuoteKindEnumTypeTransformer {
  factory ChatQuoteKindEnumTypeTransformer() => _instance ??= const ChatQuoteKindEnumTypeTransformer._();

  const ChatQuoteKindEnumTypeTransformer._();

  String encode(ChatQuoteKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatQuoteKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatQuoteKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return ChatQuoteKindEnum.text;
        case r'image': return ChatQuoteKindEnum.image;
        case r'share': return ChatQuoteKindEnum.share;
        case r'system': return ChatQuoteKindEnum.system;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatQuoteKindEnumTypeTransformer] instance.
  static ChatQuoteKindEnumTypeTransformer? _instance;
}


