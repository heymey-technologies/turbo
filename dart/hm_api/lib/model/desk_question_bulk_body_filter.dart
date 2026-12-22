//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskQuestionBulkBodyFilter {
  /// Returns a new [DeskQuestionBulkBodyFilter] instance.
  DeskQuestionBulkBodyFilter({
    this.examCode,
    this.subjectCode,
    this.topicId,
    this.status,
    this.difficulty,
    this.language,
    this.sourceKind,
    this.year,
    this.hasImage,
    this.q,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? examCode;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? subjectCode;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? topicId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DeskQuestionStatus? status;

  /// Minimum value: 1
  /// Maximum value: 5
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? difficulty;

  DeskQuestionBulkBodyFilterLanguageEnum? language;

  DeskQuestionBulkBodyFilterSourceKindEnum? sourceKind;

  /// Minimum value: 1950
  /// Maximum value: 2100
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? year;

  DeskQuestionBulkBodyFilterHasImageEnum? hasImage;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? q;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskQuestionBulkBodyFilter &&
    other.examCode == examCode &&
    other.subjectCode == subjectCode &&
    other.topicId == topicId &&
    other.status == status &&
    other.difficulty == difficulty &&
    other.language == language &&
    other.sourceKind == sourceKind &&
    other.year == year &&
    other.hasImage == hasImage &&
    other.q == q;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode == null ? 0 : examCode!.hashCode) +
    (subjectCode == null ? 0 : subjectCode!.hashCode) +
    (topicId == null ? 0 : topicId!.hashCode) +
    (status == null ? 0 : status!.hashCode) +
    (difficulty == null ? 0 : difficulty!.hashCode) +
    (language == null ? 0 : language!.hashCode) +
    (sourceKind == null ? 0 : sourceKind!.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (hasImage == null ? 0 : hasImage!.hashCode) +
    (q == null ? 0 : q!.hashCode);

  @override
  String toString() => 'DeskQuestionBulkBodyFilter[examCode=$examCode, subjectCode=$subjectCode, topicId=$topicId, status=$status, difficulty=$difficulty, language=$language, sourceKind=$sourceKind, year=$year, hasImage=$hasImage, q=$q]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.examCode != null) {
      json[r'examCode'] = this.examCode;
    } else {
      json[r'examCode'] = null;
    }
    if (this.subjectCode != null) {
      json[r'subjectCode'] = this.subjectCode;
    } else {
      json[r'subjectCode'] = null;
    }
    if (this.topicId != null) {
      json[r'topicId'] = this.topicId;
    } else {
      json[r'topicId'] = null;
    }
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.difficulty != null) {
      json[r'difficulty'] = this.difficulty;
    } else {
      json[r'difficulty'] = null;
    }
    if (this.language != null) {
      json[r'language'] = this.language;
    } else {
      json[r'language'] = null;
    }
    if (this.sourceKind != null) {
      json[r'sourceKind'] = this.sourceKind;
    } else {
      json[r'sourceKind'] = null;
    }
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
    if (this.hasImage != null) {
      json[r'hasImage'] = this.hasImage;
    } else {
      json[r'hasImage'] = null;
    }
    if (this.q != null) {
      json[r'q'] = this.q;
    } else {
      json[r'q'] = null;
    }
    return json;
  }

  /// Returns a new [DeskQuestionBulkBodyFilter] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskQuestionBulkBodyFilter? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskQuestionBulkBodyFilter[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskQuestionBulkBodyFilter(
        examCode: mapValueOfType<String>(json, r'examCode'),
        subjectCode: mapValueOfType<String>(json, r'subjectCode'),
        topicId: mapValueOfType<String>(json, r'topicId'),
        status: DeskQuestionStatus.fromJson(json[r'status']),
        difficulty: mapValueOfType<int>(json, r'difficulty'),
        language: DeskQuestionBulkBodyFilterLanguageEnum.fromJson(json[r'language']),
        sourceKind: DeskQuestionBulkBodyFilterSourceKindEnum.fromJson(json[r'sourceKind']),
        year: mapValueOfType<int>(json, r'year'),
        hasImage: DeskQuestionBulkBodyFilterHasImageEnum.fromJson(json[r'hasImage']),
        q: mapValueOfType<String>(json, r'q'),
      );
    }
    return null;
  }

  static List<DeskQuestionBulkBodyFilter> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskQuestionBulkBodyFilter>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskQuestionBulkBodyFilter.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskQuestionBulkBodyFilter> mapFromJson(dynamic json) {
    final map = <String, DeskQuestionBulkBodyFilter>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskQuestionBulkBodyFilter.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskQuestionBulkBodyFilter-objects as value to a dart map
  static Map<String, List<DeskQuestionBulkBodyFilter>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskQuestionBulkBodyFilter>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskQuestionBulkBodyFilter.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class DeskQuestionBulkBodyFilterLanguageEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskQuestionBulkBodyFilterLanguageEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const en = DeskQuestionBulkBodyFilterLanguageEnum._(r'en');
  static const ta = DeskQuestionBulkBodyFilterLanguageEnum._(r'ta');

  /// List of all possible values in this [enum][DeskQuestionBulkBodyFilterLanguageEnum].
  static const values = <DeskQuestionBulkBodyFilterLanguageEnum>[
    en,
    ta,
  ];

  static DeskQuestionBulkBodyFilterLanguageEnum? fromJson(dynamic value) => DeskQuestionBulkBodyFilterLanguageEnumTypeTransformer().decode(value);

  static List<DeskQuestionBulkBodyFilterLanguageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskQuestionBulkBodyFilterLanguageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskQuestionBulkBodyFilterLanguageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskQuestionBulkBodyFilterLanguageEnum] to String,
