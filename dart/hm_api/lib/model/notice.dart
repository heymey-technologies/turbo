//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Notice {
  /// Returns a new [Notice] instance.
  Notice({
    required this.id,
    required this.kind,
    required this.actorId,
    this.actorAvatarKey,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
    required this.route,
    required this.count,
  });

  String id;

  NoticeKindEnum kind;

  String? actorId;

  String? actorAvatarKey;

  String title;

  String body;

  DateTime createdAt;

  bool read;

  String? route;

  /// Minimum value: 1
  int count;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Notice &&
    other.id == id &&
    other.kind == kind &&
    other.actorId == actorId &&
    other.actorAvatarKey == actorAvatarKey &&
    other.title == title &&
    other.body == body &&
    other.createdAt == createdAt &&
    other.read == read &&
    other.route == route &&
    other.count == count;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (actorId == null ? 0 : actorId!.hashCode) +
    (actorAvatarKey == null ? 0 : actorAvatarKey!.hashCode) +
    (title.hashCode) +
    (body.hashCode) +
    (createdAt.hashCode) +
    (read.hashCode) +
    (route == null ? 0 : route!.hashCode) +
    (count.hashCode);

  @override
  String toString() => 'Notice[id=$id, kind=$kind, actorId=$actorId, actorAvatarKey=$actorAvatarKey, title=$title, body=$body, createdAt=$createdAt, read=$read, route=$route, count=$count]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
    if (this.actorId != null) {
      json[r'actorId'] = this.actorId;
    } else {
      json[r'actorId'] = null;
    }
    if (this.actorAvatarKey != null) {
      json[r'actorAvatarKey'] = this.actorAvatarKey;
    } else {
      json[r'actorAvatarKey'] = null;
    }
      json[r'title'] = this.title;
      json[r'body'] = this.body;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'read'] = this.read;
    if (this.route != null) {
      json[r'route'] = this.route;
    } else {
      json[r'route'] = null;
    }
      json[r'count'] = this.count;
    return json;
  }

  /// Returns a new [Notice] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Notice? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Notice[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "Notice[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "Notice[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "Notice[title]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "Notice[body]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "Notice[createdAt]" has a null value in JSON.');
        assert(json[r'read'] != null, 'Required key "Notice[read]" has a null value in JSON.');
        assert(json[r'count'] != null, 'Required key "Notice[count]" has a null value in JSON.');
        return true;
      }());

      return Notice(
        id: mapValueOfType<String>(json, r'id')!,
        kind: NoticeKindEnum.fromJson(json[r'kind'])!,
        actorId: mapValueOfType<String>(json, r'actorId'),
        actorAvatarKey: mapValueOfType<String>(json, r'actorAvatarKey'),
        title: mapValueOfType<String>(json, r'title')!,
        body: mapValueOfType<String>(json, r'body')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        read: mapValueOfType<bool>(json, r'read')!,
        route: mapValueOfType<String>(json, r'route'),
        count: mapValueOfType<int>(json, r'count')!,
      );
    }
    return null;
  }

  static List<Notice> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Notice>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Notice.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Notice> mapFromJson(dynamic json) {
    final map = <String, Notice>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Notice.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Notice-objects as value to a dart map
  static Map<String, List<Notice>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Notice>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Notice.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'actorId',
    'title',
    'body',
    'createdAt',
    'read',
    'route',
    'count',
  };
}


class NoticeKindEnum {
  /// Instantiate a new enum with the provided [value].
  const NoticeKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const newFollower = NoticeKindEnum._(r'new_follower');
  static const nudge = NoticeKindEnum._(r'nudge');
  static const milestone = NoticeKindEnum._(r'milestone');
  static const followRequest = NoticeKindEnum._(r'follow_request');
  static const followAccepted = NoticeKindEnum._(r'follow_accepted');
  static const postReaction = NoticeKindEnum._(r'post_reaction');
  static const postComment = NoticeKindEnum._(r'post_comment');
  static const postRepost = NoticeKindEnum._(r'post_repost');
  static const commentReply = NoticeKindEnum._(r'comment_reply');
  static const commentMention = NoticeKindEnum._(r'comment_mention');
  static const squadJoinRequest = NoticeKindEnum._(r'squad_join_request');
  static const squadJoinAccepted = NoticeKindEnum._(r'squad_join_accepted');
  static const squadJoinDeclined = NoticeKindEnum._(r'squad_join_declined');

  /// List of all possible values in this [enum][NoticeKindEnum].
  static const values = <NoticeKindEnum>[
    newFollower,
    nudge,
    milestone,
    followRequest,
    followAccepted,
    postReaction,
    postComment,
    postRepost,
    commentReply,
    commentMention,
    squadJoinRequest,
    squadJoinAccepted,
    squadJoinDeclined,
  ];

  static NoticeKindEnum? fromJson(dynamic value) => NoticeKindEnumTypeTransformer().decode(value);

  static List<NoticeKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NoticeKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NoticeKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [NoticeKindEnum] to String,
/// and [decode] dynamic data back to [NoticeKindEnum].
class NoticeKindEnumTypeTransformer {
  factory NoticeKindEnumTypeTransformer() => _instance ??= const NoticeKindEnumTypeTransformer._();

  const NoticeKindEnumTypeTransformer._();

  String encode(NoticeKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a NoticeKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  NoticeKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'new_follower': return NoticeKindEnum.newFollower;
        case r'nudge': return NoticeKindEnum.nudge;
        case r'milestone': return NoticeKindEnum.milestone;
        case r'follow_request': return NoticeKindEnum.followRequest;
        case r'follow_accepted': return NoticeKindEnum.followAccepted;
        case r'post_reaction': return NoticeKindEnum.postReaction;
        case r'post_comment': return NoticeKindEnum.postComment;
        case r'post_repost': return NoticeKindEnum.postRepost;
        case r'comment_reply': return NoticeKindEnum.commentReply;
        case r'comment_mention': return NoticeKindEnum.commentMention;
        case r'squad_join_request': return NoticeKindEnum.squadJoinRequest;
        case r'squad_join_accepted': return NoticeKindEnum.squadJoinAccepted;
        case r'squad_join_declined': return NoticeKindEnum.squadJoinDeclined;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [NoticeKindEnumTypeTransformer] instance.
  static NoticeKindEnumTypeTransformer? _instance;
}


