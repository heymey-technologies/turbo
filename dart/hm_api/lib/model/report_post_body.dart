//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReportPostBody {
  /// Returns a new [ReportPostBody] instance.
  ReportPostBody({
    required this.targetKind,
    required this.targetId,
    required this.reason,
    this.note,
  });

  ReportPostBodyTargetKindEnum targetKind;

  String targetId;

  ReportPostBodyReasonEnum reason;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? note;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportPostBody &&
    other.targetKind == targetKind &&
    other.targetId == targetId &&
    other.reason == reason &&
    other.note == note;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (targetKind.hashCode) +
    (targetId.hashCode) +
    (reason.hashCode) +
    (note == null ? 0 : note!.hashCode);

  @override
  String toString() => 'ReportPostBody[targetKind=$targetKind, targetId=$targetId, reason=$reason, note=$note]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'targetKind'] = this.targetKind;
      json[r'targetId'] = this.targetId;
      json[r'reason'] = this.reason;
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
    return json;
  }

  /// Returns a new [ReportPostBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportPostBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReportPostBody[$key]" is missing from JSON.');
        });
        assert(json[r'targetKind'] != null, 'Required key "ReportPostBody[targetKind]" has a null value in JSON.');
        assert(json[r'targetId'] != null, 'Required key "ReportPostBody[targetId]" has a null value in JSON.');
        assert(json[r'reason'] != null, 'Required key "ReportPostBody[reason]" has a null value in JSON.');
        return true;
      }());

      return ReportPostBody(
        targetKind: ReportPostBodyTargetKindEnum.fromJson(json[r'targetKind'])!,
        targetId: mapValueOfType<String>(json, r'targetId')!,
        reason: ReportPostBodyReasonEnum.fromJson(json[r'reason'])!,
        note: mapValueOfType<String>(json, r'note'),
      );
    }
    return null;
  }

  static List<ReportPostBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportPostBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportPostBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportPostBody> mapFromJson(dynamic json) {
    final map = <String, ReportPostBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportPostBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportPostBody-objects as value to a dart map
  static Map<String, List<ReportPostBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportPostBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportPostBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'targetKind',
    'targetId',
    'reason',
  };
}


class ReportPostBodyTargetKindEnum {
  /// Instantiate a new enum with the provided [value].
  const ReportPostBodyTargetKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const post = ReportPostBodyTargetKindEnum._(r'post');
  static const postComment = ReportPostBodyTargetKindEnum._(r'post_comment');

  /// List of all possible values in this [enum][ReportPostBodyTargetKindEnum].
  static const values = <ReportPostBodyTargetKindEnum>[
    post,
    postComment,
  ];

  static ReportPostBodyTargetKindEnum? fromJson(dynamic value) => ReportPostBodyTargetKindEnumTypeTransformer().decode(value);

  static List<ReportPostBodyTargetKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportPostBodyTargetKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportPostBodyTargetKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReportPostBodyTargetKindEnum] to String,
/// and [decode] dynamic data back to [ReportPostBodyTargetKindEnum].
class ReportPostBodyTargetKindEnumTypeTransformer {
  factory ReportPostBodyTargetKindEnumTypeTransformer() => _instance ??= const ReportPostBodyTargetKindEnumTypeTransformer._();

  const ReportPostBodyTargetKindEnumTypeTransformer._();

  String encode(ReportPostBodyTargetKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ReportPostBodyTargetKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReportPostBodyTargetKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'post': return ReportPostBodyTargetKindEnum.post;
        case r'post_comment': return ReportPostBodyTargetKindEnum.postComment;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ReportPostBodyTargetKindEnumTypeTransformer] instance.
  static ReportPostBodyTargetKindEnumTypeTransformer? _instance;
}



class ReportPostBodyReasonEnum {
  /// Instantiate a new enum with the provided [value].
  const ReportPostBodyReasonEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const harassment = ReportPostBodyReasonEnum._(r'harassment');
  static const spam = ReportPostBodyReasonEnum._(r'spam');
  static const hate = ReportPostBodyReasonEnum._(r'hate');
  static const selfHarm = ReportPostBodyReasonEnum._(r'self_harm');
  static const cheating = ReportPostBodyReasonEnum._(r'cheating');
  static const other = ReportPostBodyReasonEnum._(r'other');

  /// List of all possible values in this [enum][ReportPostBodyReasonEnum].
  static const values = <ReportPostBodyReasonEnum>[
    harassment,
    spam,
    hate,
    selfHarm,
    cheating,
    other,
  ];

  static ReportPostBodyReasonEnum? fromJson(dynamic value) => ReportPostBodyReasonEnumTypeTransformer().decode(value);

  static List<ReportPostBodyReasonEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportPostBodyReasonEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportPostBodyReasonEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReportPostBodyReasonEnum] to String,
/// and [decode] dynamic data back to [ReportPostBodyReasonEnum].
class ReportPostBodyReasonEnumTypeTransformer {
  factory ReportPostBodyReasonEnumTypeTransformer() => _instance ??= const ReportPostBodyReasonEnumTypeTransformer._();

  const ReportPostBodyReasonEnumTypeTransformer._();

  String encode(ReportPostBodyReasonEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ReportPostBodyReasonEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReportPostBodyReasonEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'harassment': return ReportPostBodyReasonEnum.harassment;
        case r'spam': return ReportPostBodyReasonEnum.spam;
        case r'hate': return ReportPostBodyReasonEnum.hate;
        case r'self_harm': return ReportPostBodyReasonEnum.selfHarm;
        case r'cheating': return ReportPostBodyReasonEnum.cheating;
        case r'other': return ReportPostBodyReasonEnum.other;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ReportPostBodyReasonEnumTypeTransformer] instance.
  static ReportPostBodyReasonEnumTypeTransformer? _instance;
}


