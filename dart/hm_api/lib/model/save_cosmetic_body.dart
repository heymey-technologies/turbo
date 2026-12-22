//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SaveCosmeticBody {
  /// Returns a new [SaveCosmeticBody] instance.
  SaveCosmeticBody({
    required this.key,
    required this.kind,
    required this.name,
    this.description = '',
    required this.rarity,
    required this.unlockRule,
    this.pricePoints,
    this.priceSparks,
    this.minLevel,
    this.trophyCode,
    this.seasonTag,
    this.collection,
    this.artworkUrl,
    this.palette = const [],
    this.sortOrder = 0,
    this.proOnly = false,
    this.active = true,
  });

  String key;

  CosmeticKind kind;

  String name;

  String description;

  CosmeticRarity rarity;

  CosmeticUnlockRule unlockRule;

  /// Minimum value: 1
  /// Maximum value: 100000
  int? pricePoints;

  /// Minimum value: 1
  /// Maximum value: 10000
  int? priceSparks;

  /// Minimum value: 2
  /// Maximum value: 100
  int? minLevel;

  String? trophyCode;

  String? seasonTag;

  String? collection;

  String? artworkUrl;

  List<String> palette;

  /// Minimum value: 0
  /// Maximum value: 100000
  int sortOrder;

  /// Only for Pro learners. Must use the free unlock rule: Pro items are never priced
  bool proOnly;

  bool active;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SaveCosmeticBody &&
    other.key == key &&
    other.kind == kind &&
    other.name == name &&
    other.description == description &&
    other.rarity == rarity &&
    other.unlockRule == unlockRule &&
    other.pricePoints == pricePoints &&
    other.priceSparks == priceSparks &&
    other.minLevel == minLevel &&
    other.trophyCode == trophyCode &&
    other.seasonTag == seasonTag &&
    other.collection == collection &&
    other.artworkUrl == artworkUrl &&
    _deepEquality.equals(other.palette, palette) &&
    other.sortOrder == sortOrder &&
    other.proOnly == proOnly &&
    other.active == active;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (kind.hashCode) +
    (name.hashCode) +
    (description.hashCode) +
    (rarity.hashCode) +
    (unlockRule.hashCode) +
    (pricePoints == null ? 0 : pricePoints!.hashCode) +
    (priceSparks == null ? 0 : priceSparks!.hashCode) +
    (minLevel == null ? 0 : minLevel!.hashCode) +
    (trophyCode == null ? 0 : trophyCode!.hashCode) +
    (seasonTag == null ? 0 : seasonTag!.hashCode) +
    (collection == null ? 0 : collection!.hashCode) +
    (artworkUrl == null ? 0 : artworkUrl!.hashCode) +
    (palette.hashCode) +
    (sortOrder.hashCode) +
    (proOnly.hashCode) +
    (active.hashCode);

  @override
  String toString() => 'SaveCosmeticBody[key=$key, kind=$kind, name=$name, description=$description, rarity=$rarity, unlockRule=$unlockRule, pricePoints=$pricePoints, priceSparks=$priceSparks, minLevel=$minLevel, trophyCode=$trophyCode, seasonTag=$seasonTag, collection=$collection, artworkUrl=$artworkUrl, palette=$palette, sortOrder=$sortOrder, proOnly=$proOnly, active=$active]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'kind'] = this.kind;
      json[r'name'] = this.name;
      json[r'description'] = this.description;
      json[r'rarity'] = this.rarity;
      json[r'unlockRule'] = this.unlockRule;
    if (this.pricePoints != null) {
      json[r'pricePoints'] = this.pricePoints;
    } else {
      json[r'pricePoints'] = null;
    }
    if (this.priceSparks != null) {
      json[r'priceSparks'] = this.priceSparks;
    } else {
      json[r'priceSparks'] = null;
    }
    if (this.minLevel != null) {
      json[r'minLevel'] = this.minLevel;
    } else {
      json[r'minLevel'] = null;
    }
    if (this.trophyCode != null) {
      json[r'trophyCode'] = this.trophyCode;
    } else {
      json[r'trophyCode'] = null;
    }
    if (this.seasonTag != null) {
      json[r'seasonTag'] = this.seasonTag;
    } else {
      json[r'seasonTag'] = null;
    }
    if (this.collection != null) {
      json[r'collection'] = this.collection;
    } else {
      json[r'collection'] = null;
    }
    if (this.artworkUrl != null) {
      json[r'artworkUrl'] = this.artworkUrl;
    } else {
      json[r'artworkUrl'] = null;
    }
      json[r'palette'] = this.palette;
      json[r'sortOrder'] = this.sortOrder;
      json[r'proOnly'] = this.proOnly;
      json[r'active'] = this.active;
    return json;
  }

  /// Returns a new [SaveCosmeticBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SaveCosmeticBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SaveCosmeticBody[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "SaveCosmeticBody[key]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "SaveCosmeticBody[kind]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "SaveCosmeticBody[name]" has a null value in JSON.');
        assert(json[r'rarity'] != null, 'Required key "SaveCosmeticBody[rarity]" has a null value in JSON.');
        assert(json[r'unlockRule'] != null, 'Required key "SaveCosmeticBody[unlockRule]" has a null value in JSON.');
        return true;
      }());

      return SaveCosmeticBody(
        key: mapValueOfType<String>(json, r'key')!,
        kind: CosmeticKind.fromJson(json[r'kind'])!,
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description') ?? '',
        rarity: CosmeticRarity.fromJson(json[r'rarity'])!,
        unlockRule: CosmeticUnlockRule.fromJson(json[r'unlockRule'])!,
        pricePoints: mapValueOfType<int>(json, r'pricePoints'),
        priceSparks: mapValueOfType<int>(json, r'priceSparks'),
        minLevel: mapValueOfType<int>(json, r'minLevel'),
        trophyCode: mapValueOfType<String>(json, r'trophyCode'),
        seasonTag: mapValueOfType<String>(json, r'seasonTag'),
        collection: mapValueOfType<String>(json, r'collection'),
        artworkUrl: mapValueOfType<String>(json, r'artworkUrl'),
        palette: json[r'palette'] is Iterable
            ? (json[r'palette'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        sortOrder: mapValueOfType<int>(json, r'sortOrder') ?? 0,
        proOnly: mapValueOfType<bool>(json, r'proOnly') ?? false,
        active: mapValueOfType<bool>(json, r'active') ?? true,
      );
    }
    return null;
  }

  static List<SaveCosmeticBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SaveCosmeticBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SaveCosmeticBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SaveCosmeticBody> mapFromJson(dynamic json) {
    final map = <String, SaveCosmeticBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SaveCosmeticBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SaveCosmeticBody-objects as value to a dart map
  static Map<String, List<SaveCosmeticBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SaveCosmeticBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SaveCosmeticBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'kind',
    'name',
    'rarity',
    'unlockRule',
  };
}

