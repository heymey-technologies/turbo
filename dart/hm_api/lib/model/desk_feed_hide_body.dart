//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskFeedHideBody {
  /// Returns a new [DeskFeedHideBody] instance.
  DeskFeedHideBody({
    required this.targetKind,
    required this.targetId,
    required this.reasonShown,
    this.internalNote,
  });

  DeskFeedHideBodyTargetKindEnum targetKind;

  String targetId;

  String reasonShown;

  String? internalNote;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskFeedHideBody &&
    other.targetKind == targetKind &&
    other.targetId == targetId &&
    other.reasonShown == reasonShown &&
    other.internalNote == internalNote;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (targetKind.hashCode) +
    (targetId.hashCode) +
    (reasonShown.hashCode) +
    (internalNote == null ? 0 : internalNote!.hashCode);

  @override
  String toString() => 'DeskFeedHideBody[targetKind=$targetKind, targetId=$targetId, reasonShown=$reasonShown, internalNote=$internalNote]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'targetKind'] = this.targetKind;
      json[r'targetId'] = this.targetId;
      json[r'reasonShown'] = this.reasonShown;
    if (this.internalNote != null) {
      json[r'internalNote'] = this.internalNote;
    } else {
      json[r'internalNote'] = null;
    }
    return json;
  }

  /// Returns a new [DeskFeedHideBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskFeedHideBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskFeedHideBody[$key]" is missing from JSON.');
        });
        assert(json[r'targetKind'] != null, 'Required key "DeskFeedHideBody[targetKind]" has a null value in JSON.');
        assert(json[r'targetId'] != null, 'Required key "DeskFeedHideBody[targetId]" has a null value in JSON.');
        assert(json[r'reasonShown'] != null, 'Required key "DeskFeedHideBody[reasonShown]" has a null value in JSON.');
        return true;
      }());

      return DeskFeedHideBody(
        targetKind: DeskFeedHideBodyTargetKindEnum.fromJson(json[r'targetKind'])!,
        targetId: mapValueOfType<String>(json, r'targetId')!,
        reasonShown: mapValueOfType<String>(json, r'reasonShown')!,
        internalNote: mapValueOfType<String>(json, r'internalNote'),
      );
    }
    return null;
  }

  static List<DeskFeedHideBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskFeedHideBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskFeedHideBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskFeedHideBody> mapFromJson(dynamic json) {
    final map = <String, DeskFeedHideBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskFeedHideBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskFeedHideBody-objects as value to a dart map
  static Map<String, List<DeskFeedHideBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskFeedHideBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskFeedHideBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'targetKind',
    'targetId',
    'reasonShown',
  };
}


class DeskFeedHideBodyTargetKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskFeedHideBodyTargetKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const post = DeskFeedHideBodyTargetKindEnum._(r'post');
  static const postComment = DeskFeedHideBodyTargetKindEnum._(r'post_comment');

  /// List of all possible values in this [enum][DeskFeedHideBodyTargetKindEnum].
  static const values = <DeskFeedHideBodyTargetKindEnum>[
    post,
    postComment,
  ];

  static DeskFeedHideBodyTargetKindEnum? fromJson(dynamic value) => DeskFeedHideBodyTargetKindEnumTypeTransformer().decode(value);

  static List<DeskFeedHideBodyTargetKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskFeedHideBodyTargetKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskFeedHideBodyTargetKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskFeedHideBodyTargetKindEnum] to String,
/// and [decode] dynamic data back to [DeskFeedHideBodyTargetKindEnum].
class DeskFeedHideBodyTargetKindEnumTypeTransformer {
  factory DeskFeedHideBodyTargetKindEnumTypeTransformer() => _instance ??= const DeskFeedHideBodyTargetKindEnumTypeTransformer._();

  const DeskFeedHideBodyTargetKindEnumTypeTransformer._();

  String encode(DeskFeedHideBodyTargetKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskFeedHideBodyTargetKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskFeedHideBodyTargetKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'post': return DeskFeedHideBodyTargetKindEnum.post;
        case r'post_comment': return DeskFeedHideBodyTargetKindEnum.postComment;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskFeedHideBodyTargetKindEnumTypeTransformer] instance.
  static DeskFeedHideBodyTargetKindEnumTypeTransformer? _instance;
}


