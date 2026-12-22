//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailActivityTimelineInner {
  /// Returns a new [DeskUserDetailActivityTimelineInner] instance.
  DeskUserDetailActivityTimelineInner({
    required this.at,
    required this.kind,
    required this.label,
  });

  DateTime at;

  DeskUserDetailActivityTimelineInnerKindEnum kind;

  String label;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailActivityTimelineInner &&
    other.at == at &&
    other.kind == kind &&
    other.label == label;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (at.hashCode) +
    (kind.hashCode) +
    (label.hashCode);

  @override
  String toString() => 'DeskUserDetailActivityTimelineInner[at=$at, kind=$kind, label=$label]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'at'] = this.at.toUtc().toIso8601String();
      json[r'kind'] = this.kind;
      json[r'label'] = this.label;
    return json;
  }

  /// Returns a new [DeskUserDetailActivityTimelineInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailActivityTimelineInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailActivityTimelineInner[$key]" is missing from JSON.');
        });
        assert(json[r'at'] != null, 'Required key "DeskUserDetailActivityTimelineInner[at]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DeskUserDetailActivityTimelineInner[kind]" has a null value in JSON.');
        assert(json[r'label'] != null, 'Required key "DeskUserDetailActivityTimelineInner[label]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailActivityTimelineInner(
        at: mapDateTime(json, r'at', r'')!,
        kind: DeskUserDetailActivityTimelineInnerKindEnum.fromJson(json[r'kind'])!,
        label: mapValueOfType<String>(json, r'label')!,
      );
    }
    return null;
  }

  static List<DeskUserDetailActivityTimelineInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailActivityTimelineInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailActivityTimelineInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailActivityTimelineInner> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailActivityTimelineInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailActivityTimelineInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailActivityTimelineInner-objects as value to a dart map
  static Map<String, List<DeskUserDetailActivityTimelineInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailActivityTimelineInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailActivityTimelineInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'at',
    'kind',
    'label',
  };
}


class DeskUserDetailActivityTimelineInnerKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskUserDetailActivityTimelineInnerKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const lessonDone = DeskUserDetailActivityTimelineInnerKindEnum._(r'lesson_done');
  static const litPass = DeskUserDetailActivityTimelineInnerKindEnum._(r'lit_pass');
  static const litFail = DeskUserDetailActivityTimelineInnerKindEnum._(r'lit_fail');
  static const recallPass = DeskUserDetailActivityTimelineInnerKindEnum._(r'recall_pass');
  static const recallFail = DeskUserDetailActivityTimelineInnerKindEnum._(r'recall_fail');
  static const relight = DeskUserDetailActivityTimelineInnerKindEnum._(r'relight');
  static const gold = DeskUserDetailActivityTimelineInnerKindEnum._(r'gold');
  static const practice = DeskUserDetailActivityTimelineInnerKindEnum._(r'practice');
  static const mock = DeskUserDetailActivityTimelineInnerKindEnum._(r'mock');
  static const post = DeskUserDetailActivityTimelineInnerKindEnum._(r'post');
  static const squadJoin = DeskUserDetailActivityTimelineInnerKindEnum._(r'squad_join');
  static const purchase = DeskUserDetailActivityTimelineInnerKindEnum._(r'purchase');
  static const signIn = DeskUserDetailActivityTimelineInnerKindEnum._(r'sign_in');

  /// List of all possible values in this [enum][DeskUserDetailActivityTimelineInnerKindEnum].
  static const values = <DeskUserDetailActivityTimelineInnerKindEnum>[
    lessonDone,
    litPass,
    litFail,
    recallPass,
    recallFail,
    relight,
    gold,
    practice,
    mock,
    post,
    squadJoin,
    purchase,
    signIn,
  ];

  static DeskUserDetailActivityTimelineInnerKindEnum? fromJson(dynamic value) => DeskUserDetailActivityTimelineInnerKindEnumTypeTransformer().decode(value);

  static List<DeskUserDetailActivityTimelineInnerKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailActivityTimelineInnerKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailActivityTimelineInnerKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskUserDetailActivityTimelineInnerKindEnum] to String,
/// and [decode] dynamic data back to [DeskUserDetailActivityTimelineInnerKindEnum].
class DeskUserDetailActivityTimelineInnerKindEnumTypeTransformer {
  factory DeskUserDetailActivityTimelineInnerKindEnumTypeTransformer() => _instance ??= const DeskUserDetailActivityTimelineInnerKindEnumTypeTransformer._();

  const DeskUserDetailActivityTimelineInnerKindEnumTypeTransformer._();

  String encode(DeskUserDetailActivityTimelineInnerKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskUserDetailActivityTimelineInnerKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskUserDetailActivityTimelineInnerKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'lesson_done': return DeskUserDetailActivityTimelineInnerKindEnum.lessonDone;
        case r'lit_pass': return DeskUserDetailActivityTimelineInnerKindEnum.litPass;
        case r'lit_fail': return DeskUserDetailActivityTimelineInnerKindEnum.litFail;
        case r'recall_pass': return DeskUserDetailActivityTimelineInnerKindEnum.recallPass;
        case r'recall_fail': return DeskUserDetailActivityTimelineInnerKindEnum.recallFail;
        case r'relight': return DeskUserDetailActivityTimelineInnerKindEnum.relight;
        case r'gold': return DeskUserDetailActivityTimelineInnerKindEnum.gold;
        case r'practice': return DeskUserDetailActivityTimelineInnerKindEnum.practice;
        case r'mock': return DeskUserDetailActivityTimelineInnerKindEnum.mock;
        case r'post': return DeskUserDetailActivityTimelineInnerKindEnum.post;
        case r'squad_join': return DeskUserDetailActivityTimelineInnerKindEnum.squadJoin;
        case r'purchase': return DeskUserDetailActivityTimelineInnerKindEnum.purchase;
        case r'sign_in': return DeskUserDetailActivityTimelineInnerKindEnum.signIn;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskUserDetailActivityTimelineInnerKindEnumTypeTransformer] instance.
  static DeskUserDetailActivityTimelineInnerKindEnumTypeTransformer? _instance;
}


