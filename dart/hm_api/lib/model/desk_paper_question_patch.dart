//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperQuestionPatch {
  /// Returns a new [DeskPaperQuestionPatch] instance.
  DeskPaperQuestionPatch({
    this.stem,
    this.options = const [],
    this.correctOptionId,
    this.imageUrls = const [],
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? stem;

  List<PaperQuestionIngestItemOptionsInner> options;

  DeskPaperQuestionPatchCorrectOptionIdEnum? correctOptionId;

  List<String> imageUrls;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperQuestionPatch &&
    other.stem == stem &&
    _deepEquality.equals(other.options, options) &&
    other.correctOptionId == correctOptionId &&
    _deepEquality.equals(other.imageUrls, imageUrls);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (stem == null ? 0 : stem!.hashCode) +
    (options.hashCode) +
    (correctOptionId == null ? 0 : correctOptionId!.hashCode) +
    (imageUrls.hashCode);

  @override
  String toString() => 'DeskPaperQuestionPatch[stem=$stem, options=$options, correctOptionId=$correctOptionId, imageUrls=$imageUrls]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.stem != null) {
      json[r'stem'] = this.stem;
    } else {
      json[r'stem'] = null;
    }
      json[r'options'] = this.options;
    if (this.correctOptionId != null) {
      json[r'correctOptionId'] = this.correctOptionId;
    } else {
      json[r'correctOptionId'] = null;
    }
      json[r'imageUrls'] = this.imageUrls;
    return json;
  }

  /// Returns a new [DeskPaperQuestionPatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperQuestionPatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperQuestionPatch[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskPaperQuestionPatch(
        stem: mapValueOfType<String>(json, r'stem'),
        options: PaperQuestionIngestItemOptionsInner.listFromJson(json[r'options']),
        correctOptionId: DeskPaperQuestionPatchCorrectOptionIdEnum.fromJson(json[r'correctOptionId']),
        imageUrls: json[r'imageUrls'] is Iterable
            ? (json[r'imageUrls'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<DeskPaperQuestionPatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperQuestionPatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperQuestionPatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperQuestionPatch> mapFromJson(dynamic json) {
    final map = <String, DeskPaperQuestionPatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperQuestionPatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperQuestionPatch-objects as value to a dart map
  static Map<String, List<DeskPaperQuestionPatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperQuestionPatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperQuestionPatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}


class DeskPaperQuestionPatchCorrectOptionIdEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperQuestionPatchCorrectOptionIdEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const A = DeskPaperQuestionPatchCorrectOptionIdEnum._(r'A');
  static const B = DeskPaperQuestionPatchCorrectOptionIdEnum._(r'B');
  static const C = DeskPaperQuestionPatchCorrectOptionIdEnum._(r'C');
  static const D = DeskPaperQuestionPatchCorrectOptionIdEnum._(r'D');
  static const E = DeskPaperQuestionPatchCorrectOptionIdEnum._(r'E');

  /// List of all possible values in this [enum][DeskPaperQuestionPatchCorrectOptionIdEnum].
  static const values = <DeskPaperQuestionPatchCorrectOptionIdEnum>[
    A,
    B,
    C,
    D,
    E,
  ];

  static DeskPaperQuestionPatchCorrectOptionIdEnum? fromJson(dynamic value) => DeskPaperQuestionPatchCorrectOptionIdEnumTypeTransformer().decode(value);

  static List<DeskPaperQuestionPatchCorrectOptionIdEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperQuestionPatchCorrectOptionIdEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperQuestionPatchCorrectOptionIdEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperQuestionPatchCorrectOptionIdEnum] to String,
/// and [decode] dynamic data back to [DeskPaperQuestionPatchCorrectOptionIdEnum].
class DeskPaperQuestionPatchCorrectOptionIdEnumTypeTransformer {
  factory DeskPaperQuestionPatchCorrectOptionIdEnumTypeTransformer() => _instance ??= const DeskPaperQuestionPatchCorrectOptionIdEnumTypeTransformer._();

  const DeskPaperQuestionPatchCorrectOptionIdEnumTypeTransformer._();

  String encode(DeskPaperQuestionPatchCorrectOptionIdEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperQuestionPatchCorrectOptionIdEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperQuestionPatchCorrectOptionIdEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'A': return DeskPaperQuestionPatchCorrectOptionIdEnum.A;
        case r'B': return DeskPaperQuestionPatchCorrectOptionIdEnum.B;
        case r'C': return DeskPaperQuestionPatchCorrectOptionIdEnum.C;
        case r'D': return DeskPaperQuestionPatchCorrectOptionIdEnum.D;
        case r'E': return DeskPaperQuestionPatchCorrectOptionIdEnum.E;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperQuestionPatchCorrectOptionIdEnumTypeTransformer] instance.
  static DeskPaperQuestionPatchCorrectOptionIdEnumTypeTransformer? _instance;
}


