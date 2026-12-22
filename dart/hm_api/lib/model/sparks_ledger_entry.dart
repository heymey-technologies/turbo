//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SparksLedgerEntry {
  /// Returns a new [SparksLedgerEntry] instance.
  SparksLedgerEntry({
    required this.id,
    required this.delta,
    required this.source_,
    required this.reference,
    required this.at,
  });

  String id;

  int delta;

  SparksLedgerEntrySource_Enum source_;

  String reference;

  DateTime at;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SparksLedgerEntry &&
    other.id == id &&
    other.delta == delta &&
    other.source_ == source_ &&
    other.reference == reference &&
    other.at == at;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (delta.hashCode) +
    (source_.hashCode) +
    (reference.hashCode) +
    (at.hashCode);

  @override
  String toString() => 'SparksLedgerEntry[id=$id, delta=$delta, source_=$source_, reference=$reference, at=$at]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'delta'] = this.delta;
      json[r'source'] = this.source_;
      json[r'reference'] = this.reference;
      json[r'at'] = this.at.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [SparksLedgerEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SparksLedgerEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SparksLedgerEntry[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "SparksLedgerEntry[id]" has a null value in JSON.');
        assert(json[r'delta'] != null, 'Required key "SparksLedgerEntry[delta]" has a null value in JSON.');
        assert(json[r'source'] != null, 'Required key "SparksLedgerEntry[source]" has a null value in JSON.');
        assert(json[r'reference'] != null, 'Required key "SparksLedgerEntry[reference]" has a null value in JSON.');
        assert(json[r'at'] != null, 'Required key "SparksLedgerEntry[at]" has a null value in JSON.');
        return true;
      }());

      return SparksLedgerEntry(
        id: mapValueOfType<String>(json, r'id')!,
        delta: mapValueOfType<int>(json, r'delta')!,
        source_: SparksLedgerEntrySource_Enum.fromJson(json[r'source'])!,
        reference: mapValueOfType<String>(json, r'reference')!,
        at: mapDateTime(json, r'at', r'')!,
      );
    }
    return null;
  }

  static List<SparksLedgerEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SparksLedgerEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SparksLedgerEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SparksLedgerEntry> mapFromJson(dynamic json) {
    final map = <String, SparksLedgerEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SparksLedgerEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SparksLedgerEntry-objects as value to a dart map
  static Map<String, List<SparksLedgerEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SparksLedgerEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SparksLedgerEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'delta',
    'source',
    'reference',
    'at',
  };
}


class SparksLedgerEntrySource_Enum {
  /// Instantiate a new enum with the provided [value].
  const SparksLedgerEntrySource_Enum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const purchase = SparksLedgerEntrySource_Enum._(r'purchase');
  static const milestone = SparksLedgerEntrySource_Enum._(r'milestone');
  static const spend = SparksLedgerEntrySource_Enum._(r'spend');
  static const reversal = SparksLedgerEntrySource_Enum._(r'reversal');

  /// List of all possible values in this [enum][SparksLedgerEntrySource_Enum].
  static const values = <SparksLedgerEntrySource_Enum>[
    purchase,
    milestone,
    spend,
    reversal,
  ];

  static SparksLedgerEntrySource_Enum? fromJson(dynamic value) => SparksLedgerEntrySource_EnumTypeTransformer().decode(value);

  static List<SparksLedgerEntrySource_Enum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SparksLedgerEntrySource_Enum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SparksLedgerEntrySource_Enum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SparksLedgerEntrySource_Enum] to String,
/// and [decode] dynamic data back to [SparksLedgerEntrySource_Enum].
class SparksLedgerEntrySource_EnumTypeTransformer {
  factory SparksLedgerEntrySource_EnumTypeTransformer() => _instance ??= const SparksLedgerEntrySource_EnumTypeTransformer._();

  const SparksLedgerEntrySource_EnumTypeTransformer._();

  String encode(SparksLedgerEntrySource_Enum data) => data.value;

  /// Decodes a [dynamic value][data] to a SparksLedgerEntrySource_Enum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SparksLedgerEntrySource_Enum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'purchase': return SparksLedgerEntrySource_Enum.purchase;
        case r'milestone': return SparksLedgerEntrySource_Enum.milestone;
        case r'spend': return SparksLedgerEntrySource_Enum.spend;
        case r'reversal': return SparksLedgerEntrySource_Enum.reversal;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SparksLedgerEntrySource_EnumTypeTransformer] instance.
  static SparksLedgerEntrySource_EnumTypeTransformer? _instance;
}


