//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ReportStatus {
  /// Instantiate a new enum with the provided [value].
  const ReportStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const received = ReportStatus._(r'received');
  static const triaged = ReportStatus._(r'triaged');
  static const fixed = ReportStatus._(r'fixed');
  static const rejected = ReportStatus._(r'rejected');

  /// List of all possible values in this [enum][ReportStatus].
  static const values = <ReportStatus>[
    received,
    triaged,
    fixed,
    rejected,
  ];

  static ReportStatus? fromJson(dynamic value) => ReportStatusTypeTransformer().decode(value);

  static List<ReportStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReportStatus] to String,
/// and [decode] dynamic data back to [ReportStatus].
class ReportStatusTypeTransformer {
  factory ReportStatusTypeTransformer() => _instance ??= const ReportStatusTypeTransformer._();

  const ReportStatusTypeTransformer._();

  String encode(ReportStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a ReportStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReportStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'received': return ReportStatus.received;
        case r'triaged': return ReportStatus.triaged;
        case r'fixed': return ReportStatus.fixed;
        case r'rejected': return ReportStatus.rejected;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ReportStatusTypeTransformer] instance.
  static ReportStatusTypeTransformer? _instance;
}

