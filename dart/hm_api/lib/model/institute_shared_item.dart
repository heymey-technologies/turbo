//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstituteSharedItem {
  /// Returns a new [InstituteSharedItem] instance.
  InstituteSharedItem({
    required this.key,
    required this.label,
  });

  InstituteSharedItemKeyEnum key;

  String label;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstituteSharedItem &&
    other.key == key &&
    other.label == label;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (label.hashCode);

  @override
  String toString() => 'InstituteSharedItem[key=$key, label=$label]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'label'] = this.label;
    return json;
  }

  /// Returns a new [InstituteSharedItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstituteSharedItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstituteSharedItem[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "InstituteSharedItem[key]" has a null value in JSON.');
        assert(json[r'label'] != null, 'Required key "InstituteSharedItem[label]" has a null value in JSON.');
        return true;
      }());

      return InstituteSharedItem(
        key: InstituteSharedItemKeyEnum.fromJson(json[r'key'])!,
        label: mapValueOfType<String>(json, r'label')!,
      );
    }
    return null;
  }

  static List<InstituteSharedItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstituteSharedItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstituteSharedItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstituteSharedItem> mapFromJson(dynamic json) {
    final map = <String, InstituteSharedItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstituteSharedItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstituteSharedItem-objects as value to a dart map
  static Map<String, List<InstituteSharedItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstituteSharedItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstituteSharedItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'label',
  };
}


class InstituteSharedItemKeyEnum {
  /// Instantiate a new enum with the provided [value].
  const InstituteSharedItemKeyEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const studyHours = InstituteSharedItemKeyEnum._(r'study_hours');
  static const lampsLit = InstituteSharedItemKeyEnum._(r'lamps_lit');
  static const mockScores = InstituteSharedItemKeyEnum._(r'mock_scores');
  static const displayName = InstituteSharedItemKeyEnum._(r'display_name');

  /// List of all possible values in this [enum][InstituteSharedItemKeyEnum].
  static const values = <InstituteSharedItemKeyEnum>[
    studyHours,
    lampsLit,
    mockScores,
    displayName,
  ];

  static InstituteSharedItemKeyEnum? fromJson(dynamic value) => InstituteSharedItemKeyEnumTypeTransformer().decode(value);

  static List<InstituteSharedItemKeyEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstituteSharedItemKeyEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstituteSharedItemKeyEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InstituteSharedItemKeyEnum] to String,
/// and [decode] dynamic data back to [InstituteSharedItemKeyEnum].
class InstituteSharedItemKeyEnumTypeTransformer {
  factory InstituteSharedItemKeyEnumTypeTransformer() => _instance ??= const InstituteSharedItemKeyEnumTypeTransformer._();

  const InstituteSharedItemKeyEnumTypeTransformer._();

  String encode(InstituteSharedItemKeyEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a InstituteSharedItemKeyEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InstituteSharedItemKeyEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'study_hours': return InstituteSharedItemKeyEnum.studyHours;
        case r'lamps_lit': return InstituteSharedItemKeyEnum.lampsLit;
        case r'mock_scores': return InstituteSharedItemKeyEnum.mockScores;
        case r'display_name': return InstituteSharedItemKeyEnum.displayName;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InstituteSharedItemKeyEnumTypeTransformer] instance.
  static InstituteSharedItemKeyEnumTypeTransformer? _instance;
}


