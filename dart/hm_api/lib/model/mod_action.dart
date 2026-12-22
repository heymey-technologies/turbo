//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ModAction {
  /// Instantiate a new enum with the provided [value].
  const ModAction._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const dismiss = ModAction._(r'dismiss');
  static const hide_ = ModAction._(r'hide');
  static const warn = ModAction._(r'warn');
  static const mute24h = ModAction._(r'mute_24h');
  static const mute7d = ModAction._(r'mute_7d');
  static const removeFromSquad = ModAction._(r'remove_from_squad');
  static const suspend = ModAction._(r'suspend');

  /// List of all possible values in this [enum][ModAction].
  static const values = <ModAction>[
    dismiss,
    hide_,
    warn,
    mute24h,
    mute7d,
    removeFromSquad,
    suspend,
  ];

  static ModAction? fromJson(dynamic value) => ModActionTypeTransformer().decode(value);

  static List<ModAction> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModAction>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModAction.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ModAction] to String,
/// and [decode] dynamic data back to [ModAction].
class ModActionTypeTransformer {
  factory ModActionTypeTransformer() => _instance ??= const ModActionTypeTransformer._();

  const ModActionTypeTransformer._();

  String encode(ModAction data) => data.value;

  /// Decodes a [dynamic value][data] to a ModAction.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ModAction? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'dismiss': return ModAction.dismiss;
        case r'hide': return ModAction.hide_;
        case r'warn': return ModAction.warn;
        case r'mute_24h': return ModAction.mute24h;
        case r'mute_7d': return ModAction.mute7d;
        case r'remove_from_squad': return ModAction.removeFromSquad;
        case r'suspend': return ModAction.suspend;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ModActionTypeTransformer] instance.
  static ModActionTypeTransformer? _instance;
}

