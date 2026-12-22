//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectMessageView {
  /// Returns a new [DirectMessageView] instance.
  DirectMessageView({
    required this.id,
    required this.mine,
    required this.body,
    required this.hidden,
    required this.deleted,
    required this.kind,
    required this.createdAt,
    required this.expiresAt,
    required this.tick,
    required this.replyTo,
    required this.forwarded,
    this.reactions = const [],
    required this.starred,
    required this.imageUrl,
  });

  String id;

  bool mine;

  String? body;

  bool hidden;

  bool deleted;

  DirectMessageViewKindEnum kind;

  DateTime createdAt;

  DateTime? expiresAt;

  DirectMessageViewTickEnum? tick;

  DirectQuote replyTo;

  bool forwarded;

  List<ChatReaction> reactions;

  bool starred;

  String? imageUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectMessageView &&
    other.id == id &&
    other.mine == mine &&
    other.body == body &&
    other.hidden == hidden &&
    other.deleted == deleted &&
    other.kind == kind &&
    other.createdAt == createdAt &&
    other.expiresAt == expiresAt &&
    other.tick == tick &&
    other.replyTo == replyTo &&
    other.forwarded == forwarded &&
    _deepEquality.equals(other.reactions, reactions) &&
    other.starred == starred &&
    other.imageUrl == imageUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (mine.hashCode) +
    (body == null ? 0 : body!.hashCode) +
    (hidden.hashCode) +
    (deleted.hashCode) +
    (kind.hashCode) +
    (createdAt.hashCode) +
    (expiresAt == null ? 0 : expiresAt!.hashCode) +
    (tick == null ? 0 : tick!.hashCode) +
    (replyTo.hashCode) +
    (forwarded.hashCode) +
    (reactions.hashCode) +
    (starred.hashCode) +
    (imageUrl == null ? 0 : imageUrl!.hashCode);

  @override
  String toString() => 'DirectMessageView[id=$id, mine=$mine, body=$body, hidden=$hidden, deleted=$deleted, kind=$kind, createdAt=$createdAt, expiresAt=$expiresAt, tick=$tick, replyTo=$replyTo, forwarded=$forwarded, reactions=$reactions, starred=$starred, imageUrl=$imageUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'mine'] = this.mine;
    if (this.body != null) {
      json[r'body'] = this.body;
    } else {
      json[r'body'] = null;
    }
      json[r'hidden'] = this.hidden;
      json[r'deleted'] = this.deleted;
      json[r'kind'] = this.kind;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.expiresAt != null) {
      json[r'expiresAt'] = this.expiresAt!.toUtc().toIso8601String();
    } else {
      json[r'expiresAt'] = null;
    }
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
    return json;
  }

  /// Returns a new [DirectMessageView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectMessageView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectMessageView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DirectMessageView[id]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "DirectMessageView[mine]" has a null value in JSON.');
        assert(json[r'hidden'] != null, 'Required key "DirectMessageView[hidden]" has a null value in JSON.');
        assert(json[r'deleted'] != null, 'Required key "DirectMessageView[deleted]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DirectMessageView[kind]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "DirectMessageView[createdAt]" has a null value in JSON.');
        assert(json[r'replyTo'] != null, 'Required key "DirectMessageView[replyTo]" has a null value in JSON.');
        assert(json[r'forwarded'] != null, 'Required key "DirectMessageView[forwarded]" has a null value in JSON.');
        assert(json[r'reactions'] != null, 'Required key "DirectMessageView[reactions]" has a null value in JSON.');
        assert(json[r'starred'] != null, 'Required key "DirectMessageView[starred]" has a null value in JSON.');
        return true;
      }());

      return DirectMessageView(
        id: mapValueOfType<String>(json, r'id')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
        body: mapValueOfType<String>(json, r'body'),
        hidden: mapValueOfType<bool>(json, r'hidden')!,
        deleted: mapValueOfType<bool>(json, r'deleted')!,
        kind: DirectMessageViewKindEnum.fromJson(json[r'kind'])!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        expiresAt: mapDateTime(json, r'expiresAt', r''),
        tick: DirectMessageViewTickEnum.fromJson(json[r'tick']),
        replyTo: DirectQuote.fromJson(json[r'replyTo'])!,
        forwarded: mapValueOfType<bool>(json, r'forwarded')!,
        reactions: ChatReaction.listFromJson(json[r'reactions']),
        starred: mapValueOfType<bool>(json, r'starred')!,
        imageUrl: mapValueOfType<String>(json, r'imageUrl'),
      );
    }
    return null;
  }

  static List<DirectMessageView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessageView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessageView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectMessageView> mapFromJson(dynamic json) {
    final map = <String, DirectMessageView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectMessageView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectMessageView-objects as value to a dart map
  static Map<String, List<DirectMessageView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectMessageView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectMessageView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'mine',
    'body',
    'hidden',
    'deleted',
    'kind',
    'createdAt',
    'expiresAt',
    'tick',
    'replyTo',
    'forwarded',
    'reactions',
    'starred',
    'imageUrl',
  };
}


class DirectMessageViewKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DirectMessageViewKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = DirectMessageViewKindEnum._(r'text');
  static const image = DirectMessageViewKindEnum._(r'image');
  static const share = DirectMessageViewKindEnum._(r'share');

  /// List of all possible values in this [enum][DirectMessageViewKindEnum].
  static const values = <DirectMessageViewKindEnum>[
    text,
    image,
    share,
  ];

  static DirectMessageViewKindEnum? fromJson(dynamic value) => DirectMessageViewKindEnumTypeTransformer().decode(value);

  static List<DirectMessageViewKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessageViewKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessageViewKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DirectMessageViewKindEnum] to String,
/// and [decode] dynamic data back to [DirectMessageViewKindEnum].
class DirectMessageViewKindEnumTypeTransformer {
  factory DirectMessageViewKindEnumTypeTransformer() => _instance ??= const DirectMessageViewKindEnumTypeTransformer._();

  const DirectMessageViewKindEnumTypeTransformer._();

  String encode(DirectMessageViewKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DirectMessageViewKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DirectMessageViewKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return DirectMessageViewKindEnum.text;
        case r'image': return DirectMessageViewKindEnum.image;
        case r'share': return DirectMessageViewKindEnum.share;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DirectMessageViewKindEnumTypeTransformer] instance.
  static DirectMessageViewKindEnumTypeTransformer? _instance;
}



class DirectMessageViewTickEnum {
  /// Instantiate a new enum with the provided [value].
  const DirectMessageViewTickEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const sent = DirectMessageViewTickEnum._(r'sent');
  static const delivered = DirectMessageViewTickEnum._(r'delivered');
  static const seen = DirectMessageViewTickEnum._(r'seen');

  /// List of all possible values in this [enum][DirectMessageViewTickEnum].
  static const values = <DirectMessageViewTickEnum>[
    sent,
    delivered,
    seen,
  ];

  static DirectMessageViewTickEnum? fromJson(dynamic value) => DirectMessageViewTickEnumTypeTransformer().decode(value);

  static List<DirectMessageViewTickEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessageViewTickEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessageViewTickEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DirectMessageViewTickEnum] to String,
/// and [decode] dynamic data back to [DirectMessageViewTickEnum].
class DirectMessageViewTickEnumTypeTransformer {
  factory DirectMessageViewTickEnumTypeTransformer() => _instance ??= const DirectMessageViewTickEnumTypeTransformer._();

  const DirectMessageViewTickEnumTypeTransformer._();

  String encode(DirectMessageViewTickEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DirectMessageViewTickEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DirectMessageViewTickEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'sent': return DirectMessageViewTickEnum.sent;
        case r'delivered': return DirectMessageViewTickEnum.delivered;
        case r'seen': return DirectMessageViewTickEnum.seen;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DirectMessageViewTickEnumTypeTransformer] instance.
  static DirectMessageViewTickEnumTypeTransformer? _instance;
}


