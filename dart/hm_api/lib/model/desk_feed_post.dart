//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskFeedPost {
  /// Returns a new [DeskFeedPost] instance.
  DeskFeedPost({
    required this.id,
    required this.kind,
    required this.body,
    required this.imageCount,
    this.images = const [],
    required this.trackCode,
    required this.authorName,
    required this.likeCount,
    required this.commentCount,
    required this.hidden,
    this.reported = false,
    required this.createdAt,
  });

  String id;

  String kind;

  String body;

  int imageCount;

  List<PostImage> images;

  String? trackCode;

  String authorName;

  int likeCount;

  int commentCount;

  bool hidden;

  bool reported;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskFeedPost &&
    other.id == id &&
    other.kind == kind &&
    other.body == body &&
    other.imageCount == imageCount &&
    _deepEquality.equals(other.images, images) &&
    other.trackCode == trackCode &&
    other.authorName == authorName &&
    other.likeCount == likeCount &&
    other.commentCount == commentCount &&
    other.hidden == hidden &&
    other.reported == reported &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (body.hashCode) +
    (imageCount.hashCode) +
    (images.hashCode) +
    (trackCode == null ? 0 : trackCode!.hashCode) +
    (authorName.hashCode) +
    (likeCount.hashCode) +
    (commentCount.hashCode) +
    (hidden.hashCode) +
    (reported.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'DeskFeedPost[id=$id, kind=$kind, body=$body, imageCount=$imageCount, images=$images, trackCode=$trackCode, authorName=$authorName, likeCount=$likeCount, commentCount=$commentCount, hidden=$hidden, reported=$reported, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'body'] = this.body;
      json[r'imageCount'] = this.imageCount;
      json[r'images'] = this.images;
    if (this.trackCode != null) {
      json[r'trackCode'] = this.trackCode;
    } else {
      json[r'trackCode'] = null;
    }
      json[r'authorName'] = this.authorName;
      json[r'likeCount'] = this.likeCount;
      json[r'commentCount'] = this.commentCount;
      json[r'hidden'] = this.hidden;
      json[r'reported'] = this.reported;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [DeskFeedPost] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskFeedPost? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskFeedPost[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskFeedPost[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DeskFeedPost[kind]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "DeskFeedPost[body]" has a null value in JSON.');
        assert(json[r'imageCount'] != null, 'Required key "DeskFeedPost[imageCount]" has a null value in JSON.');
        assert(json[r'images'] != null, 'Required key "DeskFeedPost[images]" has a null value in JSON.');
        assert(json[r'authorName'] != null, 'Required key "DeskFeedPost[authorName]" has a null value in JSON.');
        assert(json[r'likeCount'] != null, 'Required key "DeskFeedPost[likeCount]" has a null value in JSON.');
        assert(json[r'commentCount'] != null, 'Required key "DeskFeedPost[commentCount]" has a null value in JSON.');
        assert(json[r'hidden'] != null, 'Required key "DeskFeedPost[hidden]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "DeskFeedPost[createdAt]" has a null value in JSON.');
        return true;
      }());

      return DeskFeedPost(
        id: mapValueOfType<String>(json, r'id')!,
        kind: mapValueOfType<String>(json, r'kind')!,
        body: mapValueOfType<String>(json, r'body')!,
        imageCount: mapValueOfType<int>(json, r'imageCount')!,
        images: PostImage.listFromJson(json[r'images']),
        trackCode: mapValueOfType<String>(json, r'trackCode'),
        authorName: mapValueOfType<String>(json, r'authorName')!,
        likeCount: mapValueOfType<int>(json, r'likeCount')!,
        commentCount: mapValueOfType<int>(json, r'commentCount')!,
        hidden: mapValueOfType<bool>(json, r'hidden')!,
        reported: mapValueOfType<bool>(json, r'reported') ?? false,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<DeskFeedPost> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskFeedPost>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskFeedPost.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskFeedPost> mapFromJson(dynamic json) {
    final map = <String, DeskFeedPost>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskFeedPost.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskFeedPost-objects as value to a dart map
  static Map<String, List<DeskFeedPost>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskFeedPost>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskFeedPost.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'body',
    'imageCount',
    'images',
    'trackCode',
    'authorName',
    'likeCount',
    'commentCount',
    'hidden',
    'createdAt',
  };
}

