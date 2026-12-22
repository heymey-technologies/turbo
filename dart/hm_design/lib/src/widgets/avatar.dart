import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'avatar_decor.dart';

part 'avatar_catalogue.dart';

/// One avatar picture shipped inside the app. The database catalogue (CosmeticItem) holds the same keys, so the account
/// stores only the key. See `assets/avatars/manifest.json`.
@immutable
class HmAvatarInfo {
  const HmAvatarInfo({
    required this.key,
    required this.group,
    required this.name,
    required this.file,
  });

  /// Catalogue key, for example `f_braids_diya`.
  final String key;

  /// `female` or `male`.
  final String group;
  final String name;

  /// Path under `assets/avatars/`.
  final String file;

  String get assetPath => 'assets/avatars/$file';
}

/// The avatar set. Pictures are optimised WebP (384 px, about 16 KB each), so all 28 cost under half a megabyte.
abstract final class HmAvatars {
  static const groups = ['female', 'male'];

  static List<HmAvatarInfo> get all => _bundledAvatars;

  static List<HmAvatarInfo> inGroup(String group) => [
    for (final a in _bundledAvatars)
      if (a.group == group) a,
  ];

  static HmAvatarInfo? byKey(String? key) {
    if (key == null) return null;
    for (final a in _bundledAvatars) {
      if (a.key == key) return a;
    }
    return null;
  }

  static bool valid(String? key) => byKey(key) != null;

  /// The same account always gets the same default: a hash of the user id picks one avatar. [group] (`female` or
  /// `male`) narrows the pick; null means no preference. The server gives new accounts the same kind of default; this
  /// is used when the learner says which set they prefer.
  static String defaultKey(String userId, {String? group}) {
    final pool = group == null ? _bundledAvatars : inGroup(group);
    final list = pool.isEmpty ? _bundledAvatars : pool;
    return list[_hash(userId) % list.length].key;
  }

  /// FNV-1a over the UTF-8 bytes of [text]; stable across devices and runs.
  static int _hash(String text) {
    var h = 0x811c9dc5;
    for (final b in utf8.encode(text)) {
      h = ((h ^ b) * 0x01000193) & 0x7fffffff;
    }
    return h;
  }

  static final Map<String, String> _remote = {};

  /// Artwork links for catalogue avatars that are not shipped in the app (added in Desk). Set once the catalogue loads.
  static void registerRemote(Map<String, String> urlByKey) {
    _remote
      ..clear()
      ..addAll(urlByKey);
  }

  static String? remoteUrl(String? key) => key == null ? null : _remote[key];

  /// Warms Flutter's image cache for [keys] before a list scrolls into view, so avatars appear with the row instead
  /// of popping in. Cached pictures are skipped and a failed load is ignored (the initials tile is shown). No extra
  /// package: Flutter's own cache is enough for these small pictures.
  static Future<void> prefetch(
    BuildContext context,
    Iterable<String?> keys, {
    double size = 48,
  }) async {
    final px = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    for (final key in keys.toSet()) {
      final bundled = byKey(key);
      final url = remoteUrl(key);
      final ImageProvider? provider = bundled != null
          ? ResizeImage(
              AssetImage(bundled.assetPath, package: 'hm_design'),
              width: px,
            )
          : url != null
          ? ResizeImage(NetworkImage(url), width: px)
          : null;
      if (provider == null) continue;
      try {
        await precacheImage(provider, context);
      } on Object {
        // The avatar widget falls back to initials.
      }
    }
  }
}

/// The one avatar widget. Draws the catalogue picture for [avatarKey]; with no key, an unknown key or a picture that
/// fails to load it shows the initials of [name] on a warm tile. [frame] (two to four colours from an equipped frame)
/// recolours the ring.
class HmAvatar extends StatelessWidget {
  const HmAvatar({
    super.key,
    this.avatarKey,
    this.name = '',
    this.size = 64,
    this.ring = true,
    this.frame,
    this.decor,
  });

  final String? avatarKey;
  final String name;
  final double size;
  final bool ring;
  final List<Color>? frame;

  /// A full look: frame tier and an optional Pro background. When set it replaces [frame].
  final HmAvatarDecor? decor;

  /// Up to two initials: "Asha K" gives AK, "Priya" gives P. A name with no letters gives H (HeyMey), never a question
  /// mark.
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (parts.isEmpty) return 'H';
    return parts
        .take(2)
        .map((w) => String.fromCharCode(w.runes.first).toUpperCase())
        .join();
  }

  /// Warm tile colours; the same name always lands on the same one.
  static const _tiles = [
    Color(0xFFFFEFD5),
    Color(0xFFFFD9C7),
    Color(0xFFE3F2D5),
    Color(0xFFD5E8F7),
    Color(0xFFEBDDF7),
    Color(0xFFFFF0B8),
  ];

  /// Deterministic tile colour for [seed] (the name, or the avatar key when there is no name).
  static Color tileColour(String seed) =>
      _tiles[HmAvatars._hash(seed.isEmpty ? 'HeyMey' : seed) % _tiles.length];

  Widget _initials(BuildContext context) {
    final p = context.hm;
    final text = initials(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tileColour(name.isEmpty ? (avatarKey ?? '') : name),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size * (text.length > 1 ? 0.36 : 0.42),
          fontWeight: FontWeight.w900,
          color: p.primaryText,
        ),
      ),
    );
  }

  Widget _picture(BuildContext context) {
    final px = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    final bundled = HmAvatars.byKey(avatarKey);
    final Widget? image;
    if (bundled != null) {
      image = Image.asset(
        bundled.assetPath,
        package: 'hm_design',
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: px,
        errorBuilder: (context, _, _) => _initials(context),
      );
    } else if (HmAvatars.remoteUrl(avatarKey) case final url?) {
      image = Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: px,
        frameBuilder: (context, child, frame, sync) =>
            sync || frame != null ? child : _initials(context),
        errorBuilder: (context, _, _) => _initials(context),
      );
    } else {
      image = null;
    }
    return image == null
        ? _initials(context)
        : ClipOval(
            child: ColoredBox(color: const Color(0xFFFFEFD5), child: image),
          );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final inner = _picture(context);
    if (!ring) return ExcludeSemantics(child: inner);
    final d = decor;
    if (d != null && !d.isPlain) {
      return ExcludeSemantics(
        child: HmAvatarStage(
          size: size,
          decor: d,
          ringBase: [p.primary, const Color(0xFFFFD36E)],
          inner: p.surface,
          child: inner,
        ),
      );
    }
    final frame = d?.frame ?? this.frame;
    final colours = (frame != null && frame.length >= 2)
        ? [...frame, frame.first]
        : [p.primary, const Color(0xFFFFD36E), p.primary];
    return ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.all(size * 0.05),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(colors: colours),
        ),
        child: Container(
          padding: EdgeInsets.all(size * 0.03),
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.surface),
          child: inner,
        ),
      ),
    );
  }
}
