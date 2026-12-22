//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FeedPostRepostOf {
  /// Returns a new [FeedPostRepostOf] instance.
  FeedPostRepostOf({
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
  });

  String id;

  FeedPostRepostOfKindEnum kind;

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

  @override
  bool operator ==(Object other) => identical(this, other) || other is FeedPostRepostOf &&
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
    other.boosted == boosted;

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
    (boosted.hashCode);

  @override
  String toString() => 'FeedPostRepostOf[id=$id, kind=$kind, body=$body, imageUrl=$imageUrl, images=$images, trackCode=$trackCode, author=$author, likeCount=$likeCount, reactions=$reactions, myReaction=$myReaction, impressions=$impressions, commentCount=$commentCount, repostCount=$repostCount, likedByMe=$likedByMe, savedByMe=$savedByMe, repostedByMe=$repostedByMe, isMine=$isMine, createdAt=$createdAt, editedAt=$editedAt, boosted=$boosted]';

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
    return json;
  }

  /// Returns a new [FeedPostRepostOf] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FeedPostRepostOf? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FeedPostRepostOf[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "FeedPostRepostOf[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "FeedPostRepostOf[kind]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "FeedPostRepostOf[body]" has a null value in JSON.');
        assert(json[r'images'] != null, 'Required key "FeedPostRepostOf[images]" has a null value in JSON.');
        assert(json[r'author'] != null, 'Required key "FeedPostRepostOf[author]" has a null value in JSON.');
        assert(json[r'likeCount'] != null, 'Required key "FeedPostRepostOf[likeCount]" has a null value in JSON.');
        assert(json[r'reactions'] != null, 'Required key "FeedPostRepostOf[reactions]" has a null value in JSON.');
        assert(json[r'commentCount'] != null, 'Required key "FeedPostRepostOf[commentCount]" has a null value in JSON.');
        assert(json[r'repostCount'] != null, 'Required key "FeedPostRepostOf[repostCount]" has a null value in JSON.');
        assert(json[r'likedByMe'] != null, 'Required key "FeedPostRepostOf[likedByMe]" has a null value in JSON.');
        assert(json[r'savedByMe'] != null, 'Required key "FeedPostRepostOf[savedByMe]" has a null value in JSON.');
        assert(json[r'repostedByMe'] != null, 'Required key "FeedPostRepostOf[repostedByMe]" has a null value in JSON.');
        assert(json[r'isMine'] != null, 'Required key "FeedPostRepostOf[isMine]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "FeedPostRepostOf[createdAt]" has a null value in JSON.');
        assert(json[r'boosted'] != null, 'Required key "FeedPostRepostOf[boosted]" has a null value in JSON.');
        return true;
      }());

      return FeedPostRepostOf(
        id: mapValueOfType<String>(json, r'id')!,
        kind: FeedPostRepostOfKindEnum.fromJson(json[r'kind'])!,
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
      );
    }
    return null;
  }

  static List<FeedPostRepostOf> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FeedPostRepostOf>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FeedPostRepostOf.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FeedPostRepostOf> mapFromJson(dynamic json) {
    final map = <String, FeedPostRepostOf>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FeedPostRepostOf.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FeedPostRepostOf-objects as value to a dart map
  static Map<String, List<FeedPostRepostOf>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FeedPostRepostOf>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FeedPostRepostOf.listFromJson(entry.value, growable: growable,);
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
  };
}


class FeedPostRepostOfKindEnum {
  /// Instantiate a new enum with the provided [value].
  const FeedPostRepostOfKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = FeedPostRepostOfKindEnum._(r'text');
  static const doubt = FeedPostRepostOfKindEnum._(r'doubt');
  static const question = FeedPostRepostOfKindEnum._(r'question');
  static const studyLog = FeedPostRepostOfKindEnum._(r'study_log');
  static const milestone = FeedPostRepostOfKindEnum._(r'milestone');
  static const mockScore = FeedPostRepostOfKindEnum._(r'mock_score');
  static const repost = FeedPostRepostOfKindEnum._(r'repost');

  /// List of all possible values in this [enum][FeedPostRepostOfKindEnum].
  static const values = <FeedPostRepostOfKindEnum>[
    text,
    doubt,
    question,
    studyLog,
    milestone,
    mockScore,
    repost,
  ];

  static FeedPostRepostOfKindEnum? fromJson(dynamic value) => FeedPostRepostOfKindEnumTypeTransformer().decode(value);

  static List<FeedPostRepostOfKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FeedPostRepostOfKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FeedPostRepostOfKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FeedPostRepostOfKindEnum] to String,
/// and [decode] dynamic data back to [FeedPostRepostOfKindEnum].
class FeedPostRepostOfKindEnumTypeTransformer {
  factory FeedPostRepostOfKindEnumTypeTransformer() => _instance ??= const FeedPostRepostOfKindEnumTypeTransformer._();

  const FeedPostRepostOfKindEnumTypeTransformer._();

  String encode(FeedPostRepostOfKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FeedPostRepostOfKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FeedPostRepostOfKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return FeedPostRepostOfKindEnum.text;
        case r'doubt': return FeedPostRepostOfKindEnum.doubt;
        case r'question': return FeedPostRepostOfKindEnum.question;
        case r'study_log': return FeedPostRepostOfKindEnum.studyLog;
        case r'milestone': return FeedPostRepostOfKindEnum.milestone;
        case r'mock_score': return FeedPostRepostOfKindEnum.mockScore;
        case r'repost': return FeedPostRepostOfKindEnum.repost;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FeedPostRepostOfKindEnumTypeTransformer] instance.
  static FeedPostRepostOfKindEnumTypeTransformer? _instance;
}


