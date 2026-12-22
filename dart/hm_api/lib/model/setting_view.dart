//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SettingView {
  /// Returns a new [SettingView] instance.
  SettingView({
    required this.key,
    required this.kind,
    required this.description,
    required this.group,
    required this.effect,
    required this.updatedBy,
    this.value,
    this.default_,
    this.min,
    this.max,
    this.maxLength,
    required this.updatedAt,
  });

  String key;

  SettingViewKindEnum kind;

  String description;

  String group;

  String effect;

  String? updatedBy;

  Object? value;

  Object? default_;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? min;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? max;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? maxLength;

  DateTime? updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SettingView &&
    other.key == key &&
    other.kind == kind &&
    other.description == description &&
    other.group == group &&
    other.effect == effect &&
    other.updatedBy == updatedBy &&
    other.value == value &&
    other.default_ == default_ &&
    other.min == min &&
    other.max == max &&
    other.maxLength == maxLength &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (kind.hashCode) +
    (description.hashCode) +
    (group.hashCode) +
    (effect.hashCode) +
    (updatedBy == null ? 0 : updatedBy!.hashCode) +
    (value == null ? 0 : value!.hashCode) +
    (default_ == null ? 0 : default_!.hashCode) +
    (min == null ? 0 : min!.hashCode) +
    (max == null ? 0 : max!.hashCode) +
    (maxLength == null ? 0 : maxLength!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'SettingView[key=$key, kind=$kind, description=$description, group=$group, effect=$effect, updatedBy=$updatedBy, value=$value, default_=$default_, min=$min, max=$max, maxLength=$maxLength, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'kind'] = this.kind;
      json[r'description'] = this.description;
      json[r'group'] = this.group;
      json[r'effect'] = this.effect;
    if (this.updatedBy != null) {
      json[r'updatedBy'] = this.updatedBy;
    } else {
      json[r'updatedBy'] = null;
    }
    if (this.value != null) {
      json[r'value'] = this.value;
    } else {
      json[r'value'] = null;
    }
    if (this.default_ != null) {
      json[r'default'] = this.default_;
    } else {
      json[r'default'] = null;
    }
    if (this.min != null) {
      json[r'min'] = this.min;
    } else {
      json[r'min'] = null;
    }
    if (this.max != null) {
      json[r'max'] = this.max;
    } else {
      json[r'max'] = null;
    }
    if (this.maxLength != null) {
      json[r'maxLength'] = this.maxLength;
    } else {
      json[r'maxLength'] = null;
    }
    if (this.updatedAt != null) {
      json[r'updatedAt'] = this.updatedAt!.toUtc().toIso8601String();
    } else {
      json[r'updatedAt'] = null;
    }
    return json;
  }

  /// Returns a new [SettingView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SettingView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SettingView[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "SettingView[key]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "SettingView[kind]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "SettingView[description]" has a null value in JSON.');
        assert(json[r'group'] != null, 'Required key "SettingView[group]" has a null value in JSON.');
        assert(json[r'effect'] != null, 'Required key "SettingView[effect]" has a null value in JSON.');
        return true;
      }());

      return SettingView(
        key: mapValueOfType<String>(json, r'key')!,
        kind: SettingViewKindEnum.fromJson(json[r'kind'])!,
        description: mapValueOfType<String>(json, r'description')!,
        group: mapValueOfType<String>(json, r'group')!,
        effect: mapValueOfType<String>(json, r'effect')!,
        updatedBy: mapValueOfType<String>(json, r'updatedBy'),
        value: mapValueOfType<Object>(json, r'value'),
        default_: mapValueOfType<Object>(json, r'default'),
        min: mapValueOfType<int>(json, r'min'),
        max: mapValueOfType<int>(json, r'max'),
        maxLength: mapValueOfType<int>(json, r'maxLength'),
        updatedAt: mapDateTime(json, r'updatedAt', r''),
      );
    }
    return null;
  }

  static List<SettingView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SettingView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SettingView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SettingView> mapFromJson(dynamic json) {
    final map = <String, SettingView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SettingView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SettingView-objects as value to a dart map
  static Map<String, List<SettingView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SettingView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SettingView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'kind',
    'description',
    'group',
    'effect',
    'updatedBy',
    'updatedAt',
  };
}


class SettingViewKindEnum {
  /// Instantiate a new enum with the provided [value].
  const SettingViewKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const int_ = SettingViewKindEnum._(r'int');
  static const text = SettingViewKindEnum._(r'text');

  /// List of all possible values in this [enum][SettingViewKindEnum].
  static const values = <SettingViewKindEnum>[
    int_,
    text,
  ];

  static SettingViewKindEnum? fromJson(dynamic value) => SettingViewKindEnumTypeTransformer().decode(value);

  static List<SettingViewKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SettingViewKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SettingViewKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SettingViewKindEnum] to String,
/// and [decode] dynamic data back to [SettingViewKindEnum].
class SettingViewKindEnumTypeTransformer {
  factory SettingViewKindEnumTypeTransformer() => _instance ??= const SettingViewKindEnumTypeTransformer._();

  const SettingViewKindEnumTypeTransformer._();

  String encode(SettingViewKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SettingViewKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SettingViewKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'int': return SettingViewKindEnum.int_;
        case r'text': return SettingViewKindEnum.text;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SettingViewKindEnumTypeTransformer] instance.
  static SettingViewKindEnumTypeTransformer? _instance;
}


