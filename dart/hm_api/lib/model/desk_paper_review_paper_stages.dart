//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperReviewPaperStages {
  /// Returns a new [DeskPaperReviewPaperStages] instance.
  DeskPaperReviewPaperStages({
    required this.crawl,
    required this.ocr,
    required this.parse,
  });

  DeskPaperReviewPaperStagesCrawlEnum crawl;

  DeskPaperReviewPaperStagesOcrEnum ocr;

  DeskPaperReviewPaperStagesParseEnum parse;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperReviewPaperStages &&
    other.crawl == crawl &&
    other.ocr == ocr &&
    other.parse == parse;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (crawl.hashCode) +
    (ocr.hashCode) +
    (parse.hashCode);

  @override
  String toString() => 'DeskPaperReviewPaperStages[crawl=$crawl, ocr=$ocr, parse=$parse]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'crawl'] = this.crawl;
      json[r'ocr'] = this.ocr;
      json[r'parse'] = this.parse;
    return json;
  }

  /// Returns a new [DeskPaperReviewPaperStages] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperReviewPaperStages? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperReviewPaperStages[$key]" is missing from JSON.');
        });
        assert(json[r'crawl'] != null, 'Required key "DeskPaperReviewPaperStages[crawl]" has a null value in JSON.');
        assert(json[r'ocr'] != null, 'Required key "DeskPaperReviewPaperStages[ocr]" has a null value in JSON.');
        assert(json[r'parse'] != null, 'Required key "DeskPaperReviewPaperStages[parse]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperReviewPaperStages(
        crawl: DeskPaperReviewPaperStagesCrawlEnum.fromJson(json[r'crawl'])!,
        ocr: DeskPaperReviewPaperStagesOcrEnum.fromJson(json[r'ocr'])!,
        parse: DeskPaperReviewPaperStagesParseEnum.fromJson(json[r'parse'])!,
      );
    }
    return null;
  }

  static List<DeskPaperReviewPaperStages> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReviewPaperStages>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReviewPaperStages.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperReviewPaperStages> mapFromJson(dynamic json) {
    final map = <String, DeskPaperReviewPaperStages>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperReviewPaperStages.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperReviewPaperStages-objects as value to a dart map
  static Map<String, List<DeskPaperReviewPaperStages>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperReviewPaperStages>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperReviewPaperStages.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'crawl',
    'ocr',
    'parse',
  };
}


class DeskPaperReviewPaperStagesCrawlEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperReviewPaperStagesCrawlEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const done = DeskPaperReviewPaperStagesCrawlEnum._(r'done');
  static const pending = DeskPaperReviewPaperStagesCrawlEnum._(r'pending');
  static const skipped = DeskPaperReviewPaperStagesCrawlEnum._(r'skipped');
  static const failed = DeskPaperReviewPaperStagesCrawlEnum._(r'failed');

  /// List of all possible values in this [enum][DeskPaperReviewPaperStagesCrawlEnum].
  static const values = <DeskPaperReviewPaperStagesCrawlEnum>[
    done,
    pending,
    skipped,
    failed,
  ];

  static DeskPaperReviewPaperStagesCrawlEnum? fromJson(dynamic value) => DeskPaperReviewPaperStagesCrawlEnumTypeTransformer().decode(value);

  static List<DeskPaperReviewPaperStagesCrawlEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReviewPaperStagesCrawlEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReviewPaperStagesCrawlEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperReviewPaperStagesCrawlEnum] to String,
/// and [decode] dynamic data back to [DeskPaperReviewPaperStagesCrawlEnum].
class DeskPaperReviewPaperStagesCrawlEnumTypeTransformer {
  factory DeskPaperReviewPaperStagesCrawlEnumTypeTransformer() => _instance ??= const DeskPaperReviewPaperStagesCrawlEnumTypeTransformer._();

  const DeskPaperReviewPaperStagesCrawlEnumTypeTransformer._();

  String encode(DeskPaperReviewPaperStagesCrawlEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperReviewPaperStagesCrawlEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperReviewPaperStagesCrawlEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'done': return DeskPaperReviewPaperStagesCrawlEnum.done;
        case r'pending': return DeskPaperReviewPaperStagesCrawlEnum.pending;
        case r'skipped': return DeskPaperReviewPaperStagesCrawlEnum.skipped;
        case r'failed': return DeskPaperReviewPaperStagesCrawlEnum.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperReviewPaperStagesCrawlEnumTypeTransformer] instance.
  static DeskPaperReviewPaperStagesCrawlEnumTypeTransformer? _instance;
}



class DeskPaperReviewPaperStagesOcrEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperReviewPaperStagesOcrEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const done = DeskPaperReviewPaperStagesOcrEnum._(r'done');
  static const pending = DeskPaperReviewPaperStagesOcrEnum._(r'pending');
  static const skipped = DeskPaperReviewPaperStagesOcrEnum._(r'skipped');
  static const failed = DeskPaperReviewPaperStagesOcrEnum._(r'failed');

  /// List of all possible values in this [enum][DeskPaperReviewPaperStagesOcrEnum].
  static const values = <DeskPaperReviewPaperStagesOcrEnum>[
    done,
    pending,
    skipped,
    failed,
  ];

  static DeskPaperReviewPaperStagesOcrEnum? fromJson(dynamic value) => DeskPaperReviewPaperStagesOcrEnumTypeTransformer().decode(value);

  static List<DeskPaperReviewPaperStagesOcrEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReviewPaperStagesOcrEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReviewPaperStagesOcrEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperReviewPaperStagesOcrEnum] to String,
/// and [decode] dynamic data back to [DeskPaperReviewPaperStagesOcrEnum].
class DeskPaperReviewPaperStagesOcrEnumTypeTransformer {
  factory DeskPaperReviewPaperStagesOcrEnumTypeTransformer() => _instance ??= const DeskPaperReviewPaperStagesOcrEnumTypeTransformer._();

  const DeskPaperReviewPaperStagesOcrEnumTypeTransformer._();

  String encode(DeskPaperReviewPaperStagesOcrEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperReviewPaperStagesOcrEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperReviewPaperStagesOcrEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'done': return DeskPaperReviewPaperStagesOcrEnum.done;
        case r'pending': return DeskPaperReviewPaperStagesOcrEnum.pending;
        case r'skipped': return DeskPaperReviewPaperStagesOcrEnum.skipped;
        case r'failed': return DeskPaperReviewPaperStagesOcrEnum.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperReviewPaperStagesOcrEnumTypeTransformer] instance.
  static DeskPaperReviewPaperStagesOcrEnumTypeTransformer? _instance;
}



class DeskPaperReviewPaperStagesParseEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperReviewPaperStagesParseEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const done = DeskPaperReviewPaperStagesParseEnum._(r'done');
  static const pending = DeskPaperReviewPaperStagesParseEnum._(r'pending');
  static const skipped = DeskPaperReviewPaperStagesParseEnum._(r'skipped');
  static const failed = DeskPaperReviewPaperStagesParseEnum._(r'failed');

  /// List of all possible values in this [enum][DeskPaperReviewPaperStagesParseEnum].
  static const values = <DeskPaperReviewPaperStagesParseEnum>[
    done,
    pending,
    skipped,
    failed,
  ];

  static DeskPaperReviewPaperStagesParseEnum? fromJson(dynamic value) => DeskPaperReviewPaperStagesParseEnumTypeTransformer().decode(value);

  static List<DeskPaperReviewPaperStagesParseEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReviewPaperStagesParseEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReviewPaperStagesParseEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperReviewPaperStagesParseEnum] to String,
/// and [decode] dynamic data back to [DeskPaperReviewPaperStagesParseEnum].
class DeskPaperReviewPaperStagesParseEnumTypeTransformer {
  factory DeskPaperReviewPaperStagesParseEnumTypeTransformer() => _instance ??= const DeskPaperReviewPaperStagesParseEnumTypeTransformer._();

  const DeskPaperReviewPaperStagesParseEnumTypeTransformer._();

  String encode(DeskPaperReviewPaperStagesParseEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperReviewPaperStagesParseEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperReviewPaperStagesParseEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'done': return DeskPaperReviewPaperStagesParseEnum.done;
        case r'pending': return DeskPaperReviewPaperStagesParseEnum.pending;
        case r'skipped': return DeskPaperReviewPaperStagesParseEnum.skipped;
        case r'failed': return DeskPaperReviewPaperStagesParseEnum.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperReviewPaperStagesParseEnumTypeTransformer] instance.
  static DeskPaperReviewPaperStagesParseEnumTypeTransformer? _instance;
}


