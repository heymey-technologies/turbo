//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CosmeticView {
  /// Returns a new [CosmeticView] instance.
  CosmeticView({
    required this.key,
    required this.kind,
    required this.name,
    required this.description,
    required this.rarity,
    required this.unlockRule,
    required this.pricePoints,
    required this.priceSparks,
    required this.minLevel,
    required this.trophyCode,
    required this.seasonTag,
    required this.collection,
    required this.artworkUrl,
    required this.bundledAsset,
    this.palette = const [],
    required this.sortOrder,
    required this.proOnly,
    required this.trophyTitle,
    required this.owned,
    required this.equipped,
    required this.canBuy,
    required this.lockedReason,
  });

  String key;

  CosmeticKind kind;

  String name;

  String description;

  CosmeticRarity rarity;

  CosmeticUnlockRule unlockRule;

  int? pricePoints;

  int? priceSparks;

  int? minLevel;

  String? trophyCode;

  String? seasonTag;

  /// Avatars: male or female
  String? collection;

  String? artworkUrl;

  /// Avatar picture shipped inside the app, e.g. female/braids_diya.webp
  String? bundledAsset;

  /// Two to four colours the app uses to draw a frame, theme or Map skin
  List<String> palette;

  int sortOrder;

  /// Part of HeyMey Pro: free learners cannot use it, and it is never sold
  bool proOnly;

  String? trophyTitle;

  /// Free items, earned items and bought items are all owned
  bool owned;

  bool equipped;

  /// True when the item has a price and the learner has not bought it yet
  bool canBuy;

  /// Plain English: what to do to unlock it. null when owned
  String? lockedReason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CosmeticView &&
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
    other.bundledAsset == bundledAsset &&
    _deepEquality.equals(other.palette, palette) &&
    other.sortOrder == sortOrder &&
    other.proOnly == proOnly &&
    other.trophyTitle == trophyTitle &&
    other.owned == owned &&
    other.equipped == equipped &&
    other.canBuy == canBuy &&
    other.lockedReason == lockedReason;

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
    (bundledAsset == null ? 0 : bundledAsset!.hashCode) +
    (palette.hashCode) +
    (sortOrder.hashCode) +
    (proOnly.hashCode) +
    (trophyTitle == null ? 0 : trophyTitle!.hashCode) +
    (owned.hashCode) +
    (equipped.hashCode) +
    (canBuy.hashCode) +
    (lockedReason == null ? 0 : lockedReason!.hashCode);

  @override
  String toString() => 'CosmeticView[key=$key, kind=$kind, name=$name, description=$description, rarity=$rarity, unlockRule=$unlockRule, pricePoints=$pricePoints, priceSparks=$priceSparks, minLevel=$minLevel, trophyCode=$trophyCode, seasonTag=$seasonTag, collection=$collection, artworkUrl=$artworkUrl, bundledAsset=$bundledAsset, palette=$palette, sortOrder=$sortOrder, proOnly=$proOnly, trophyTitle=$trophyTitle, owned=$owned, equipped=$equipped, canBuy=$canBuy, lockedReason=$lockedReason]';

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
    if (this.bundledAsset != null) {
      json[r'bundledAsset'] = this.bundledAsset;
    } else {
      json[r'bundledAsset'] = null;
    }
      json[r'palette'] = this.palette;
      json[r'sortOrder'] = this.sortOrder;
      json[r'proOnly'] = this.proOnly;
    if (this.trophyTitle != null) {
      json[r'trophyTitle'] = this.trophyTitle;
    } else {
      json[r'trophyTitle'] = null;
    }
      json[r'owned'] = this.owned;
      json[r'equipped'] = this.equipped;
      json[r'canBuy'] = this.canBuy;
    if (this.lockedReason != null) {
      json[r'lockedReason'] = this.lockedReason;
    } else {
      json[r'lockedReason'] = null;
    }
    return json;
  }

  /// Returns a new [CosmeticView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CosmeticView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CosmeticView[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "CosmeticView[key]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "CosmeticView[kind]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "CosmeticView[name]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "CosmeticView[description]" has a null value in JSON.');
        assert(json[r'rarity'] != null, 'Required key "CosmeticView[rarity]" has a null value in JSON.');
        assert(json[r'unlockRule'] != null, 'Required key "CosmeticView[unlockRule]" has a null value in JSON.');
        assert(json[r'palette'] != null, 'Required key "CosmeticView[palette]" has a null value in JSON.');
        assert(json[r'sortOrder'] != null, 'Required key "CosmeticView[sortOrder]" has a null value in JSON.');
        assert(json[r'proOnly'] != null, 'Required key "CosmeticView[proOnly]" has a null value in JSON.');
        assert(json[r'owned'] != null, 'Required key "CosmeticView[owned]" has a null value in JSON.');
        assert(json[r'equipped'] != null, 'Required key "CosmeticView[equipped]" has a null value in JSON.');
        assert(json[r'canBuy'] != null, 'Required key "CosmeticView[canBuy]" has a null value in JSON.');
        return true;
      }());

      return CosmeticView(
        key: mapValueOfType<String>(json, r'key')!,
        kind: CosmeticKind.fromJson(json[r'kind'])!,
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description')!,
        rarity: CosmeticRarity.fromJson(json[r'rarity'])!,
        unlockRule: CosmeticUnlockRule.fromJson(json[r'unlockRule'])!,
        pricePoints: mapValueOfType<int>(json, r'pricePoints'),
        priceSparks: mapValueOfType<int>(json, r'priceSparks'),
        minLevel: mapValueOfType<int>(json, r'minLevel'),
        trophyCode: mapValueOfType<String>(json, r'trophyCode'),
        seasonTag: mapValueOfType<String>(json, r'seasonTag'),
        collection: mapValueOfType<String>(json, r'collection'),
        artworkUrl: mapValueOfType<String>(json, r'artworkUrl'),
        bundledAsset: mapValueOfType<String>(json, r'bundledAsset'),
        palette: json[r'palette'] is Iterable
            ? (json[r'palette'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        sortOrder: mapValueOfType<int>(json, r'sortOrder')!,
        proOnly: mapValueOfType<bool>(json, r'proOnly')!,
        trophyTitle: mapValueOfType<String>(json, r'trophyTitle'),
        owned: mapValueOfType<bool>(json, r'owned')!,
        equipped: mapValueOfType<bool>(json, r'equipped')!,
        canBuy: mapValueOfType<bool>(json, r'canBuy')!,
        lockedReason: mapValueOfType<String>(json, r'lockedReason'),
      );
    }
    return null;
  }

  static List<CosmeticView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CosmeticView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CosmeticView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CosmeticView> mapFromJson(dynamic json) {
    final map = <String, CosmeticView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CosmeticView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CosmeticView-objects as value to a dart map
  static Map<String, List<CosmeticView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CosmeticView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CosmeticView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'kind',
    'name',
    'description',
    'rarity',
    'unlockRule',
    'pricePoints',
    'priceSparks',
    'minLevel',
    'trophyCode',
    'seasonTag',
    'collection',
    'artworkUrl',
    'bundledAsset',
    'palette',
    'sortOrder',
    'proOnly',
    'trophyTitle',
    'owned',
    'equipped',
    'canBuy',
    'lockedReason',
  };
}

