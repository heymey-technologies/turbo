//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudioItem {
  /// Returns a new [StudioItem] instance.
  StudioItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.topicId,
    required this.status,
    required this.reviewNote,
    required this.updatedAt,
  });

  String id;

  ReviewKind kind;

  String title;

  String topicId;

  String status;

  String? reviewNote;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudioItem &&
    other.id == id &&
    other.kind == kind &&
    other.title == title &&
    other.topicId == topicId &&
    other.status == status &&
    other.reviewNote == reviewNote &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (title.hashCode) +
    (topicId.hashCode) +
    (status.hashCode) +
    (reviewNote == null ? 0 : reviewNote!.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'StudioItem[id=$id, kind=$kind, title=$title, topicId=$topicId, status=$status, reviewNote=$reviewNote, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'title'] = this.title;
      json[r'topicId'] = this.topicId;
      json[r'status'] = this.status;
    if (this.reviewNote != null) {
      json[r'reviewNote'] = this.reviewNote;
    } else {
      json[r'reviewNote'] = null;
    }
      json[r'updatedAt'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [StudioItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudioItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudioItem[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "StudioItem[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "StudioItem[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "StudioItem[title]" has a null value in JSON.');
        assert(json[r'topicId'] != null, 'Required key "StudioItem[topicId]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "StudioItem[status]" has a null value in JSON.');
        assert(json[r'updatedAt'] != null, 'Required key "StudioItem[updatedAt]" has a null value in JSON.');
        return true;
      }());

      return StudioItem(
        id: mapValueOfType<String>(json, r'id')!,
        kind: ReviewKind.fromJson(json[r'kind'])!,
        title: mapValueOfType<String>(json, r'title')!,
        topicId: mapValueOfType<String>(json, r'topicId')!,
        status: mapValueOfType<String>(json, r'status')!,
        reviewNote: mapValueOfType<String>(json, r'reviewNote'),
        updatedAt: mapDateTime(json, r'updatedAt', r'')!,
      );
    }
    return null;
  }

  static List<StudioItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudioItem> mapFromJson(dynamic json) {
    final map = <String, StudioItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudioItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudioItem-objects as value to a dart map
  static Map<String, List<StudioItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudioItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudioItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'title',
    'topicId',
    'status',
    'reviewNote',
    'updatedAt',
  };
}

