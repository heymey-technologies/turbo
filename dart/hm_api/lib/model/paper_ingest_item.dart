//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperIngestItem {
  /// Returns a new [PaperIngestItem] instance.
  PaperIngestItem({
    required this.examCode,
    required this.title,
    required this.year,
    required this.kind,
    required this.language,
    required this.sourceUrl,
    required this.sourcePage,
    required this.fileUrl,
    required this.bytes,
    required this.sha256,
  });

  String examCode;

  String title;

  /// Minimum value: 1990
  /// Maximum value: 2100
  int? year;

  PaperIngestItemKindEnum kind;

  PaperIngestItemLanguageEnum? language;

  String sourceUrl;

  String sourcePage;

  String fileUrl;

  /// Minimum value: 1
  /// Maximum value: 200000000
  int bytes;

  String sha256;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperIngestItem &&
    other.examCode == examCode &&
    other.title == title &&
    other.year == year &&
    other.kind == kind &&
    other.language == language &&
    other.sourceUrl == sourceUrl &&
    other.sourcePage == sourcePage &&
    other.fileUrl == fileUrl &&
    other.bytes == bytes &&
    other.sha256 == sha256;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (title.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (kind.hashCode) +
    (language == null ? 0 : language!.hashCode) +
    (sourceUrl.hashCode) +
    (sourcePage.hashCode) +
    (fileUrl.hashCode) +
    (bytes.hashCode) +
    (sha256.hashCode);

  @override
  String toString() => 'PaperIngestItem[examCode=$examCode, title=$title, year=$year, kind=$kind, language=$language, sourceUrl=$sourceUrl, sourcePage=$sourcePage, fileUrl=$fileUrl, bytes=$bytes, sha256=$sha256]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'title'] = this.title;
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
      json[r'kind'] = this.kind;
    if (this.language != null) {
      json[r'language'] = this.language;
    } else {
      json[r'language'] = null;
    }
      json[r'sourceUrl'] = this.sourceUrl;
      json[r'sourcePage'] = this.sourcePage;
      json[r'fileUrl'] = this.fileUrl;
      json[r'bytes'] = this.bytes;
      json[r'sha256'] = this.sha256;
    return json;
  }

  /// Returns a new [PaperIngestItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperIngestItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperIngestItem[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "PaperIngestItem[examCode]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "PaperIngestItem[title]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "PaperIngestItem[kind]" has a null value in JSON.');
        assert(json[r'sourceUrl'] != null, 'Required key "PaperIngestItem[sourceUrl]" has a null value in JSON.');
        assert(json[r'sourcePage'] != null, 'Required key "PaperIngestItem[sourcePage]" has a null value in JSON.');
        assert(json[r'fileUrl'] != null, 'Required key "PaperIngestItem[fileUrl]" has a null value in JSON.');
        assert(json[r'bytes'] != null, 'Required key "PaperIngestItem[bytes]" has a null value in JSON.');
        assert(json[r'sha256'] != null, 'Required key "PaperIngestItem[sha256]" has a null value in JSON.');
        return true;
      }());

      return PaperIngestItem(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        title: mapValueOfType<String>(json, r'title')!,
        year: mapValueOfType<int>(json, r'year'),
        kind: PaperIngestItemKindEnum.fromJson(json[r'kind'])!,
        language: PaperIngestItemLanguageEnum.fromJson(json[r'language']),
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl')!,
        sourcePage: mapValueOfType<String>(json, r'sourcePage')!,
        fileUrl: mapValueOfType<String>(json, r'fileUrl')!,
        bytes: mapValueOfType<int>(json, r'bytes')!,
        sha256: mapValueOfType<String>(json, r'sha256')!,
      );
    }
    return null;
  }

  static List<PaperIngestItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperIngestItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperIngestItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperIngestItem> mapFromJson(dynamic json) {
    final map = <String, PaperIngestItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperIngestItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperIngestItem-objects as value to a dart map
  static Map<String, List<PaperIngestItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperIngestItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperIngestItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'title',
    'year',
    'kind',
    'language',
    'sourceUrl',
    'sourcePage',
    'fileUrl',
    'bytes',
    'sha256',
  };
}


class PaperIngestItemKindEnum {
  /// Instantiate a new enum with the provided [value].
  const PaperIngestItemKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const questionPaper = PaperIngestItemKindEnum._(r'question_paper');
  static const answerKey = PaperIngestItemKindEnum._(r'answer_key');
  static const finalKey = PaperIngestItemKindEnum._(r'final_key');

  /// List of all possible values in this [enum][PaperIngestItemKindEnum].
  static const values = <PaperIngestItemKindEnum>[
    questionPaper,
    answerKey,
    finalKey,
  ];

  static PaperIngestItemKindEnum? fromJson(dynamic value) => PaperIngestItemKindEnumTypeTransformer().decode(value);

  static List<PaperIngestItemKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperIngestItemKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperIngestItemKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperIngestItemKindEnum] to String,
/// and [decode] dynamic data back to [PaperIngestItemKindEnum].
class PaperIngestItemKindEnumTypeTransformer {
  factory PaperIngestItemKindEnumTypeTransformer() => _instance ??= const PaperIngestItemKindEnumTypeTransformer._();

  const PaperIngestItemKindEnumTypeTransformer._();

  String encode(PaperIngestItemKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperIngestItemKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperIngestItemKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'question_paper': return PaperIngestItemKindEnum.questionPaper;
        case r'answer_key': return PaperIngestItemKindEnum.answerKey;
        case r'final_key': return PaperIngestItemKindEnum.finalKey;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperIngestItemKindEnumTypeTransformer] instance.
  static PaperIngestItemKindEnumTypeTransformer? _instance;
}



class PaperIngestItemLanguageEnum {
  /// Instantiate a new enum with the provided [value].
  const PaperIngestItemLanguageEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const en = PaperIngestItemLanguageEnum._(r'en');
  static const ta = PaperIngestItemLanguageEnum._(r'ta');
  static const both = PaperIngestItemLanguageEnum._(r'both');

  /// List of all possible values in this [enum][PaperIngestItemLanguageEnum].
  static const values = <PaperIngestItemLanguageEnum>[
    en,
    ta,
    both,
  ];

  static PaperIngestItemLanguageEnum? fromJson(dynamic value) => PaperIngestItemLanguageEnumTypeTransformer().decode(value);

  static List<PaperIngestItemLanguageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperIngestItemLanguageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperIngestItemLanguageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperIngestItemLanguageEnum] to String,
/// and [decode] dynamic data back to [PaperIngestItemLanguageEnum].
class PaperIngestItemLanguageEnumTypeTransformer {
  factory PaperIngestItemLanguageEnumTypeTransformer() => _instance ??= const PaperIngestItemLanguageEnumTypeTransformer._();

  const PaperIngestItemLanguageEnumTypeTransformer._();

  String encode(PaperIngestItemLanguageEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperIngestItemLanguageEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperIngestItemLanguageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'en': return PaperIngestItemLanguageEnum.en;
        case r'ta': return PaperIngestItemLanguageEnum.ta;
        case r'both': return PaperIngestItemLanguageEnum.both;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperIngestItemLanguageEnumTypeTransformer] instance.
  static PaperIngestItemLanguageEnumTypeTransformer? _instance;
}


