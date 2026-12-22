//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PostComment {
  /// Returns a new [PostComment] instance.
  PostComment({
    required this.id,
    required this.body,
    required this.author,
    required this.isMine,
    required this.createdAt,
    required this.parentCommentId,
    required this.replyTo,
    required this.replyCount,
    required this.likeCount,
    required this.likedByMe,
    required this.isPostAuthor,
    required this.canDelete,
  });

  String id;

  String body;

  PostAuthor author;

  bool isMine;

  DateTime createdAt;

  String? parentCommentId;

  PostCommentReplyTo? replyTo;

  /// Minimum value: 0
  int replyCount;

  /// Minimum value: 0
  int likeCount;

  bool likedByMe;

  bool isPostAuthor;

  bool canDelete;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PostComment &&
    other.id == id &&
    other.body == body &&
    other.author == author &&
    other.isMine == isMine &&
    other.createdAt == createdAt &&
    other.parentCommentId == parentCommentId &&
    other.replyTo == replyTo &&
    other.replyCount == replyCount &&
    other.likeCount == likeCount &&
    other.likedByMe == likedByMe &&
    other.isPostAuthor == isPostAuthor &&
    other.canDelete == canDelete;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (body.hashCode) +
    (author.hashCode) +
    (isMine.hashCode) +
    (createdAt.hashCode) +
    (parentCommentId == null ? 0 : parentCommentId!.hashCode) +
    (replyTo.hashCode) +
    (replyCount.hashCode) +
    (likeCount.hashCode) +
    (likedByMe.hashCode) +
    (isPostAuthor.hashCode) +
    (canDelete.hashCode);

  @override
  String toString() => 'PostComment[id=$id, body=$body, author=$author, isMine=$isMine, createdAt=$createdAt, parentCommentId=$parentCommentId, replyTo=$replyTo, replyCount=$replyCount, likeCount=$likeCount, likedByMe=$likedByMe, isPostAuthor=$isPostAuthor, canDelete=$canDelete]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'body'] = this.body;
      json[r'author'] = this.author;
      json[r'isMine'] = this.isMine;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.parentCommentId != null) {
      json[r'parentCommentId'] = this.parentCommentId;
    } else {
      json[r'parentCommentId'] = null;
    }
      json[r'replyTo'] = this.replyTo;
      json[r'replyCount'] = this.replyCount;
      json[r'likeCount'] = this.likeCount;
      json[r'likedByMe'] = this.likedByMe;
      json[r'isPostAuthor'] = this.isPostAuthor;
      json[r'canDelete'] = this.canDelete;
    return json;
  }

  /// Returns a new [PostComment] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PostComment? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PostComment[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "PostComment[id]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "PostComment[body]" has a null value in JSON.');
        assert(json[r'author'] != null, 'Required key "PostComment[author]" has a null value in JSON.');
        assert(json[r'isMine'] != null, 'Required key "PostComment[isMine]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "PostComment[createdAt]" has a null value in JSON.');
        assert(json[r'replyCount'] != null, 'Required key "PostComment[replyCount]" has a null value in JSON.');
        assert(json[r'likeCount'] != null, 'Required key "PostComment[likeCount]" has a null value in JSON.');
        assert(json[r'likedByMe'] != null, 'Required key "PostComment[likedByMe]" has a null value in JSON.');
        assert(json[r'isPostAuthor'] != null, 'Required key "PostComment[isPostAuthor]" has a null value in JSON.');
        assert(json[r'canDelete'] != null, 'Required key "PostComment[canDelete]" has a null value in JSON.');
        return true;
      }());

      return PostComment(
        id: mapValueOfType<String>(json, r'id')!,
        body: mapValueOfType<String>(json, r'body')!,
        author: PostAuthor.fromJson(json[r'author'])!,
        isMine: mapValueOfType<bool>(json, r'isMine')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        parentCommentId: mapValueOfType<String>(json, r'parentCommentId'),
        replyTo: PostCommentReplyTo.fromJson(json[r'replyTo']),
        replyCount: mapValueOfType<int>(json, r'replyCount')!,
        likeCount: mapValueOfType<int>(json, r'likeCount')!,
        likedByMe: mapValueOfType<bool>(json, r'likedByMe')!,
        isPostAuthor: mapValueOfType<bool>(json, r'isPostAuthor')!,
        canDelete: mapValueOfType<bool>(json, r'canDelete')!,
      );
    }
    return null;
  }

  static List<PostComment> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PostComment>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PostComment.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PostComment> mapFromJson(dynamic json) {
    final map = <String, PostComment>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PostComment.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PostComment-objects as value to a dart map
  static Map<String, List<PostComment>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PostComment>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PostComment.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'body',
    'author',
    'isMine',
    'createdAt',
    'parentCommentId',
    'replyTo',
    'replyCount',
    'likeCount',
    'likedByMe',
    'isPostAuthor',
    'canDelete',
  };
}

