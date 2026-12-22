//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperNoticeItem {
  /// Returns a new [PaperNoticeItem] instance.
  PaperNoticeItem({
    required this.kind,
    required this.examCode,
    required this.title,
    required this.sourcePage,
    required this.pdfUrl,
    this.dates = const [],
  });

  PaperNoticeItemKindEnum kind;

  String? examCode;

  String title;

  String sourcePage;

  String? pdfUrl;

  List<String> dates;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperNoticeItem &&
    other.kind == kind &&
    other.examCode == examCode &&
    other.title == title &&
    other.sourcePage == sourcePage &&
    other.pdfUrl == pdfUrl &&
    _deepEquality.equals(other.dates, dates);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (examCode == null ? 0 : examCode!.hashCode) +
    (title.hashCode) +
    (sourcePage.hashCode) +
    (pdfUrl == null ? 0 : pdfUrl!.hashCode) +
    (dates.hashCode);

  @override
  String toString() => 'PaperNoticeItem[kind=$kind, examCode=$examCode, title=$title, sourcePage=$sourcePage, pdfUrl=$pdfUrl, dates=$dates]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
    if (this.examCode != null) {
      json[r'examCode'] = this.examCode;
    } else {
      json[r'examCode'] = null;
    }
      json[r'title'] = this.title;
      json[r'sourcePage'] = this.sourcePage;
    if (this.pdfUrl != null) {
      json[r'pdfUrl'] = this.pdfUrl;
    } else {
      json[r'pdfUrl'] = null;
    }
      json[r'dates'] = this.dates;
    return json;
  }

  /// Returns a new [PaperNoticeItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperNoticeItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperNoticeItem[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "PaperNoticeItem[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "PaperNoticeItem[title]" has a null value in JSON.');
        assert(json[r'sourcePage'] != null, 'Required key "PaperNoticeItem[sourcePage]" has a null value in JSON.');
        assert(json[r'dates'] != null, 'Required key "PaperNoticeItem[dates]" has a null value in JSON.');
        return true;
      }());

      return PaperNoticeItem(
        kind: PaperNoticeItemKindEnum.fromJson(json[r'kind'])!,
        examCode: mapValueOfType<String>(json, r'examCode'),
        title: mapValueOfType<String>(json, r'title')!,
        sourcePage: mapValueOfType<String>(json, r'sourcePage')!,
        pdfUrl: mapValueOfType<String>(json, r'pdfUrl'),
        dates: json[r'dates'] is Iterable
            ? (json[r'dates'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<PaperNoticeItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperNoticeItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperNoticeItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperNoticeItem> mapFromJson(dynamic json) {
    final map = <String, PaperNoticeItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperNoticeItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperNoticeItem-objects as value to a dart map
  static Map<String, List<PaperNoticeItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperNoticeItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperNoticeItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'examCode',
    'title',
    'sourcePage',
    'pdfUrl',
    'dates',
  };
}


class PaperNoticeItemKindEnum {
  /// Instantiate a new enum with the provided [value].
  const PaperNoticeItemKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const notification = PaperNoticeItemKindEnum._(r'notification');
  static const examDate = PaperNoticeItemKindEnum._(r'exam_date');
  static const syllabus = PaperNoticeItemKindEnum._(r'syllabus');

  /// List of all possible values in this [enum][PaperNoticeItemKindEnum].
  static const values = <PaperNoticeItemKindEnum>[
    notification,
    examDate,
    syllabus,
  ];

  static PaperNoticeItemKindEnum? fromJson(dynamic value) => PaperNoticeItemKindEnumTypeTransformer().decode(value);

  static List<PaperNoticeItemKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperNoticeItemKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperNoticeItemKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperNoticeItemKindEnum] to String,
/// and [decode] dynamic data back to [PaperNoticeItemKindEnum].
class PaperNoticeItemKindEnumTypeTransformer {
  factory PaperNoticeItemKindEnumTypeTransformer() => _instance ??= const PaperNoticeItemKindEnumTypeTransformer._();

  const PaperNoticeItemKindEnumTypeTransformer._();

  String encode(PaperNoticeItemKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperNoticeItemKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperNoticeItemKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'notification': return PaperNoticeItemKindEnum.notification;
        case r'exam_date': return PaperNoticeItemKindEnum.examDate;
        case r'syllabus': return PaperNoticeItemKindEnum.syllabus;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperNoticeItemKindEnumTypeTransformer] instance.
  static PaperNoticeItemKindEnumTypeTransformer? _instance;
}


