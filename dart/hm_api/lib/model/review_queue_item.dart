//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReviewQueueItem {
  /// Returns a new [ReviewQueueItem] instance.
  ReviewQueueItem({
    required this.id,
    required this.kind,
    required this.preview,
    required this.topicId,
    required this.topicLabel,
    required this.sourceKind,
    required this.status,
    required this.createdAt,
  });

  String id;

  ReviewKind kind;

  String preview;

  String topicId;

  String? topicLabel;

  String? sourceKind;

  String status;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReviewQueueItem &&
    other.id == id &&
    other.kind == kind &&
    other.preview == preview &&
    other.topicId == topicId &&
    other.topicLabel == topicLabel &&
    other.sourceKind == sourceKind &&
    other.status == status &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (preview.hashCode) +
    (topicId.hashCode) +
    (topicLabel == null ? 0 : topicLabel!.hashCode) +
    (sourceKind == null ? 0 : sourceKind!.hashCode) +
    (status.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'ReviewQueueItem[id=$id, kind=$kind, preview=$preview, topicId=$topicId, topicLabel=$topicLabel, sourceKind=$sourceKind, status=$status, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'preview'] = this.preview;
      json[r'topicId'] = this.topicId;
    if (this.topicLabel != null) {
      json[r'topicLabel'] = this.topicLabel;
    } else {
      json[r'topicLabel'] = null;
    }
    if (this.sourceKind != null) {
      json[r'sourceKind'] = this.sourceKind;
    } else {
      json[r'sourceKind'] = null;
    }
      json[r'status'] = this.status;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ReviewQueueItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReviewQueueItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReviewQueueItem[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ReviewQueueItem[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "ReviewQueueItem[kind]" has a null value in JSON.');
        assert(json[r'preview'] != null, 'Required key "ReviewQueueItem[preview]" has a null value in JSON.');
        assert(json[r'topicId'] != null, 'Required key "ReviewQueueItem[topicId]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "ReviewQueueItem[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "ReviewQueueItem[createdAt]" has a null value in JSON.');
        return true;
      }());

      return ReviewQueueItem(
        id: mapValueOfType<String>(json, r'id')!,
        kind: ReviewKind.fromJson(json[r'kind'])!,
        preview: mapValueOfType<String>(json, r'preview')!,
        topicId: mapValueOfType<String>(json, r'topicId')!,
        topicLabel: mapValueOfType<String>(json, r'topicLabel'),
        sourceKind: mapValueOfType<String>(json, r'sourceKind'),
        status: mapValueOfType<String>(json, r'status')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<ReviewQueueItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReviewQueueItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReviewQueueItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReviewQueueItem> mapFromJson(dynamic json) {
    final map = <String, ReviewQueueItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReviewQueueItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReviewQueueItem-objects as value to a dart map
  static Map<String, List<ReviewQueueItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReviewQueueItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReviewQueueItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'preview',
    'topicId',
    'topicLabel',
    'sourceKind',
    'status',
    'createdAt',
  };
}

