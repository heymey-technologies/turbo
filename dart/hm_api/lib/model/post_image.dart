//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PostImage {
  /// Returns a new [PostImage] instance.
  PostImage({
    required this.url,
    required this.width,
    required this.height,
  });

  String url;

  int width;

  int height;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PostImage &&
    other.url == url &&
    other.width == width &&
    other.height == height;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (url.hashCode) +
    (width.hashCode) +
    (height.hashCode);

  @override
  String toString() => 'PostImage[url=$url, width=$width, height=$height]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'url'] = this.url;
      json[r'width'] = this.width;
      json[r'height'] = this.height;
    return json;
  }

  /// Returns a new [PostImage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PostImage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PostImage[$key]" is missing from JSON.');
        });
        assert(json[r'url'] != null, 'Required key "PostImage[url]" has a null value in JSON.');
        assert(json[r'width'] != null, 'Required key "PostImage[width]" has a null value in JSON.');
        assert(json[r'height'] != null, 'Required key "PostImage[height]" has a null value in JSON.');
        return true;
      }());

      return PostImage(
        url: mapValueOfType<String>(json, r'url')!,
        width: mapValueOfType<int>(json, r'width')!,
        height: mapValueOfType<int>(json, r'height')!,
      );
    }
    return null;
  }

  static List<PostImage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PostImage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PostImage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PostImage> mapFromJson(dynamic json) {
    final map = <String, PostImage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PostImage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PostImage-objects as value to a dart map
  static Map<String, List<PostImage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PostImage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PostImage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'url',
    'width',
    'height',
  };
}

