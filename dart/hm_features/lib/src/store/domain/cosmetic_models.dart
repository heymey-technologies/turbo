import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;

/// Kinds a learner can put on from the store. Avatars are chosen on the profile.
const cosmeticKindLabels = {
  'frame': 'Frames',
  'skin': 'Lamp skins',
  'theme': 'Themes',
  'map_skin': 'Map skins',
  'background': 'Backgrounds',
};

const cosmeticKindSingular = {
  'avatar': 'Avatar',
  'frame': 'Frame',
  'skin': 'Lamp skin',
  'theme': 'Theme',
  'map_skin': 'Map skin',
  'background': 'Background',
};

const cosmeticRarityLabels = {
  'common': 'Common',
  'rare': 'Rare',
  'epic': 'Epic',
  'legendary': 'Legendary',
};

Color? _hex(Object? v) {
  final s = '$v'.replaceFirst('#', '');
  final n = int.tryParse(s, radix: 16);
  return s.length == 6 && n != null ? Color(0xFF000000 | n) : null;
}

/// One catalogue item with the learner's own state (contract `CosmeticView`).
@immutable
class CosmeticItemView {
  const CosmeticItemView({
    required this.key,
    required this.kind,
    required this.name,
    required this.description,
    required this.rarity,
    required this.unlockRule,
    this.pricePoints,
    this.priceSparks,
    this.minLevel,
    this.trophyTitle,
    this.seasonTag,
    this.collection,
    this.artworkUrl,
    this.bundledAsset,
    this.palette = const [],
    this.owned = false,
    this.equipped = false,
    this.canBuy = false,
    this.proOnly = false,
    this.lockedReason,
  });

  final String key;
  final String kind;
  final String name;
  final String description;
  final String rarity;

  /// free | points | xp_level | trophy | season_pass | sparks
  final String unlockRule;
  final int? pricePoints;
  final int? priceSparks;
  final int? minLevel;
  final String? trophyTitle;
  final String? seasonTag;

  /// Avatars: male or female.
  final String? collection;
  final String? artworkUrl;
  final String? bundledAsset;
  final List<Color> palette;
  final bool owned;
  final bool equipped;
  final bool canBuy;

  /// Part of HeyMey Pro: free learners can look but not use it.
  final bool proOnly;

  /// Plain English: what to do to unlock it. Null when owned.
  final String? lockedReason;

  bool get paidWithSparks => unlockRule == 'sparks';

  static CosmeticItemView fromJson(Map<String, dynamic> j) => CosmeticItemView(
    key: '${j['key']}',
    kind: '${j['kind']}',
    name: '${j['name']}',
    description: '${j['description'] ?? ''}',
    rarity: '${j['rarity'] ?? 'common'}',
    unlockRule: '${j['unlockRule'] ?? 'free'}',
    pricePoints: (j['pricePoints'] as num?)?.toInt(),
    priceSparks: (j['priceSparks'] as num?)?.toInt(),
    minLevel: (j['minLevel'] as num?)?.toInt(),
    trophyTitle: j['trophyTitle'] as String?,
    seasonTag: j['seasonTag'] as String?,
    collection: j['collection'] as String?,
    artworkUrl: j['artworkUrl'] as String?,
    bundledAsset: j['bundledAsset'] as String?,
    palette: [for (final c in (j['palette'] as List? ?? const [])) ?_hex(c)],
    owned: j['owned'] == true,
    equipped: j['equipped'] == true,
    canBuy: j['canBuy'] == true,
    proOnly: j['proOnly'] == true,
    lockedReason: j['lockedReason'] as String?,
  );
}

/// The catalogue for one learner (contract `CosmeticCatalogue`).
@immutable
class CosmeticCatalogueView {
  const CosmeticCatalogueView({
    required this.items,
    required this.points,
    required this.sparks,
    required this.level,
    this.equipped = const {},
  });

  final List<CosmeticItemView> items;
  final int points;
  final int sparks;
  final int level;

  /// Equipped item key by kind.
  final Map<String, String> equipped;

  List<CosmeticItemView> ofKind(String kind) => [
    for (final i in items)
      if (i.kind == kind) i,
  ];

  CosmeticItemView? get equippedFrame => equippedOf('frame');
  CosmeticItemView? get equippedBackground => equippedOf('background');

  /// The item of [kind] I have on, or null.
  CosmeticItemView? equippedOf(String kind) {
    final key = equipped[kind];
    if (key == null) return null;
    for (final i in items) {
      if (i.key == key && i.kind == kind) return i;
    }
    return null;
  }

  static CosmeticCatalogueView fromJson(Map<String, dynamic> j) =>
      CosmeticCatalogueView(
        items: [
          for (final i in (j['items'] as List? ?? const []))
            if (i is Map) CosmeticItemView.fromJson(i.cast<String, dynamic>()),
        ],
        points: (j['points'] as num?)?.toInt() ?? 0,
        sparks: (j['sparks'] as num?)?.toInt() ?? 0,
        level: (j['level'] as num?)?.toInt() ?? 1,
        equipped: {
          for (final e in ((j['equipped'] as Map?) ?? const {}).entries)
            '${e.key}': '${e.value}',
        },
      );
}