/// and [decode] dynamic data back to [DeskQuestionBulkBodyFilterLanguageEnum].
class DeskQuestionBulkBodyFilterLanguageEnumTypeTransformer {
  factory DeskQuestionBulkBodyFilterLanguageEnumTypeTransformer() => _instance ??= const DeskQuestionBulkBodyFilterLanguageEnumTypeTransformer._();

  const DeskQuestionBulkBodyFilterLanguageEnumTypeTransformer._();

  String encode(DeskQuestionBulkBodyFilterLanguageEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskQuestionBulkBodyFilterLanguageEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskQuestionBulkBodyFilterLanguageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'en': return DeskQuestionBulkBodyFilterLanguageEnum.en;
        case r'ta': return DeskQuestionBulkBodyFilterLanguageEnum.ta;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskQuestionBulkBodyFilterLanguageEnumTypeTransformer] instance.
  static DeskQuestionBulkBodyFilterLanguageEnumTypeTransformer? _instance;
}



class DeskQuestionBulkBodyFilterSourceKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskQuestionBulkBodyFilterSourceKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pyq = DeskQuestionBulkBodyFilterSourceKindEnum._(r'pyq');
  static const textbook = DeskQuestionBulkBodyFilterSourceKindEnum._(r'textbook');
  static const official = DeskQuestionBulkBodyFilterSourceKindEnum._(r'official');
  static const original = DeskQuestionBulkBodyFilterSourceKindEnum._(r'original');

  /// List of all possible values in this [enum][DeskQuestionBulkBodyFilterSourceKindEnum].
  static const values = <DeskQuestionBulkBodyFilterSourceKindEnum>[
    pyq,
    textbook,
    official,
    original,
  ];

  static DeskQuestionBulkBodyFilterSourceKindEnum? fromJson(dynamic value) => DeskQuestionBulkBodyFilterSourceKindEnumTypeTransformer().decode(value);

  static List<DeskQuestionBulkBodyFilterSourceKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskQuestionBulkBodyFilterSourceKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskQuestionBulkBodyFilterSourceKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskQuestionBulkBodyFilterSourceKindEnum] to String,
/// and [decode] dynamic data back to [DeskQuestionBulkBodyFilterSourceKindEnum].
class DeskQuestionBulkBodyFilterSourceKindEnumTypeTransformer {
  factory DeskQuestionBulkBodyFilterSourceKindEnumTypeTransformer() => _instance ??= const DeskQuestionBulkBodyFilterSourceKindEnumTypeTransformer._();

  const DeskQuestionBulkBodyFilterSourceKindEnumTypeTransformer._();

  String encode(DeskQuestionBulkBodyFilterSourceKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskQuestionBulkBodyFilterSourceKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskQuestionBulkBodyFilterSourceKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pyq': return DeskQuestionBulkBodyFilterSourceKindEnum.pyq;
        case r'textbook': return DeskQuestionBulkBodyFilterSourceKindEnum.textbook;
        case r'official': return DeskQuestionBulkBodyFilterSourceKindEnum.official;
        case r'original': return DeskQuestionBulkBodyFilterSourceKindEnum.original;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskQuestionBulkBodyFilterSourceKindEnumTypeTransformer] instance.
  static DeskQuestionBulkBodyFilterSourceKindEnumTypeTransformer? _instance;
}



class DeskQuestionBulkBodyFilterHasImageEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskQuestionBulkBodyFilterHasImageEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const yes = DeskQuestionBulkBodyFilterHasImageEnum._(r'yes');
  static const no = DeskQuestionBulkBodyFilterHasImageEnum._(r'no');

  /// List of all possible values in this [enum][DeskQuestionBulkBodyFilterHasImageEnum].
  static const values = <DeskQuestionBulkBodyFilterHasImageEnum>[
    yes,
    no,
  ];

  static DeskQuestionBulkBodyFilterHasImageEnum? fromJson(dynamic value) => DeskQuestionBulkBodyFilterHasImageEnumTypeTransformer().decode(value);

  static List<DeskQuestionBulkBodyFilterHasImageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskQuestionBulkBodyFilterHasImageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskQuestionBulkBodyFilterHasImageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskQuestionBulkBodyFilterHasImageEnum] to String,
/// and [decode] dynamic data back to [DeskQuestionBulkBodyFilterHasImageEnum].
class DeskQuestionBulkBodyFilterHasImageEnumTypeTransformer {
  factory DeskQuestionBulkBodyFilterHasImageEnumTypeTransformer() => _instance ??= const DeskQuestionBulkBodyFilterHasImageEnumTypeTransformer._();

  const DeskQuestionBulkBodyFilterHasImageEnumTypeTransformer._();

  String encode(DeskQuestionBulkBodyFilterHasImageEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskQuestionBulkBodyFilterHasImageEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskQuestionBulkBodyFilterHasImageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'yes': return DeskQuestionBulkBodyFilterHasImageEnum.yes;
        case r'no': return DeskQuestionBulkBodyFilterHasImageEnum.no;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskQuestionBulkBodyFilterHasImageEnumTypeTransformer] instance.
  static DeskQuestionBulkBodyFilterHasImageEnumTypeTransformer? _instance;
}


