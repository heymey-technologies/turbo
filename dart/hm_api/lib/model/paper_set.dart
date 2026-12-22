//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperSet {
  /// Returns a new [PaperSet] instance.
  PaperSet({
    required this.examCode,
    required this.stage,
    required this.year,
    this.years = const [],
    required this.mock,
    this.papers = const [],
  });

  String examCode;

  PaperSetStageEnum stage;

  int? year;

  List<int> years;

  /// Always false: descriptive papers are read-only, never a phone mock.
  bool mock;

  List<PaperSetPaper> papers;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperSet &&
    other.examCode == examCode &&
    other.stage == stage &&
    other.year == year &&
    _deepEquality.equals(other.years, years) &&
    other.mock == mock &&
    _deepEquality.equals(other.papers, papers);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (stage.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (years.hashCode) +
    (mock.hashCode) +
    (papers.hashCode);

  @override
  String toString() => 'PaperSet[examCode=$examCode, stage=$stage, year=$year, years=$years, mock=$mock, papers=$papers]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'stage'] = this.stage;
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
      json[r'years'] = this.years;
      json[r'mock'] = this.mock;
      json[r'papers'] = this.papers;
    return json;
  }

  /// Returns a new [PaperSet] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperSet? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperSet[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "PaperSet[examCode]" has a null value in JSON.');
        assert(json[r'stage'] != null, 'Required key "PaperSet[stage]" has a null value in JSON.');
        assert(json[r'years'] != null, 'Required key "PaperSet[years]" has a null value in JSON.');
        assert(json[r'mock'] != null, 'Required key "PaperSet[mock]" has a null value in JSON.');
        assert(json[r'papers'] != null, 'Required key "PaperSet[papers]" has a null value in JSON.');
        return true;
      }());

      return PaperSet(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        stage: PaperSetStageEnum.fromJson(json[r'stage'])!,
        year: mapValueOfType<int>(json, r'year'),
        years: json[r'years'] is Iterable
            ? (json[r'years'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        mock: mapValueOfType<bool>(json, r'mock')!,
        papers: PaperSetPaper.listFromJson(json[r'papers']),
      );
    }
    return null;
  }

  static List<PaperSet> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperSet>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperSet.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperSet> mapFromJson(dynamic json) {
    final map = <String, PaperSet>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperSet.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperSet-objects as value to a dart map
  static Map<String, List<PaperSet>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperSet>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperSet.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'stage',
    'year',
    'years',
    'mock',
    'papers',
  };
}


class PaperSetStageEnum {
  /// Instantiate a new enum with the provided [value].
  const PaperSetStageEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const mains = PaperSetStageEnum._(r'mains');

  /// List of all possible values in this [enum][PaperSetStageEnum].
  static const values = <PaperSetStageEnum>[
    mains,
  ];

  static PaperSetStageEnum? fromJson(dynamic value) => PaperSetStageEnumTypeTransformer().decode(value);

  static List<PaperSetStageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperSetStageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperSetStageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperSetStageEnum] to String,
/// and [decode] dynamic data back to [PaperSetStageEnum].
class PaperSetStageEnumTypeTransformer {
  factory PaperSetStageEnumTypeTransformer() => _instance ??= const PaperSetStageEnumTypeTransformer._();

  const PaperSetStageEnumTypeTransformer._();

  String encode(PaperSetStageEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperSetStageEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperSetStageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'mains': return PaperSetStageEnum.mains;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperSetStageEnumTypeTransformer] instance.
  static PaperSetStageEnumTypeTransformer? _instance;
}


