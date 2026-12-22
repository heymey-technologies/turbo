//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectQuote {
  /// Returns a new [DirectQuote] instance.
  DirectQuote({
    required this.id,
    required this.mine,
    required this.snippet,
    required this.kind,
  });

  String id;

  bool mine;

  String snippet;

  DirectQuoteKindEnum kind;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectQuote &&
    other.id == id &&
    other.mine == mine &&
    other.snippet == snippet &&
    other.kind == kind;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (mine.hashCode) +
    (snippet.hashCode) +
    (kind.hashCode);

  @override
  String toString() => 'DirectQuote[id=$id, mine=$mine, snippet=$snippet, kind=$kind]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'mine'] = this.mine;
      json[r'snippet'] = this.snippet;
      json[r'kind'] = this.kind;
    return json;
  }

  /// Returns a new [DirectQuote] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectQuote? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectQuote[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DirectQuote[id]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "DirectQuote[mine]" has a null value in JSON.');
        assert(json[r'snippet'] != null, 'Required key "DirectQuote[snippet]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DirectQuote[kind]" has a null value in JSON.');
        return true;
      }());

      return DirectQuote(
        id: mapValueOfType<String>(json, r'id')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
        snippet: mapValueOfType<String>(json, r'snippet')!,
        kind: DirectQuoteKindEnum.fromJson(json[r'kind'])!,
      );
    }
    return null;
  }

  static List<DirectQuote> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectQuote>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectQuote.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectQuote> mapFromJson(dynamic json) {
    final map = <String, DirectQuote>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectQuote.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectQuote-objects as value to a dart map
  static Map<String, List<DirectQuote>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectQuote>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectQuote.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'mine',
    'snippet',
    'kind',
  };
}


class DirectQuoteKindEnum {
  /// Instantiate a new enum with the provided [value].
  const DirectQuoteKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = DirectQuoteKindEnum._(r'text');
  static const image = DirectQuoteKindEnum._(r'image');
  static const share = DirectQuoteKindEnum._(r'share');

  /// List of all possible values in this [enum][DirectQuoteKindEnum].
  static const values = <DirectQuoteKindEnum>[
    text,
    image,
    share,
  ];

  static DirectQuoteKindEnum? fromJson(dynamic value) => DirectQuoteKindEnumTypeTransformer().decode(value);

  static List<DirectQuoteKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectQuoteKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectQuoteKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DirectQuoteKindEnum] to String,
/// and [decode] dynamic data back to [DirectQuoteKindEnum].
class DirectQuoteKindEnumTypeTransformer {
  factory DirectQuoteKindEnumTypeTransformer() => _instance ??= const DirectQuoteKindEnumTypeTransformer._();

  const DirectQuoteKindEnumTypeTransformer._();

  String encode(DirectQuoteKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DirectQuoteKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DirectQuoteKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return DirectQuoteKindEnum.text;
        case r'image': return DirectQuoteKindEnum.image;
        case r'share': return DirectQuoteKindEnum.share;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DirectQuoteKindEnumTypeTransformer] instance.
  static DirectQuoteKindEnumTypeTransformer? _instance;
}


