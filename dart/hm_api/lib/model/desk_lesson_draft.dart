//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskLessonDraft {
  /// Returns a new [DeskLessonDraft] instance.
  DeskLessonDraft({
    required this.topicId,
    required this.lessonId,
    required this.status,
    required this.model,
  });

  String topicId;

  String lessonId;

  DeskLessonDraftStatusEnum status;

  String model;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskLessonDraft &&
    other.topicId == topicId &&
    other.lessonId == lessonId &&
    other.status == status &&
    other.model == model;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (topicId.hashCode) +
    (lessonId.hashCode) +
    (status.hashCode) +
    (model.hashCode);

  @override
  String toString() => 'DeskLessonDraft[topicId=$topicId, lessonId=$lessonId, status=$status, model=$model]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'topicId'] = this.topicId;
      json[r'lessonId'] = this.lessonId;
      json[r'status'] = this.status;
      json[r'model'] = this.model;
    return json;
  }

  /// Returns a new [DeskLessonDraft] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskLessonDraft? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskLessonDraft[$key]" is missing from JSON.');
        });
        assert(json[r'topicId'] != null, 'Required key "DeskLessonDraft[topicId]" has a null value in JSON.');
        assert(json[r'lessonId'] != null, 'Required key "DeskLessonDraft[lessonId]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskLessonDraft[status]" has a null value in JSON.');
        assert(json[r'model'] != null, 'Required key "DeskLessonDraft[model]" has a null value in JSON.');
        return true;
      }());

      return DeskLessonDraft(
        topicId: mapValueOfType<String>(json, r'topicId')!,
        lessonId: mapValueOfType<String>(json, r'lessonId')!,
        status: DeskLessonDraftStatusEnum.fromJson(json[r'status'])!,
        model: mapValueOfType<String>(json, r'model')!,
      );
    }
    return null;
  }

  static List<DeskLessonDraft> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskLessonDraft>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskLessonDraft.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskLessonDraft> mapFromJson(dynamic json) {
    final map = <String, DeskLessonDraft>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskLessonDraft.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskLessonDraft-objects as value to a dart map
  static Map<String, List<DeskLessonDraft>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskLessonDraft>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskLessonDraft.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'topicId',
    'lessonId',
    'status',
    'model',
  };
}


class DeskLessonDraftStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskLessonDraftStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const draft = DeskLessonDraftStatusEnum._(r'draft');

  /// List of all possible values in this [enum][DeskLessonDraftStatusEnum].
  static const values = <DeskLessonDraftStatusEnum>[
    draft,
  ];

  static DeskLessonDraftStatusEnum? fromJson(dynamic value) => DeskLessonDraftStatusEnumTypeTransformer().decode(value);

  static List<DeskLessonDraftStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskLessonDraftStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskLessonDraftStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskLessonDraftStatusEnum] to String,
/// and [decode] dynamic data back to [DeskLessonDraftStatusEnum].
class DeskLessonDraftStatusEnumTypeTransformer {
  factory DeskLessonDraftStatusEnumTypeTransformer() => _instance ??= const DeskLessonDraftStatusEnumTypeTransformer._();

  const DeskLessonDraftStatusEnumTypeTransformer._();

  String encode(DeskLessonDraftStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskLessonDraftStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskLessonDraftStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'draft': return DeskLessonDraftStatusEnum.draft;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskLessonDraftStatusEnumTypeTransformer] instance.
  static DeskLessonDraftStatusEnumTypeTransformer? _instance;
}


