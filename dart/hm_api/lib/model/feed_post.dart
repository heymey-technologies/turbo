//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FeedPost {
  /// Returns a new [FeedPost] instance.
  FeedPost({
    required this.id,
    required this.kind,
    required this.body,
    required this.imageUrl,
    this.images = const [],
    required this.trackCode,
    required this.author,
    required this.likeCount,
    required this.reactions,
    required this.myReaction,
    required this.impressions,
    required this.commentCount,
    required this.repostCount,
    required this.likedByMe,
    required this.savedByMe,
    required this.repostedByMe,
    required this.isMine,
    required this.createdAt,
    required this.editedAt,
    required this.boosted,
    required this.repostOf,
  });

  String id;

  FeedPostKindEnum kind;

  String body;

  String? imageUrl;

  List<PostImage> images;

  String? trackCode;

  PostAuthor author;

  int likeCount;

  ReactionCounts reactions;

  ReactionType? myReaction;

  int? impressions;

  int commentCount;

  int repostCount;

  bool likedByMe;

  bool savedByMe;

  bool repostedByMe;

  bool isMine;

  DateTime createdAt;

  DateTime? editedAt;

  bool boosted;

  FeedPostRepostOf? repostOf;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FeedPost &&
    other.id == id &&
    other.kind == kind &&
    other.body == body &&
    other.imageUrl == imageUrl &&
    _deepEquality.equals(other.images, images) &&
    other.trackCode == trackCode &&
    other.author == author &&
    other.likeCount == likeCount &&
    other.reactions == reactions &&
    other.myReaction == myReaction &&
    other.impressions == impressions &&
    other.commentCount == commentCount &&
    other.repostCount == repostCount &&
    other.likedByMe == likedByMe &&
    other.savedByMe == savedByMe &&
    other.repostedByMe == repostedByMe &&
    other.isMine == isMine &&
    other.createdAt == createdAt &&
    other.editedAt == editedAt &&
    other.boosted == boosted &&
    other.repostOf == repostOf;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (body.hashCode) +
    (imageUrl == null ? 0 : imageUrl!.hashCode) +
    (images.hashCode) +
    (trackCode == null ? 0 : trackCode!.hashCode) +
    (author.hashCode) +
    (likeCount.hashCode) +
    (reactions.hashCode) +
    (myReaction == null ? 0 : myReaction!.hashCode) +
    (impressions == null ? 0 : impressions!.hashCode) +
    (commentCount.hashCode) +
    (repostCount.hashCode) +
    (likedByMe.hashCode) +
    (savedByMe.hashCode) +
    (repostedByMe.hashCode) +
    (isMine.hashCode) +
    (createdAt.hashCode) +
    (editedAt == null ? 0 : editedAt!.hashCode) +
    (boosted.hashCode) +
    (repostOf.hashCode);

  @override
  String toString() => 'FeedPost[id=$id, kind=$kind, body=$body, imageUrl=$imageUrl, images=$images, trackCode=$trackCode, author=$author, likeCount=$likeCount, reactions=$reactions, myReaction=$myReaction, impressions=$impressions, commentCount=$commentCount, repostCount=$repostCount, likedByMe=$likedByMe, savedByMe=$savedByMe, repostedByMe=$repostedByMe, isMine=$isMine, createdAt=$createdAt, editedAt=$editedAt, boosted=$boosted, repostOf=$repostOf]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'body'] = this.body;
    if (this.imageUrl != null) {
      json[r'imageUrl'] = this.imageUrl;
    } else {
      json[r'imageUrl'] = null;
    }
      json[r'images'] = this.images;
    if (this.trackCode != null) {
      json[r'trackCode'] = this.trackCode;
    } else {
      json[r'trackCode'] = null;
    }
      json[r'author'] = this.author;
      json[r'likeCount'] = this.likeCount;
      json[r'reactions'] = this.reactions;
    if (this.myReaction != null) {
      json[r'myReaction'] = this.myReaction;
    } else {
      json[r'myReaction'] = null;
    }
    if (this.impressions != null) {
      json[r'impressions'] = this.impressions;
    } else {
      json[r'impressions'] = null;
    }
      json[r'commentCount'] = this.commentCount;
      json[r'repostCount'] = this.repostCount;
      json[r'likedByMe'] = this.likedByMe;
      json[r'savedByMe'] = this.savedByMe;
      json[r'repostedByMe'] = this.repostedByMe;
      json[r'isMine'] = this.isMine;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.editedAt != null) {
      json[r'editedAt'] = this.editedAt!.toUtc().toIso8601String();
    } else {
      json[r'editedAt'] = null;
    }
      json[r'boosted'] = this.boosted;
      json[r'repostOf'] = this.repostOf;
    return json;
  }

  /// Returns a new [FeedPost] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FeedPost? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FeedPost[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "FeedPost[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "FeedPost[kind]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "FeedPost[body]" has a null value in JSON.');
        assert(json[r'images'] != null, 'Required key "FeedPost[images]" has a null value in JSON.');
        assert(json[r'author'] != null, 'Required key "FeedPost[author]" has a null value in JSON.');
        assert(json[r'likeCount'] != null, 'Required key "FeedPost[likeCount]" has a null value in JSON.');
        assert(json[r'reactions'] != null, 'Required key "FeedPost[reactions]" has a null value in JSON.');
        assert(json[r'commentCount'] != null, 'Required key "FeedPost[commentCount]" has a null value in JSON.');
        assert(json[r'repostCount'] != null, 'Required key "FeedPost[repostCount]" has a null value in JSON.');
        assert(json[r'likedByMe'] != null, 'Required key "FeedPost[likedByMe]" has a null value in JSON.');
        assert(json[r'savedByMe'] != null, 'Required key "FeedPost[savedByMe]" has a null value in JSON.');
        assert(json[r'repostedByMe'] != null, 'Required key "FeedPost[repostedByMe]" has a null value in JSON.');
        assert(json[r'isMine'] != null, 'Required key "FeedPost[isMine]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "FeedPost[createdAt]" has a null value in JSON.');
        assert(json[r'boosted'] != null, 'Required key "FeedPost[boosted]" has a null value in JSON.');
        return true;
      }());

      return FeedPost(
        id: mapValueOfType<String>(json, r'id')!,
        kind: FeedPostKindEnum.fromJson(json[r'kind'])!,
        body: mapValueOfType<String>(json, r'body')!,
        imageUrl: mapValueOfType<String>(json, r'imageUrl'),
        images: PostImage.listFromJson(json[r'images']),
        trackCode: mapValueOfType<String>(json, r'trackCode'),
        author: PostAuthor.fromJson(json[r'author'])!,
        likeCount: mapValueOfType<int>(json, r'likeCount')!,
        reactions: ReactionCounts.fromJson(json[r'reactions'])!,
        myReaction: ReactionType.fromJson(json[r'myReaction']),
        impressions: mapValueOfType<int>(json, r'impressions'),
        commentCount: mapValueOfType<int>(json, r'commentCount')!,
        repostCount: mapValueOfType<int>(json, r'repostCount')!,
        likedByMe: mapValueOfType<bool>(json, r'likedByMe')!,
        savedByMe: mapValueOfType<bool>(json, r'savedByMe')!,
        repostedByMe: mapValueOfType<bool>(json, r'repostedByMe')!,
        isMine: mapValueOfType<bool>(json, r'isMine')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        editedAt: mapDateTime(json, r'editedAt', r''),
        boosted: mapValueOfType<bool>(json, r'boosted')!,
        repostOf: FeedPostRepostOf.fromJson(json[r'repostOf']),
      );
    }
    return null;
  }

  static List<FeedPost> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FeedPost>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FeedPost.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FeedPost> mapFromJson(dynamic json) {
    final map = <String, FeedPost>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FeedPost.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FeedPost-objects as value to a dart map
  static Map<String, List<FeedPost>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FeedPost>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FeedPost.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'body',
    'imageUrl',
    'images',
    'trackCode',
    'author',
    'likeCount',
    'reactions',
    'myReaction',
    'impressions',
    'commentCount',
    'repostCount',
    'likedByMe',
    'savedByMe',
    'repostedByMe',
    'isMine',
    'createdAt',
    'editedAt',
    'boosted',
    'repostOf',
  };
}


