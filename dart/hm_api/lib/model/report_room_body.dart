//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReportRoomBody {
  /// Returns a new [ReportRoomBody] instance.
  ReportRoomBody({
    required this.reason,
    this.note,
  });

  ReportRoomBodyReasonEnum reason;

  String? note;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportRoomBody &&
    other.reason == reason &&
    other.note == note;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (reason.hashCode) +
    (note == null ? 0 : note!.hashCode);

  @override
  String toString() => 'ReportRoomBody[reason=$reason, note=$note]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'reason'] = this.reason;
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
    return json;
  }

  /// Returns a new [ReportRoomBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportRoomBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReportRoomBody[$key]" is missing from JSON.');
        });
        assert(json[r'reason'] != null, 'Required key "ReportRoomBody[reason]" has a null value in JSON.');
        return true;
      }());

      return ReportRoomBody(
        reason: ReportRoomBodyReasonEnum.fromJson(json[r'reason'])!,
        note: mapValueOfType<String>(json, r'note'),
      );
    }
    return null;
  }

  static List<ReportRoomBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportRoomBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportRoomBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportRoomBody> mapFromJson(dynamic json) {
    final map = <String, ReportRoomBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportRoomBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportRoomBody-objects as value to a dart map
  static Map<String, List<ReportRoomBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportRoomBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportRoomBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'reason',
  };
}


class ReportRoomBodyReasonEnum {
  /// Instantiate a new enum with the provided [value].
  const ReportRoomBodyReasonEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const harassment = ReportRoomBodyReasonEnum._(r'harassment');
  static const spam = ReportRoomBodyReasonEnum._(r'spam');
  static const hate = ReportRoomBodyReasonEnum._(r'hate');
  static const selfHarm = ReportRoomBodyReasonEnum._(r'self_harm');
  static const cheating = ReportRoomBodyReasonEnum._(r'cheating');
  static const other = ReportRoomBodyReasonEnum._(r'other');

  /// List of all possible values in this [enum][ReportRoomBodyReasonEnum].
  static const values = <ReportRoomBodyReasonEnum>[
    harassment,
    spam,
    hate,
    selfHarm,
    cheating,
    other,
  ];

  static ReportRoomBodyReasonEnum? fromJson(dynamic value) => ReportRoomBodyReasonEnumTypeTransformer().decode(value);

  static List<ReportRoomBodyReasonEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportRoomBodyReasonEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportRoomBodyReasonEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReportRoomBodyReasonEnum] to String,
/// and [decode] dynamic data back to [ReportRoomBodyReasonEnum].
class ReportRoomBodyReasonEnumTypeTransformer {
  factory ReportRoomBodyReasonEnumTypeTransformer() => _instance ??= const ReportRoomBodyReasonEnumTypeTransformer._();

  const ReportRoomBodyReasonEnumTypeTransformer._();

  String encode(ReportRoomBodyReasonEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ReportRoomBodyReasonEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReportRoomBodyReasonEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'harassment': return ReportRoomBodyReasonEnum.harassment;
        case r'spam': return ReportRoomBodyReasonEnum.spam;
        case r'hate': return ReportRoomBodyReasonEnum.hate;
        case r'self_harm': return ReportRoomBodyReasonEnum.selfHarm;
        case r'cheating': return ReportRoomBodyReasonEnum.cheating;
        case r'other': return ReportRoomBodyReasonEnum.other;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ReportRoomBodyReasonEnumTypeTransformer] instance.
  static ReportRoomBodyReasonEnumTypeTransformer? _instance;
}


