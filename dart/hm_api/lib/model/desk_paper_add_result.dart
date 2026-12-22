//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperAddResult {
  /// Returns a new [DeskPaperAddResult] instance.
  DeskPaperAddResult({
    required this.queued,
    required this.via,
    required this.message,
  });

  bool queued;

  DeskPaperAddResultViaEnum via;

  String message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperAddResult &&
    other.queued == queued &&
    other.via == via &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (queued.hashCode) +
    (via.hashCode) +
    (message.hashCode);

  @override
  String toString() => 'DeskPaperAddResult[queued=$queued, via=$via, message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'queued'] = this.queued;
      json[r'via'] = this.via;
      json[r'message'] = this.message;
    return json;
  }

  /// Returns a new [DeskPaperAddResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperAddResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperAddResult[$key]" is missing from JSON.');
        });
        assert(json[r'queued'] != null, 'Required key "DeskPaperAddResult[queued]" has a null value in JSON.');
        assert(json[r'via'] != null, 'Required key "DeskPaperAddResult[via]" has a null value in JSON.');
        assert(json[r'message'] != null, 'Required key "DeskPaperAddResult[message]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperAddResult(
        queued: mapValueOfType<bool>(json, r'queued')!,
        via: DeskPaperAddResultViaEnum.fromJson(json[r'via'])!,
        message: mapValueOfType<String>(json, r'message')!,
      );
    }
    return null;
  }

  static List<DeskPaperAddResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperAddResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperAddResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperAddResult> mapFromJson(dynamic json) {
    final map = <String, DeskPaperAddResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperAddResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperAddResult-objects as value to a dart map
  static Map<String, List<DeskPaperAddResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperAddResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperAddResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'queued',
    'via',
    'message',
  };
}


class DeskPaperAddResultViaEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperAddResultViaEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const fetch = DeskPaperAddResultViaEnum._(r'fetch');
  static const upload = DeskPaperAddResultViaEnum._(r'upload');

  /// List of all possible values in this [enum][DeskPaperAddResultViaEnum].
  static const values = <DeskPaperAddResultViaEnum>[
    fetch,
    upload,
  ];

  static DeskPaperAddResultViaEnum? fromJson(dynamic value) => DeskPaperAddResultViaEnumTypeTransformer().decode(value);

  static List<DeskPaperAddResultViaEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperAddResultViaEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperAddResultViaEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperAddResultViaEnum] to String,
/// and [decode] dynamic data back to [DeskPaperAddResultViaEnum].
class DeskPaperAddResultViaEnumTypeTransformer {
  factory DeskPaperAddResultViaEnumTypeTransformer() => _instance ??= const DeskPaperAddResultViaEnumTypeTransformer._();

  const DeskPaperAddResultViaEnumTypeTransformer._();

  String encode(DeskPaperAddResultViaEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperAddResultViaEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperAddResultViaEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'fetch': return DeskPaperAddResultViaEnum.fetch;
        case r'upload': return DeskPaperAddResultViaEnum.upload;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperAddResultViaEnumTypeTransformer] instance.
  static DeskPaperAddResultViaEnumTypeTransformer? _instance;
}