class FeedPostKindEnum {
  /// Instantiate a new enum with the provided [value].
  const FeedPostKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = FeedPostKindEnum._(r'text');
  static const doubt = FeedPostKindEnum._(r'doubt');
  static const question = FeedPostKindEnum._(r'question');
  static const studyLog = FeedPostKindEnum._(r'study_log');
  static const milestone = FeedPostKindEnum._(r'milestone');
  static const mockScore = FeedPostKindEnum._(r'mock_score');
  static const repost = FeedPostKindEnum._(r'repost');

  /// List of all possible values in this [enum][FeedPostKindEnum].
  static const values = <FeedPostKindEnum>[
    text,
    doubt,
    question,
    studyLog,
    milestone,
    mockScore,
    repost,
  ];

  static FeedPostKindEnum? fromJson(dynamic value) => FeedPostKindEnumTypeTransformer().decode(value);

  static List<FeedPostKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FeedPostKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FeedPostKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FeedPostKindEnum] to String,
/// and [decode] dynamic data back to [FeedPostKindEnum].
class FeedPostKindEnumTypeTransformer {
  factory FeedPostKindEnumTypeTransformer() => _instance ??= const FeedPostKindEnumTypeTransformer._();

  const FeedPostKindEnumTypeTransformer._();

  String encode(FeedPostKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FeedPostKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FeedPostKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return FeedPostKindEnum.text;
        case r'doubt': return FeedPostKindEnum.doubt;
        case r'question': return FeedPostKindEnum.question;
        case r'study_log': return FeedPostKindEnum.studyLog;
        case r'milestone': return FeedPostKindEnum.milestone;
        case r'mock_score': return FeedPostKindEnum.mockScore;
        case r'repost': return FeedPostKindEnum.repost;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FeedPostKindEnumTypeTransformer] instance.
  static FeedPostKindEnumTypeTransformer? _instance;
}


