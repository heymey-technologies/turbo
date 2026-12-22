//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskFeedPage {
  /// Returns a new [DeskFeedPage] instance.
  DeskFeedPage({
    this.items = const [],
    required this.nextCursor,
    this.total,
    this.guidelines = const [],
  });

  List<DeskFeedPost> items;

  String? nextCursor;

  int? total;

  List<String> guidelines;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskFeedPage &&
    _deepEquality.equals(other.items, items) &&
    other.nextCursor == nextCursor &&
    other.total == total &&
    _deepEquality.equals(other.guidelines, guidelines);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (nextCursor == null ? 0 : nextCursor!.hashCode) +
    (total == null ? 0 : total!.hashCode) +
    (guidelines.hashCode);

  @override
  String toString() => 'DeskFeedPage[items=$items, nextCursor=$nextCursor, total=$total, guidelines=$guidelines]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
    if (this.nextCursor != null) {
      json[r'nextCursor'] = this.nextCursor;
    } else {
      json[r'nextCursor'] = null;
    }
    if (this.total != null) {
      json[r'total'] = this.total;
    } else {
      json[r'total'] = null;
    }
      json[r'guidelines'] = this.guidelines;
    return json;
  }

  /// Returns a new [DeskFeedPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskFeedPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskFeedPage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "DeskFeedPage[items]" has a null value in JSON.');
        assert(json[r'guidelines'] != null, 'Required key "DeskFeedPage[guidelines]" has a null value in JSON.');
        return true;
      }());

      return DeskFeedPage(
        items: DeskFeedPost.listFromJson(json[r'items']),
        nextCursor: mapValueOfType<String>(json, r'nextCursor'),
        total: mapValueOfType<int>(json, r'total'),
        guidelines: json[r'guidelines'] is Iterable
            ? (json[r'guidelines'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<DeskFeedPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskFeedPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskFeedPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskFeedPage> mapFromJson(dynamic json) {
    final map = <String, DeskFeedPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskFeedPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskFeedPage-objects as value to a dart map
  static Map<String, List<DeskFeedPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskFeedPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskFeedPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'nextCursor',
    'guidelines',
  };
}

