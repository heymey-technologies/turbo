//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskQuestionBulkBody {
  /// Returns a new [DeskQuestionBulkBody] instance.
  DeskQuestionBulkBody({
    required this.action,
    this.ids = const [],
    this.filter,
    this.afterId,
    this.limit = 100,
    this.note,
    this.targetTopicId,
    this.dryRun = false,
  });

  BulkQuestionAction action;

  List<String> ids;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DeskQuestionBulkBodyFilter? filter;

  String? afterId;

  /// Minimum value: 1
  /// Maximum value: 200
  int limit;

  String? note;

  String? targetTopicId;

  bool dryRun;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskQuestionBulkBody &&
    other.action == action &&
    _deepEquality.equals(other.ids, ids) &&
    other.filter == filter &&
    other.afterId == afterId &&
    other.limit == limit &&
    other.note == note &&
    other.targetTopicId == targetTopicId &&
    other.dryRun == dryRun;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (action.hashCode) +
    (ids.hashCode) +
    (filter == null ? 0 : filter!.hashCode) +
    (afterId == null ? 0 : afterId!.hashCode) +
    (limit.hashCode) +
    (note == null ? 0 : note!.hashCode) +
    (targetTopicId == null ? 0 : targetTopicId!.hashCode) +
    (dryRun.hashCode);

  @override
  String toString() => 'DeskQuestionBulkBody[action=$action, ids=$ids, filter=$filter, afterId=$afterId, limit=$limit, note=$note, targetTopicId=$targetTopicId, dryRun=$dryRun]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'action'] = this.action;
      json[r'ids'] = this.ids;
    if (this.filter != null) {
      json[r'filter'] = this.filter;
    } else {
      json[r'filter'] = null;
    }
    if (this.afterId != null) {
      json[r'afterId'] = this.afterId;
    } else {
      json[r'afterId'] = null;
    }
      json[r'limit'] = this.limit;
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
    if (this.targetTopicId != null) {
      json[r'targetTopicId'] = this.targetTopicId;
    } else {
      json[r'targetTopicId'] = null;
    }
      json[r'dryRun'] = this.dryRun;
    return json;
  }

  /// Returns a new [DeskQuestionBulkBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskQuestionBulkBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskQuestionBulkBody[$key]" is missing from JSON.');
        });
        assert(json[r'action'] != null, 'Required key "DeskQuestionBulkBody[action]" has a null value in JSON.');
        return true;
      }());

      return DeskQuestionBulkBody(
        action: BulkQuestionAction.fromJson(json[r'action'])!,
        ids: json[r'ids'] is Iterable
            ? (json[r'ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        filter: DeskQuestionBulkBodyFilter.fromJson(json[r'filter']),
        afterId: mapValueOfType<String>(json, r'afterId'),
        limit: mapValueOfType<int>(json, r'limit') ?? 100,
        note: mapValueOfType<String>(json, r'note'),
        targetTopicId: mapValueOfType<String>(json, r'targetTopicId'),
        dryRun: mapValueOfType<bool>(json, r'dryRun') ?? false,
      );
    }
    return null;
  }

  static List<DeskQuestionBulkBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskQuestionBulkBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskQuestionBulkBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskQuestionBulkBody> mapFromJson(dynamic json) {
    final map = <String, DeskQuestionBulkBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskQuestionBulkBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskQuestionBulkBody-objects as value to a dart map
  static Map<String, List<DeskQuestionBulkBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskQuestionBulkBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskQuestionBulkBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'action',
  };
}

