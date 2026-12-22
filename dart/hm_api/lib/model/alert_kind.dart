//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class AlertKind {
  /// Instantiate a new enum with the provided [value].
  const AlertKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const notification = AlertKind._(r'notification');
  static const dateChange = AlertKind._(r'date_change');
  static const admitCard = AlertKind._(r'admit_card');
  static const result = AlertKind._(r'result');
  static const answerKey = AlertKind._(r'answer_key');
  static const other = AlertKind._(r'other');

  /// List of all possible values in this [enum][AlertKind].
  static const values = <AlertKind>[
    notification,
    dateChange,
    admitCard,
    result,
    answerKey,
    other,
  ];

  static AlertKind? fromJson(dynamic value) => AlertKindTypeTransformer().decode(value);

  static List<AlertKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AlertKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AlertKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AlertKind] to String,
/// and [decode] dynamic data back to [AlertKind].
class AlertKindTypeTransformer {
  factory AlertKindTypeTransformer() => _instance ??= const AlertKindTypeTransformer._();

  const AlertKindTypeTransformer._();

  String encode(AlertKind data) => data.value;

  /// Decodes a [dynamic value][data] to a AlertKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AlertKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'notification': return AlertKind.notification;
        case r'date_change': return AlertKind.dateChange;
        case r'admit_card': return AlertKind.admitCard;
        case r'result': return AlertKind.result;
        case r'answer_key': return AlertKind.answerKey;
        case r'other': return AlertKind.other;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AlertKindTypeTransformer] instance.
  static AlertKindTypeTransformer? _instance;
}

