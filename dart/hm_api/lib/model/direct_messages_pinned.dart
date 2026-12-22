//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectMessagesPinned {
  /// Returns a new [DirectMessagesPinned] instance.
  DirectMessagesPinned({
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

  String body;

  bool hidden;

  bool deleted;

  DirectMessagesPinnedKindEnum kind;

  DateTime createdAt;

  DateTime expiresAt;

  DirectMessagesPinnedTickEnum? tick;

  DirectQuote replyTo;

  bool forwarded;

  List<ChatReaction> reactions;

  bool starred;

  String imageUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectMessagesPinned &&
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
    (body.hashCode) +
    (hidden.hashCode) +
    (deleted.hashCode) +
    (kind.hashCode) +
    (createdAt.hashCode) +
    (expiresAt.hashCode) +
    (tick == null ? 0 : tick!.hashCode) +
    (replyTo.hashCode) +
    (forwarded.hashCode) +
    (reactions.hashCode) +
    (starred.hashCode) +
    (imageUrl.hashCode);

  @override
  String toString() => 'DirectMessagesPinned[id=$id, mine=$mine, body=$body, hidden=$hidden, deleted=$deleted, kind=$kind, createdAt=$createdAt, expiresAt=$expiresAt, tick=$tick, replyTo=$replyTo, forwarded=$forwarded, reactions=$reactions, starred=$starred, imageUrl=$imageUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'mine'] = this.mine;
      json[r'body'] = this.body;
      json[r'hidden'] = this.hidden;
      json[r'deleted'] = this.deleted;
      json[r'kind'] = this.kind;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'expiresAt'] = this.expiresAt.toUtc().toIso8601String();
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
    return json;
  }

  /// Returns a new [DirectMessagesPinned] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectMessagesPinned? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectMessagesPinned[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DirectMessagesPinned[id]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "DirectMessagesPinned[mine]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "DirectMessagesPinned[body]" has a null value in JSON.');
        assert(json[r'hidden'] != null, 'Required key "DirectMessagesPinned[hidden]" has a null value in JSON.');
        assert(json[r'deleted'] != null, 'Required key "DirectMessagesPinned[deleted]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DirectMessagesPinned[kind]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "DirectMessagesPinned[createdAt]" has a null value in JSON.');
        assert(json[r'expiresAt'] != null, 'Required key "DirectMessagesPinned[expiresAt]" has a null value in JSON.');
        assert(json[r'replyTo'] != null, 'Required key "DirectMessagesPinned[replyTo]" has a null value in JSON.');
        assert(json[r'forwarded'] != null, 'Required key "DirectMessagesPinned[forwarded]" has a null value in JSON.');
        assert(json[r'reactions'] != null, 'Required key "DirectMessagesPinned[reactions]" has a null value in JSON.');
        assert(json[r'starred'] != null, 'Required key "DirectMessagesPinned[starred]" has a null value in JSON.');
        assert(json[r'imageUrl'] != null, 'Required key "DirectMessagesPinned[imageUrl]" has a null value in JSON.');
        return true;
      }());

      return DirectMessagesPinned(
        id: mapValueOfType<String>(json, r'id')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
        body: mapValueOfType<String>(json, r'body')!,
        hidden: mapValueOfType<bool>(json, r'hidden')!,
        deleted: mapValueOfType<bool>(json, r'deleted')!,
        kind: DirectMessagesPinnedKindEnum.fromJson(json[r'kind'])!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        expiresAt: mapDateTime(json, r'expiresAt', r'')!,
        tick: DirectMessagesPinnedTickEnum.fromJson(json[r'tick']),
        replyTo: DirectQuote.fromJson(json[r'replyTo'])!,
        forwarded: mapValueOfType<bool>(json, r'forwarded')!,
        reactions: ChatReaction.listFromJson(json[r'reactions']),
        starred: mapValueOfType<bool>(json, r'starred')!,
        imageUrl: mapValueOfType<String>(json, r'imageUrl')!,
      );
    }
    return null;
  }

  static List<DirectMessagesPinned> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessagesPinned>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessagesPinned.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectMessagesPinned> mapFromJson(dynamic json) {
    final map = <String, DirectMessagesPinned>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectMessagesPinned.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectMessagesPinned-objects as value to a dart map
  static Map<String, List<DirectMessagesPinned>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectMessagesPinned>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectMessagesPinned.listFromJson(entry.value, growable: growable,);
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


class DirectMessagesPinnedKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DirectMessagesPinnedKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = DirectMessagesPinnedKindEnum._(r'text');
  static const image = DirectMessagesPinnedKindEnum._(r'image');
  static const share = DirectMessagesPinnedKindEnum._(r'share');

  /// List of all possible values in this [enum][DirectMessagesPinnedKindEnum].
  static const values = <DirectMessagesPinnedKindEnum>[
    text,
    image,
    share,
  ];

  static DirectMessagesPinnedKindEnum? fromJson(dynamic value) => DirectMessagesPinnedKindEnumTypeTransformer().decode(value);

  static List<DirectMessagesPinnedKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessagesPinnedKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessagesPinnedKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DirectMessagesPinnedKindEnum] to String,
/// and [decode] dynamic data back to [DirectMessagesPinnedKindEnum].
class DirectMessagesPinnedKindEnumTypeTransformer {
  factory DirectMessagesPinnedKindEnumTypeTransformer() => _instance ??= const DirectMessagesPinnedKindEnumTypeTransformer._();

  const DirectMessagesPinnedKindEnumTypeTransformer._();

  String encode(DirectMessagesPinnedKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DirectMessagesPinnedKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DirectMessagesPinnedKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return DirectMessagesPinnedKindEnum.text;
        case r'image': return DirectMessagesPinnedKindEnum.image;
        case r'share': return DirectMessagesPinnedKindEnum.share;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DirectMessagesPinnedKindEnumTypeTransformer] instance.
  static DirectMessagesPinnedKindEnumTypeTransformer? _instance;
}



class DirectMessagesPinnedTickEnum {
  /// Instantiate a new enum with the provided [value].
  const DirectMessagesPinnedTickEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const sent = DirectMessagesPinnedTickEnum._(r'sent');
  static const delivered = DirectMessagesPinnedTickEnum._(r'delivered');
  static const seen = DirectMessagesPinnedTickEnum._(r'seen');

  /// List of all possible values in this [enum][DirectMessagesPinnedTickEnum].
  static const values = <DirectMessagesPinnedTickEnum>[
    sent,
    delivered,
    seen,
  ];

  static DirectMessagesPinnedTickEnum? fromJson(dynamic value) => DirectMessagesPinnedTickEnumTypeTransformer().decode(value);

  static List<DirectMessagesPinnedTickEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessagesPinnedTickEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessagesPinnedTickEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DirectMessagesPinnedTickEnum] to String,
/// and [decode] dynamic data back to [DirectMessagesPinnedTickEnum].
class DirectMessagesPinnedTickEnumTypeTransformer {
  factory DirectMessagesPinnedTickEnumTypeTransformer() => _instance ??= const DirectMessagesPinnedTickEnumTypeTransformer._();

  const DirectMessagesPinnedTickEnumTypeTransformer._();

  String encode(DirectMessagesPinnedTickEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DirectMessagesPinnedTickEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DirectMessagesPinnedTickEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'sent': return DirectMessagesPinnedTickEnum.sent;
        case r'delivered': return DirectMessagesPinnedTickEnum.delivered;
        case r'seen': return DirectMessagesPinnedTickEnum.seen;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DirectMessagesPinnedTickEnumTypeTransformer] instance.
  static DirectMessagesPinnedTickEnumTypeTransformer? _instance;
}


