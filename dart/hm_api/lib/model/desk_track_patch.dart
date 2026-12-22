//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskTrackPatch {
  /// Returns a new [DeskTrackPatch] instance.
  DeskTrackPatch({
    this.status,
    this.fullPrep,
    this.patternMode,
    this.patternQuestions,
    this.patternMinutes,
    this.negativeMarking,
    this.notificationUrl,
    this.verified,
  });

  DeskTrackPatchStatusEnum? status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? fullPrep;

  DeskTrackPatchPatternModeEnum? patternMode;

  /// Minimum value: 1
  /// Maximum value: 1000
  int? patternQuestions;

  /// Minimum value: 1
  /// Maximum value: 600
  int? patternMinutes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? negativeMarking;

  String? notificationUrl;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? verified;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskTrackPatch &&
    other.status == status &&
    other.fullPrep == fullPrep &&
    other.patternMode == patternMode &&
    other.patternQuestions == patternQuestions &&
    other.patternMinutes == patternMinutes &&
    other.negativeMarking == negativeMarking &&
    other.notificationUrl == notificationUrl &&
    other.verified == verified;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status == null ? 0 : status!.hashCode) +
    (fullPrep == null ? 0 : fullPrep!.hashCode) +
    (patternMode == null ? 0 : patternMode!.hashCode) +
    (patternQuestions == null ? 0 : patternQuestions!.hashCode) +
    (patternMinutes == null ? 0 : patternMinutes!.hashCode) +
    (negativeMarking == null ? 0 : negativeMarking!.hashCode) +
    (notificationUrl == null ? 0 : notificationUrl!.hashCode) +
    (verified == null ? 0 : verified!.hashCode);

  @override
  String toString() => 'DeskTrackPatch[status=$status, fullPrep=$fullPrep, patternMode=$patternMode, patternQuestions=$patternQuestions, patternMinutes=$patternMinutes, negativeMarking=$negativeMarking, notificationUrl=$notificationUrl, verified=$verified]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.fullPrep != null) {
      json[r'fullPrep'] = this.fullPrep;
    } else {
      json[r'fullPrep'] = null;
    }
    if (this.patternMode != null) {
      json[r'patternMode'] = this.patternMode;
    } else {
      json[r'patternMode'] = null;
    }
    if (this.patternQuestions != null) {
      json[r'patternQuestions'] = this.patternQuestions;
    } else {
      json[r'patternQuestions'] = null;
    }
    if (this.patternMinutes != null) {
      json[r'patternMinutes'] = this.patternMinutes;
    } else {
      json[r'patternMinutes'] = null;
    }
    if (this.negativeMarking != null) {
      json[r'negativeMarking'] = this.negativeMarking;
    } else {
      json[r'negativeMarking'] = null;
    }
    if (this.notificationUrl != null) {
      json[r'notificationUrl'] = this.notificationUrl;
    } else {
      json[r'notificationUrl'] = null;
    }
    if (this.verified != null) {
      json[r'verified'] = this.verified;
    } else {
      json[r'verified'] = null;
    }
    return json;
  }

  /// Returns a new [DeskTrackPatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskTrackPatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskTrackPatch[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskTrackPatch(
        status: DeskTrackPatchStatusEnum.fromJson(json[r'status']),
        fullPrep: mapValueOfType<bool>(json, r'fullPrep'),
        patternMode: DeskTrackPatchPatternModeEnum.fromJson(json[r'patternMode']),
        patternQuestions: mapValueOfType<int>(json, r'patternQuestions'),
        patternMinutes: mapValueOfType<int>(json, r'patternMinutes'),
        negativeMarking: mapValueOfType<bool>(json, r'negativeMarking'),
        notificationUrl: mapValueOfType<String>(json, r'notificationUrl'),
        verified: mapValueOfType<bool>(json, r'verified'),
      );
    }
    return null;
  }

  static List<DeskTrackPatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTrackPatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTrackPatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskTrackPatch> mapFromJson(dynamic json) {
    final map = <String, DeskTrackPatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskTrackPatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskTrackPatch-objects as value to a dart map
  static Map<String, List<DeskTrackPatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskTrackPatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskTrackPatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class DeskTrackPatchStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskTrackPatchStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const published = DeskTrackPatchStatusEnum._(r'published');
  static const draft = DeskTrackPatchStatusEnum._(r'draft');

  /// List of all possible values in this [enum][DeskTrackPatchStatusEnum].
  static const values = <DeskTrackPatchStatusEnum>[
    published,
    draft,
  ];

  static DeskTrackPatchStatusEnum? fromJson(dynamic value) => DeskTrackPatchStatusEnumTypeTransformer().decode(value);

  static List<DeskTrackPatchStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTrackPatchStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTrackPatchStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskTrackPatchStatusEnum] to String,
/// and [decode] dynamic data back to [DeskTrackPatchStatusEnum].
class DeskTrackPatchStatusEnumTypeTransformer {
  factory DeskTrackPatchStatusEnumTypeTransformer() => _instance ??= const DeskTrackPatchStatusEnumTypeTransformer._();

  const DeskTrackPatchStatusEnumTypeTransformer._();

  String encode(DeskTrackPatchStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskTrackPatchStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskTrackPatchStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'published': return DeskTrackPatchStatusEnum.published;
        case r'draft': return DeskTrackPatchStatusEnum.draft;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskTrackPatchStatusEnumTypeTransformer] instance.
  static DeskTrackPatchStatusEnumTypeTransformer? _instance;
}



class DeskTrackPatchPatternModeEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskTrackPatchPatternModeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const omr = DeskTrackPatchPatternModeEnum._(r'omr');
  static const cbt = DeskTrackPatchPatternModeEnum._(r'cbt');

  /// List of all possible values in this [enum][DeskTrackPatchPatternModeEnum].
  static const values = <DeskTrackPatchPatternModeEnum>[
    omr,
    cbt,
  ];

  static DeskTrackPatchPatternModeEnum? fromJson(dynamic value) => DeskTrackPatchPatternModeEnumTypeTransformer().decode(value);

  static List<DeskTrackPatchPatternModeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTrackPatchPatternModeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTrackPatchPatternModeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskTrackPatchPatternModeEnum] to String,
/// and [decode] dynamic data back to [DeskTrackPatchPatternModeEnum].
class DeskTrackPatchPatternModeEnumTypeTransformer {
  factory DeskTrackPatchPatternModeEnumTypeTransformer() => _instance ??= const DeskTrackPatchPatternModeEnumTypeTransformer._();

  const DeskTrackPatchPatternModeEnumTypeTransformer._();

  String encode(DeskTrackPatchPatternModeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskTrackPatchPatternModeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskTrackPatchPatternModeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'omr': return DeskTrackPatchPatternModeEnum.omr;
        case r'cbt': return DeskTrackPatchPatternModeEnum.cbt;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskTrackPatchPatternModeEnumTypeTransformer] instance.
  static DeskTrackPatchPatternModeEnumTypeTransformer? _instance;
}


