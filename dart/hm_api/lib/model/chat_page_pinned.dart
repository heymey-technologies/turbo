//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatPagePinned {
  /// Returns a new [ChatPagePinned] instance.
  ChatPagePinned({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.kind,
    required this.body,
    required this.hidden,
    required this.deleted,
    required this.mine,
    required this.createdAt,
    required this.tick,
    required this.replyTo,
    required this.forwarded,
    this.reactions = const [],
    required this.starred,
    required this.imageUrl,
    required this.share,
  });

  String id;

  String userId;

  String displayName;

  ChatPagePinnedKindEnum kind;

  String body;

  bool hidden;

  bool deleted;

  bool mine;

  DateTime createdAt;

  ChatPagePinnedTickEnum? tick;

  ChatQuote replyTo;

  bool forwarded;

  List<ChatReaction> reactions;

  bool starred;

  String imageUrl;

  ChatShareCard share;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatPagePinned &&
    other.id == id &&
    other.userId == userId &&
    other.displayName == displayName &&
    other.kind == kind &&
    other.body == body &&
    other.hidden == hidden &&
    other.deleted == deleted &&
    other.mine == mine &&
    other.createdAt == createdAt &&
    other.tick == tick &&
    other.replyTo == replyTo &&
    other.forwarded == forwarded &&
    _deepEquality.equals(other.reactions, reactions) &&
    other.starred == starred &&
    other.imageUrl == imageUrl &&
    other.share == share;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (userId.hashCode) +
    (displayName.hashCode) +
    (kind.hashCode) +
    (body.hashCode) +
    (hidden.hashCode) +
    (deleted.hashCode) +
    (mine.hashCode) +
    (createdAt.hashCode) +
    (tick == null ? 0 : tick!.hashCode) +
    (replyTo.hashCode) +
    (forwarded.hashCode) +
    (reactions.hashCode) +
    (starred.hashCode) +
    (imageUrl.hashCode) +
    (share.hashCode);

  @override
  String toString() => 'ChatPagePinned[id=$id, userId=$userId, displayName=$displayName, kind=$kind, body=$body, hidden=$hidden, deleted=$deleted, mine=$mine, createdAt=$createdAt, tick=$tick, replyTo=$replyTo, forwarded=$forwarded, reactions=$reactions, starred=$starred, imageUrl=$imageUrl, share=$share]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'userId'] = this.userId;
      json[r'displayName'] = this.displayName;
      json[r'kind'] = this.kind;
      json[r'body'] = this.body;
      json[r'hidden'] = this.hidden;
      json[r'deleted'] = this.deleted;
      json[r'mine'] = this.mine;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.tick != null) {
      json[r'tick'] = this.tick;
    } else {
      json[r'tick'] = null;
    }
      json[r'replyTo'] = this.replyTo;
      json[r'forwarded'] = this.forwarded;
      json[r'reactions'] = this.reactions;
      json[r'starred'] = this.starred;
      json[r'imageUrl'] = this.imageUrl;
      json[r'share'] = this.share;
    return json;
  }

  /// Returns a new [ChatPagePinned] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatPagePinned? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatPagePinned[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ChatPagePinned[id]" has a null value in JSON.');
        assert(json[r'userId'] != null, 'Required key "ChatPagePinned[userId]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "ChatPagePinned[displayName]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "ChatPagePinned[kind]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "ChatPagePinned[body]" has a null value in JSON.');
        assert(json[r'hidden'] != null, 'Required key "ChatPagePinned[hidden]" has a null value in JSON.');
        assert(json[r'deleted'] != null, 'Required key "ChatPagePinned[deleted]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "ChatPagePinned[mine]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "ChatPagePinned[createdAt]" has a null value in JSON.');
        assert(json[r'replyTo'] != null, 'Required key "ChatPagePinned[replyTo]" has a null value in JSON.');
        assert(json[r'forwarded'] != null, 'Required key "ChatPagePinned[forwarded]" has a null value in JSON.');
        assert(json[r'reactions'] != null, 'Required key "ChatPagePinned[reactions]" has a null value in JSON.');
        assert(json[r'starred'] != null, 'Required key "ChatPagePinned[starred]" has a null value in JSON.');
        assert(json[r'imageUrl'] != null, 'Required key "ChatPagePinned[imageUrl]" has a null value in JSON.');
        assert(json[r'share'] != null, 'Required key "ChatPagePinned[share]" has a null value in JSON.');
        return true;
      }());

      return ChatPagePinned(
        id: mapValueOfType<String>(json, r'id')!,
        userId: mapValueOfType<String>(json, r'userId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        kind: ChatPagePinnedKindEnum.fromJson(json[r'kind'])!,
        body: mapValueOfType<String>(json, r'body')!,
        hidden: mapValueOfType<bool>(json, r'hidden')!,
        deleted: mapValueOfType<bool>(json, r'deleted')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        tick: ChatPagePinnedTickEnum.fromJson(json[r'tick']),
        replyTo: ChatQuote.fromJson(json[r'replyTo'])!,
        forwarded: mapValueOfType<bool>(json, r'forwarded')!,
        reactions: ChatReaction.listFromJson(json[r'reactions']),
        starred: mapValueOfType<bool>(json, r'starred')!,
        imageUrl: mapValueOfType<String>(json, r'imageUrl')!,
        share: ChatShareCard.fromJson(json[r'share'])!,
      );
    }
    return null;
  }

  static List<ChatPagePinned> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatPagePinned>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatPagePinned.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatPagePinned> mapFromJson(dynamic json) {
    final map = <String, ChatPagePinned>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatPagePinned.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatPagePinned-objects as value to a dart map
  static Map<String, List<ChatPagePinned>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatPagePinned>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatPagePinned.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'userId',
    'displayName',
    'kind',
    'body',
    'hidden',
    'deleted',
    'mine',
    'createdAt',
    'tick',
    'replyTo',
    'forwarded',
    'reactions',
    'starred',
    'imageUrl',
    'share',
  };
}


class ChatPagePinnedKindEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatPagePinnedKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = ChatPagePinnedKindEnum._(r'text');
  static const image = ChatPagePinnedKindEnum._(r'image');
  static const share = ChatPagePinnedKindEnum._(r'share');
  static const system = ChatPagePinnedKindEnum._(r'system');

  /// List of all possible values in this [enum][ChatPagePinnedKindEnum].
  static const values = <ChatPagePinnedKindEnum>[
    text,
    image,
    share,
    system,
  ];

  static ChatPagePinnedKindEnum? fromJson(dynamic value) => ChatPagePinnedKindEnumTypeTransformer().decode(value);

  static List<ChatPagePinnedKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatPagePinnedKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatPagePinnedKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatPagePinnedKindEnum] to String,
/// and [decode] dynamic data back to [ChatPagePinnedKindEnum].
class ChatPagePinnedKindEnumTypeTransformer {
  factory ChatPagePinnedKindEnumTypeTransformer() => _instance ??= const ChatPagePinnedKindEnumTypeTransformer._();

  const ChatPagePinnedKindEnumTypeTransformer._();

  String encode(ChatPagePinnedKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatPagePinnedKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatPagePinnedKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return ChatPagePinnedKindEnum.text;
        case r'image': return ChatPagePinnedKindEnum.image;
        case r'share': return ChatPagePinnedKindEnum.share;
        case r'system': return ChatPagePinnedKindEnum.system;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatPagePinnedKindEnumTypeTransformer] instance.
  static ChatPagePinnedKindEnumTypeTransformer? _instance;
}



class ChatPagePinnedTickEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatPagePinnedTickEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const sent = ChatPagePinnedTickEnum._(r'sent');
  static const delivered = ChatPagePinnedTickEnum._(r'delivered');
  static const seen = ChatPagePinnedTickEnum._(r'seen');

  /// List of all possible values in this [enum][ChatPagePinnedTickEnum].
  static const values = <ChatPagePinnedTickEnum>[
    sent,
    delivered,
    seen,
  ];

  static ChatPagePinnedTickEnum? fromJson(dynamic value) => ChatPagePinnedTickEnumTypeTransformer().decode(value);

  static List<ChatPagePinnedTickEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatPagePinnedTickEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatPagePinnedTickEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatPagePinnedTickEnum] to String,
/// and [decode] dynamic data back to [ChatPagePinnedTickEnum].
class ChatPagePinnedTickEnumTypeTransformer {
  factory ChatPagePinnedTickEnumTypeTransformer() => _instance ??= const ChatPagePinnedTickEnumTypeTransformer._();

  const ChatPagePinnedTickEnumTypeTransformer._();

  String encode(ChatPagePinnedTickEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatPagePinnedTickEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatPagePinnedTickEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'sent': return ChatPagePinnedTickEnum.sent;
        case r'delivered': return ChatPagePinnedTickEnum.delivered;
        case r'seen': return ChatPagePinnedTickEnum.seen;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatPagePinnedTickEnumTypeTransformer] instance.
  static ChatPagePinnedTickEnumTypeTransformer? _instance;
}


