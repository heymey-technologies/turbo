//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperQuestionIngestItemOptionsInner {
  /// Returns a new [PaperQuestionIngestItemOptionsInner] instance.
  PaperQuestionIngestItemOptionsInner({
    required this.id,
    required this.text,
  });

  PaperQuestionIngestItemOptionsInnerIdEnum id;

  String text;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperQuestionIngestItemOptionsInner &&
    other.id == id &&
    other.text == text;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (text.hashCode);

  @override
  String toString() => 'PaperQuestionIngestItemOptionsInner[id=$id, text=$text]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'text'] = this.text;
    return json;
  }

  /// Returns a new [PaperQuestionIngestItemOptionsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperQuestionIngestItemOptionsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperQuestionIngestItemOptionsInner[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "PaperQuestionIngestItemOptionsInner[id]" has a null value in JSON.');
        assert(json[r'text'] != null, 'Required key "PaperQuestionIngestItemOptionsInner[text]" has a null value in JSON.');
        return true;
      }());

      return PaperQuestionIngestItemOptionsInner(
        id: PaperQuestionIngestItemOptionsInnerIdEnum.fromJson(json[r'id'])!,
        text: mapValueOfType<String>(json, r'text')!,
      );
    }
    return null;
  }

  static List<PaperQuestionIngestItemOptionsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestionIngestItemOptionsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestionIngestItemOptionsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperQuestionIngestItemOptionsInner> mapFromJson(dynamic json) {
    final map = <String, PaperQuestionIngestItemOptionsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperQuestionIngestItemOptionsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperQuestionIngestItemOptionsInner-objects as value to a dart map
  static Map<String, List<PaperQuestionIngestItemOptionsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperQuestionIngestItemOptionsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperQuestionIngestItemOptionsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'text',
  };
}


class PaperQuestionIngestItemOptionsInnerIdEnum {
  /// Instantiate a new enum with the provided [value].
  const PaperQuestionIngestItemOptionsInnerIdEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const A = PaperQuestionIngestItemOptionsInnerIdEnum._(r'A');
  static const B = PaperQuestionIngestItemOptionsInnerIdEnum._(r'B');
  static const C = PaperQuestionIngestItemOptionsInnerIdEnum._(r'C');
  static const D = PaperQuestionIngestItemOptionsInnerIdEnum._(r'D');
  static const E = PaperQuestionIngestItemOptionsInnerIdEnum._(r'E');

  /// List of all possible values in this [enum][PaperQuestionIngestItemOptionsInnerIdEnum].
  static const values = <PaperQuestionIngestItemOptionsInnerIdEnum>[
    A,
    B,
    C,
    D,
    E,
  ];

  static PaperQuestionIngestItemOptionsInnerIdEnum? fromJson(dynamic value) => PaperQuestionIngestItemOptionsInnerIdEnumTypeTransformer().decode(value);

  static List<PaperQuestionIngestItemOptionsInnerIdEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperQuestionIngestItemOptionsInnerIdEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperQuestionIngestItemOptionsInnerIdEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PaperQuestionIngestItemOptionsInnerIdEnum] to String,
/// and [decode] dynamic data back to [PaperQuestionIngestItemOptionsInnerIdEnum].
class PaperQuestionIngestItemOptionsInnerIdEnumTypeTransformer {
  factory PaperQuestionIngestItemOptionsInnerIdEnumTypeTransformer() => _instance ??= const PaperQuestionIngestItemOptionsInnerIdEnumTypeTransformer._();

  const PaperQuestionIngestItemOptionsInnerIdEnumTypeTransformer._();

  String encode(PaperQuestionIngestItemOptionsInnerIdEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PaperQuestionIngestItemOptionsInnerIdEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PaperQuestionIngestItemOptionsInnerIdEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'A': return PaperQuestionIngestItemOptionsInnerIdEnum.A;
        case r'B': return PaperQuestionIngestItemOptionsInnerIdEnum.B;
        case r'C': return PaperQuestionIngestItemOptionsInnerIdEnum.C;
        case r'D': return PaperQuestionIngestItemOptionsInnerIdEnum.D;
        case r'E': return PaperQuestionIngestItemOptionsInnerIdEnum.E;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PaperQuestionIngestItemOptionsInnerIdEnumTypeTransformer] instance.
  static PaperQuestionIngestItemOptionsInnerIdEnumTypeTransformer? _instance;
}


