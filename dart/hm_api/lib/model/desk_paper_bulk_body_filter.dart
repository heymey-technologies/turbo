//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperBulkBodyFilter {
  /// Returns a new [DeskPaperBulkBodyFilter] instance.
  DeskPaperBulkBodyFilter({
    this.status,
    this.examCode,
    this.year,
    this.kind,
    this.q,
  });

  DeskPaperBulkBodyFilterStatusEnum? status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? examCode;

  /// Minimum value: 1990
  /// Maximum value: 2100
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? year;

  DeskPaperBulkBodyFilterKindEnum? kind;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? q;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperBulkBodyFilter &&
    other.status == status &&
    other.examCode == examCode &&
    other.year == year &&
    other.kind == kind &&
    other.q == q;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status == null ? 0 : status!.hashCode) +
    (examCode == null ? 0 : examCode!.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (kind == null ? 0 : kind!.hashCode) +
    (q == null ? 0 : q!.hashCode);

  @override
  String toString() => 'DeskPaperBulkBodyFilter[status=$status, examCode=$examCode, year=$year, kind=$kind, q=$q]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.examCode != null) {
      json[r'examCode'] = this.examCode;
    } else {
      json[r'examCode'] = null;
    }
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
    if (this.kind != null) {
      json[r'kind'] = this.kind;
    } else {
      json[r'kind'] = null;
    }
    if (this.q != null) {
      json[r'q'] = this.q;
    } else {
      json[r'q'] = null;
    }
    return json;
  }

  /// Returns a new [DeskPaperBulkBodyFilter] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperBulkBodyFilter? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperBulkBodyFilter[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskPaperBulkBodyFilter(
        status: DeskPaperBulkBodyFilterStatusEnum.fromJson(json[r'status']),
        examCode: mapValueOfType<String>(json, r'examCode'),
        year: mapValueOfType<int>(json, r'year'),
        kind: DeskPaperBulkBodyFilterKindEnum.fromJson(json[r'kind']),
        q: mapValueOfType<String>(json, r'q'),
      );
    }
    return null;
  }

  static List<DeskPaperBulkBodyFilter> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperBulkBodyFilter>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperBulkBodyFilter.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperBulkBodyFilter> mapFromJson(dynamic json) {
    final map = <String, DeskPaperBulkBodyFilter>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperBulkBodyFilter.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperBulkBodyFilter-objects as value to a dart map
  static Map<String, List<DeskPaperBulkBodyFilter>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperBulkBodyFilter>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperBulkBodyFilter.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class DeskPaperBulkBodyFilterStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperBulkBodyFilterStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const hidden = DeskPaperBulkBodyFilterStatusEnum._(r'hidden');
  static const published = DeskPaperBulkBodyFilterStatusEnum._(r'published');

  /// List of all possible values in this [enum][DeskPaperBulkBodyFilterStatusEnum].
  static const values = <DeskPaperBulkBodyFilterStatusEnum>[
    hidden,
    published,
  ];

  static DeskPaperBulkBodyFilterStatusEnum? fromJson(dynamic value) => DeskPaperBulkBodyFilterStatusEnumTypeTransformer().decode(value);

  static List<DeskPaperBulkBodyFilterStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperBulkBodyFilterStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperBulkBodyFilterStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperBulkBodyFilterStatusEnum] to String,
/// and [decode] dynamic data back to [DeskPaperBulkBodyFilterStatusEnum].
class DeskPaperBulkBodyFilterStatusEnumTypeTransformer {
  factory DeskPaperBulkBodyFilterStatusEnumTypeTransformer() => _instance ??= const DeskPaperBulkBodyFilterStatusEnumTypeTransformer._();

  const DeskPaperBulkBodyFilterStatusEnumTypeTransformer._();

  String encode(DeskPaperBulkBodyFilterStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperBulkBodyFilterStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperBulkBodyFilterStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'hidden': return DeskPaperBulkBodyFilterStatusEnum.hidden;
        case r'published': return DeskPaperBulkBodyFilterStatusEnum.published;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperBulkBodyFilterStatusEnumTypeTransformer] instance.
  static DeskPaperBulkBodyFilterStatusEnumTypeTransformer? _instance;
}



class DeskPaperBulkBodyFilterKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperBulkBodyFilterKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const questionPaper = DeskPaperBulkBodyFilterKindEnum._(r'question_paper');
  static const answerKey = DeskPaperBulkBodyFilterKindEnum._(r'answer_key');
  static const finalKey = DeskPaperBulkBodyFilterKindEnum._(r'final_key');

  /// List of all possible values in this [enum][DeskPaperBulkBodyFilterKindEnum].
  static const values = <DeskPaperBulkBodyFilterKindEnum>[
    questionPaper,
    answerKey,
    finalKey,
  ];

  static DeskPaperBulkBodyFilterKindEnum? fromJson(dynamic value) => DeskPaperBulkBodyFilterKindEnumTypeTransformer().decode(value);

  static List<DeskPaperBulkBodyFilterKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperBulkBodyFilterKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperBulkBodyFilterKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperBulkBodyFilterKindEnum] to String,
/// and [decode] dynamic data back to [DeskPaperBulkBodyFilterKindEnum].
class DeskPaperBulkBodyFilterKindEnumTypeTransformer {
  factory DeskPaperBulkBodyFilterKindEnumTypeTransformer() => _instance ??= const DeskPaperBulkBodyFilterKindEnumTypeTransformer._();

  const DeskPaperBulkBodyFilterKindEnumTypeTransformer._();

  String encode(DeskPaperBulkBodyFilterKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperBulkBodyFilterKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperBulkBodyFilterKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'question_paper': return DeskPaperBulkBodyFilterKindEnum.questionPaper;
        case r'answer_key': return DeskPaperBulkBodyFilterKindEnum.answerKey;
        case r'final_key': return DeskPaperBulkBodyFilterKindEnum.finalKey;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperBulkBodyFilterKindEnumTypeTransformer] instance.
  static DeskPaperBulkBodyFilterKindEnumTypeTransformer? _instance;
}


