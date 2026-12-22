//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FeedPage {
  /// Returns a new [FeedPage] instance.
  FeedPage({
    this.items = const [],
    required this.nextCursor,
    required this.imageUploads,
  });

  List<FeedPost> items;

  String? nextCursor;

  bool imageUploads;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FeedPage &&
    _deepEquality.equals(other.items, items) &&
    other.nextCursor == nextCursor &&
    other.imageUploads == imageUploads;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (nextCursor == null ? 0 : nextCursor!.hashCode) +
    (imageUploads.hashCode);

  @override
  String toString() => 'FeedPage[items=$items, nextCursor=$nextCursor, imageUploads=$imageUploads]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
    if (this.nextCursor != null) {
      json[r'nextCursor'] = this.nextCursor;
    } else {
      json[r'nextCursor'] = null;
    }
      json[r'imageUploads'] = this.imageUploads;
    return json;
  }

  /// Returns a new [FeedPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FeedPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FeedPage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "FeedPage[items]" has a null value in JSON.');
        assert(json[r'imageUploads'] != null, 'Required key "FeedPage[imageUploads]" has a null value in JSON.');
        return true;
      }());

      return FeedPage(
        items: FeedPost.listFromJson(json[r'items']),
        nextCursor: mapValueOfType<String>(json, r'nextCursor'),
        imageUploads: mapValueOfType<bool>(json, r'imageUploads')!,
      );
    }
    return null;
  }

  static List<FeedPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FeedPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FeedPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FeedPage> mapFromJson(dynamic json) {
    final map = <String, FeedPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FeedPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FeedPage-objects as value to a dart map
  static Map<String, List<FeedPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FeedPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FeedPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'nextCursor',
    'imageUploads',
  };
}

