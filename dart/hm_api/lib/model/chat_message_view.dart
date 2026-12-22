//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatMessageView {
  /// Returns a new [ChatMessageView] instance.
  ChatMessageView({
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

  ChatMessageViewKindEnum kind;

  String? body;

  bool hidden;

  bool deleted;

  bool mine;

  DateTime createdAt;

  ChatMessageViewTickEnum? tick;

  ChatQuote replyTo;

  bool forwarded;

  List<ChatReaction> reactions;

  bool starred;

  String? imageUrl;

  ChatShareCard share;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatMessageView &&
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
    (body == null ? 0 : body!.hashCode) +
    (hidden.hashCode) +
    (deleted.hashCode) +
    (mine.hashCode) +
    (createdAt.hashCode) +
    (tick == null ? 0 : tick!.hashCode) +
    (replyTo.hashCode) +
    (forwarded.hashCode) +
    (reactions.hashCode) +
    (starred.hashCode) +
    (imageUrl == null ? 0 : imageUrl!.hashCode) +
    (share.hashCode);

  @override
  String toString() => 'ChatMessageView[id=$id, userId=$userId, displayName=$displayName, kind=$kind, body=$body, hidden=$hidden, deleted=$deleted, mine=$mine, createdAt=$createdAt, tick=$tick, replyTo=$replyTo, forwarded=$forwarded, reactions=$reactions, starred=$starred, imageUrl=$imageUrl, share=$share]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'userId'] = this.userId;
      json[r'displayName'] = this.displayName;
      json[r'kind'] = this.kind;
    if (this.body != null) {
      json[r'body'] = this.body;
    } else {
      json[r'body'] = null;
    }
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
    if (this.imageUrl != null) {
      json[r'imageUrl'] = this.imageUrl;
    } else {
      json[r'imageUrl'] = null;
    }
      json[r'share'] = this.share;
    return json;
  }

  /// Returns a new [ChatMessageView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatMessageView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatMessageView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ChatMessageView[id]" has a null value in JSON.');
        assert(json[r'userId'] != null, 'Required key "ChatMessageView[userId]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "ChatMessageView[displayName]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "ChatMessageView[kind]" has a null value in JSON.');
        assert(json[r'hidden'] != null, 'Required key "ChatMessageView[hidden]" has a null value in JSON.');
        assert(json[r'deleted'] != null, 'Required key "ChatMessageView[deleted]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "ChatMessageView[mine]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "ChatMessageView[createdAt]" has a null value in JSON.');
        assert(json[r'replyTo'] != null, 'Required key "ChatMessageView[replyTo]" has a null value in JSON.');
        assert(json[r'forwarded'] != null, 'Required key "ChatMessageView[forwarded]" has a null value in JSON.');
        assert(json[r'reactions'] != null, 'Required key "ChatMessageView[reactions]" has a null value in JSON.');
        assert(json[r'starred'] != null, 'Required key "ChatMessageView[starred]" has a null value in JSON.');
        assert(json[r'share'] != null, 'Required key "ChatMessageView[share]" has a null value in JSON.');
        return true;
      }());

      return ChatMessageView(
        id: mapValueOfType<String>(json, r'id')!,
        userId: mapValueOfType<String>(json, r'userId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        kind: ChatMessageViewKindEnum.fromJson(json[r'kind'])!,
        body: mapValueOfType<String>(json, r'body'),
        hidden: mapValueOfType<bool>(json, r'hidden')!,
        deleted: mapValueOfType<bool>(json, r'deleted')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        tick: ChatMessageViewTickEnum.fromJson(json[r'tick']),
        replyTo: ChatQuote.fromJson(json[r'replyTo'])!,
        forwarded: mapValueOfType<bool>(json, r'forwarded')!,
        reactions: ChatReaction.listFromJson(json[r'reactions']),
        starred: mapValueOfType<bool>(json, r'starred')!,
        imageUrl: mapValueOfType<String>(json, r'imageUrl'),
        share: ChatShareCard.fromJson(json[r'share'])!,
      );
    }
    return null;
  }

  static List<ChatMessageView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatMessageView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatMessageView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatMessageView> mapFromJson(dynamic json) {
    final map = <String, ChatMessageView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatMessageView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatMessageView-objects as value to a dart map
  static Map<String, List<ChatMessageView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatMessageView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatMessageView.listFromJson(entry.value, growable: growable,);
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


class ChatMessageViewKindEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatMessageViewKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = ChatMessageViewKindEnum._(r'text');
  static const image = ChatMessageViewKindEnum._(r'image');
  static const share = ChatMessageViewKindEnum._(r'share');
  static const system = ChatMessageViewKindEnum._(r'system');

  /// List of all possible values in this [enum][ChatMessageViewKindEnum].
  static const values = <ChatMessageViewKindEnum>[
    text,
    image,
    share,
    system,
  ];

  static ChatMessageViewKindEnum? fromJson(dynamic value) => ChatMessageViewKindEnumTypeTransformer().decode(value);

  static List<ChatMessageViewKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatMessageViewKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatMessageViewKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatMessageViewKindEnum] to String,
/// and [decode] dynamic data back to [ChatMessageViewKindEnum].
class ChatMessageViewKindEnumTypeTransformer {
  factory ChatMessageViewKindEnumTypeTransformer() => _instance ??= const ChatMessageViewKindEnumTypeTransformer._();

  const ChatMessageViewKindEnumTypeTransformer._();

  String encode(ChatMessageViewKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatMessageViewKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatMessageViewKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return ChatMessageViewKindEnum.text;
        case r'image': return ChatMessageViewKindEnum.image;
        case r'share': return ChatMessageViewKindEnum.share;
        case r'system': return ChatMessageViewKindEnum.system;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatMessageViewKindEnumTypeTransformer] instance.
  static ChatMessageViewKindEnumTypeTransformer? _instance;
}



class ChatMessageViewTickEnum {
  /// Instantiate a new enum with the provided [value].
  const ChatMessageViewTickEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const sent = ChatMessageViewTickEnum._(r'sent');
  static const delivered = ChatMessageViewTickEnum._(r'delivered');
  static const seen = ChatMessageViewTickEnum._(r'seen');

  /// List of all possible values in this [enum][ChatMessageViewTickEnum].
  static const values = <ChatMessageViewTickEnum>[
    sent,
    delivered,
    seen,
  ];

  static ChatMessageViewTickEnum? fromJson(dynamic value) => ChatMessageViewTickEnumTypeTransformer().decode(value);

  static List<ChatMessageViewTickEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatMessageViewTickEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatMessageViewTickEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChatMessageViewTickEnum] to String,
/// and [decode] dynamic data back to [ChatMessageViewTickEnum].
class ChatMessageViewTickEnumTypeTransformer {
  factory ChatMessageViewTickEnumTypeTransformer() => _instance ??= const ChatMessageViewTickEnumTypeTransformer._();

  const ChatMessageViewTickEnumTypeTransformer._();

  String encode(ChatMessageViewTickEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ChatMessageViewTickEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChatMessageViewTickEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'sent': return ChatMessageViewTickEnum.sent;
        case r'delivered': return ChatMessageViewTickEnum.delivered;
        case r'seen': return ChatMessageViewTickEnum.seen;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChatMessageViewTickEnumTypeTransformer] instance.
  static ChatMessageViewTickEnumTypeTransformer? _instance;
}


