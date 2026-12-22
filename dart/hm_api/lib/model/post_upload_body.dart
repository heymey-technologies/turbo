//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PostUploadBody {
  /// Returns a new [PostUploadBody] instance.
  PostUploadBody({
    required this.contentType,
    required this.bytes,
    required this.width,
    required this.height,
  });

  PostUploadBodyContentTypeEnum contentType;

  /// Minimum value: 1
  /// Maximum value: 5242880
  int bytes;

  /// Minimum value: 1
  /// Maximum value: 8000
  int width;

  /// Minimum value: 1
  /// Maximum value: 8000
  int height;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PostUploadBody &&
    other.contentType == contentType &&
    other.bytes == bytes &&
    other.width == width &&
    other.height == height;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (contentType.hashCode) +
    (bytes.hashCode) +
    (width.hashCode) +
    (height.hashCode);

  @override
  String toString() => 'PostUploadBody[contentType=$contentType, bytes=$bytes, width=$width, height=$height]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'contentType'] = this.contentType;
      json[r'bytes'] = this.bytes;
      json[r'width'] = this.width;
      json[r'height'] = this.height;
    return json;
  }

  /// Returns a new [PostUploadBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PostUploadBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PostUploadBody[$key]" is missing from JSON.');
        });
        assert(json[r'contentType'] != null, 'Required key "PostUploadBody[contentType]" has a null value in JSON.');
        assert(json[r'bytes'] != null, 'Required key "PostUploadBody[bytes]" has a null value in JSON.');
        assert(json[r'width'] != null, 'Required key "PostUploadBody[width]" has a null value in JSON.');
        assert(json[r'height'] != null, 'Required key "PostUploadBody[height]" has a null value in JSON.');
        return true;
      }());

      return PostUploadBody(
        contentType: PostUploadBodyContentTypeEnum.fromJson(json[r'contentType'])!,
        bytes: mapValueOfType<int>(json, r'bytes')!,
        width: mapValueOfType<int>(json, r'width')!,
        height: mapValueOfType<int>(json, r'height')!,
      );
    }
    return null;
  }

  static List<PostUploadBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PostUploadBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PostUploadBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PostUploadBody> mapFromJson(dynamic json) {
    final map = <String, PostUploadBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PostUploadBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PostUploadBody-objects as value to a dart map
  static Map<String, List<PostUploadBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PostUploadBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PostUploadBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'contentType',
    'bytes',
    'width',
    'height',
  };
}


class PostUploadBodyContentTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const PostUploadBodyContentTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const imageSlashJpeg = PostUploadBodyContentTypeEnum._(r'image/jpeg');
  static const imageSlashPng = PostUploadBodyContentTypeEnum._(r'image/png');
  static const imageSlashWebp = PostUploadBodyContentTypeEnum._(r'image/webp');

  /// List of all possible values in this [enum][PostUploadBodyContentTypeEnum].
  static const values = <PostUploadBodyContentTypeEnum>[
    imageSlashJpeg,
    imageSlashPng,
    imageSlashWebp,
  ];

  static PostUploadBodyContentTypeEnum? fromJson(dynamic value) => PostUploadBodyContentTypeEnumTypeTransformer().decode(value);

  static List<PostUploadBodyContentTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PostUploadBodyContentTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PostUploadBodyContentTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PostUploadBodyContentTypeEnum] to String,
/// and [decode] dynamic data back to [PostUploadBodyContentTypeEnum].
class PostUploadBodyContentTypeEnumTypeTransformer {
  factory PostUploadBodyContentTypeEnumTypeTransformer() => _instance ??= const PostUploadBodyContentTypeEnumTypeTransformer._();

  const PostUploadBodyContentTypeEnumTypeTransformer._();

  String encode(PostUploadBodyContentTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PostUploadBodyContentTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PostUploadBodyContentTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'image/jpeg': return PostUploadBodyContentTypeEnum.imageSlashJpeg;
        case r'image/png': return PostUploadBodyContentTypeEnum.imageSlashPng;
        case r'image/webp': return PostUploadBodyContentTypeEnum.imageSlashWebp;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PostUploadBodyContentTypeEnumTypeTransformer] instance.
  static PostUploadBodyContentTypeEnumTypeTransformer? _instance;
}


