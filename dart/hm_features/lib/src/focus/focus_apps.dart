// Focus blocking app categories (CLAUDE.md 10a, item 10). The server keeps a list of known distracting apps with a
// category; Android's own app category is the fallback. Essential apps (phone, messages, maps, payments, HeyMey) are
// never blockable. The learner's block list stays on this phone.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';

import 'focus_blocker.dart';

enum AppCategory {
  social('Social', Icons.forum_outlined),
  games('Games', Icons.sports_esports_outlined),
  video('Video', Icons.smart_display_outlined),
  shopping('Shopping', Icons.shopping_bag_outlined),
  chat('Chat', Icons.chat_bubble_outline_rounded),
  other('Other apps', Icons.apps_rounded);

  const AppCategory(this.label, this.icon);
  final String label;
  final IconData icon;

  static AppCategory? parse(Object? v) => switch ('$v') {
    'social' => social,
    'games' => games,
    'video' => video,
    'shopping' => shopping,
    'chat' => chat,
    _ => null,
  };
}

/// "Block all distracting" picks these four. Chat stays open unless the learner blocks it.
const distractingCategories = {
  AppCategory.social,
  AppCategory.games,
  AppCategory.video,
  AppCategory.shopping,
};

/// Never blockable, whatever the list says. Kept in step with ESSENTIAL_PACKAGES in the focus module and the
/// Android MainActivity, which also adds the phone's default dialer, messages and home screen apps.
const essentialPackages = {
  'app.heymey.heymey_mobile',
  'com.android.settings',
  'com.android.systemui',
  'com.android.phone',
  'com.android.dialer',
  'com.google.android.dialer',
  'com.samsung.android.dialer',
  'com.android.contacts',
  'com.google.android.contacts',
  'com.android.mms',
  'com.google.android.apps.messaging',
  'com.samsung.android.messaging',
  'com.google.android.apps.maps',
  'com.google.android.apps.nbu.paisa.user',
  'net.one97.paytm',
  'com.phonepe.app',
  'in.org.npci.upiapp',
  'com.sbi.lotusintouch',
  'com.csam.icici.bank.imobile',
  'com.snapwork.hdfc',
  'com.axis.mobile',
};

bool isEssentialApp(InstalledApp a) =>
    a.essential || essentialPackages.contains(a.package);

typedef DistractingEntry = ({
  String package,
  String name,
  AppCategory category,
  bool defaultBlocked,
});

/// Parses the server list, skipping rows it cannot read.
Map<String, DistractingEntry> parseDistracting(
  List<Map<String, dynamic>> rows,
) => {
  for (final r in rows)
    if (AppCategory.parse(r['category']) case final c?)
      if (r['packageName'] is String)
        r['packageName'] as String: (
          package: r['packageName'] as String,
          name: '${r['name'] ?? r['packageName']}',
          category: c,
          defaultBlocked: r['defaultBlocked'] != false,
        ),
};

/// The server list first, then Android's own category, else Other.
AppCategory categoryOf(InstalledApp a, Map<String, DistractingEntry> known) =>
    known[a.package]?.category ??
    AppCategory.parse(a.androidCategory) ??
    AppCategory.other;

/// What "Block all distracting" selects: every non-essential app in Social, Games, Video or Shopping.
Set<String> allDistracting(
  List<InstalledApp> apps,
  Map<String, DistractingEntry> known,
) => {
  for (final a in apps)
    if (!isEssentialApp(a) &&
        distractingCategories.contains(categoryOf(a, known)))
      a.package,
};

/// The first-time choice: distracting apps, minus any the list marks as not blocked by default.
Set<String> defaultBlocked(
  List<InstalledApp> apps,
  Map<String, DistractingEntry> known,
) => {
  for (final p in allDistracting(apps, known))
    if (known[p]?.defaultBlocked ?? true) p,
};

/// The packages to block now: the saved choice (or the default), never an essential app or one no longer installed.
Set<String> effectiveBlocked(
  FocusPrefs prefs,
  List<InstalledApp> apps,
  Map<String, DistractingEntry> known,
) {
  final installed = {
    for (final a in apps)
      if (!isEssentialApp(a)) a.package,
  };
  final chosen = prefs.blocked?.toSet() ?? defaultBlocked(apps, known);
  return chosen.intersection(installed);
}

/// One group on the apps screen.
typedef AppGroup = ({AppCategory? category, List<InstalledApp> apps});

/// Groups apps by category in a fixed order, then the always-open essential apps (category null) last.
List<AppGroup> groupApps(
  List<InstalledApp> apps,
  Map<String, DistractingEntry> known,
) {
  final by = <AppCategory, List<InstalledApp>>{};
  final essential = <InstalledApp>[];
  for (final a in apps) {
    if (isEssentialApp(a)) {
      essential.add(a);
    } else {
      by.putIfAbsent(categoryOf(a, known), () => []).add(a);
    }
  }
  return [
    for (final c in AppCategory.values)
      if (by[c] case final list?) (category: c, apps: list),
    if (essential.isNotEmpty) (category: null, apps: essential),
  ];
}

const _cacheKey = 'hm.focus.distracting';

/// The server list, cached on the phone so the screen still sorts apps offline. Empty when never fetched.
final distractingAppsProvider = FutureProvider<Map<String, DistractingEntry>>((
  ref,
) async {
  final kv = ref.read(secureKeyValueProvider);
  try {
    final rows = await ref.read(hmApiProvider).distractingApps();
    unawaited(
      kv.write(_cacheKey, jsonEncode(rows)).then<void>((_) {}).onError((
        Object _,
        StackTrace _,
      ) {
        // The cache is only a convenience; the fresh list is still used.
      }),
    );
    return parseDistracting(rows);
  } on Object {
    try {
      final cached = await kv.read(_cacheKey);
      if (cached == null) return const {};
      return parseDistracting([
        for (final r in jsonDecode(cached) as List)
          if (r is Map) r.cast<String, dynamic>(),
      ]);
    } on Object {
      return const {};
    }
  }
});

/// Installed launchable apps. Refresh with `ref.invalidate` after an app is installed or removed.
final installedAppsProvider = FutureProvider.autoDispose<List<InstalledApp>>(
  (ref) => ref.watch(focusBlockerProvider).installedApps(),
);

/// App icons, loaded once per app as rows scroll into view and kept for the life of the app.
class AppIconCache {
  AppIconCache(this._blocker);
  final FocusBlocker _blocker;
  final _icons = <String, Future<Uint8List?>>{};

  Future<Uint8List?> of(String package) => _icons.putIfAbsent(
    package,
    () => _blocker.appIcon(package).catchError((Object _) => null),
  );
}

final appIconCacheProvider = Provider<AppIconCache>(
  (ref) => AppIconCache(ref.watch(focusBlockerProvider)),
);

/// The block list for a session that starts now.
Future<List<String>> blockedForSession(WidgetRef ref) async {
  final prefs = ref.read(focusPrefsProvider).value ?? FocusPrefs.empty;
  final blocker = ref.read(focusBlockerProvider);
  final apps = await blocker.installedApps();
  final known = await ref
      .read(distractingAppsProvider.future)
      .catchError((Object _) => const <String, DistractingEntry>{});
  return effectiveBlocked(prefs, apps, known).toList();
}

/// Where app blocking cannot work, and why, in plain words. Null on Android.
({String title, String message})? blockingUnavailableReason({
  required bool supported,
  bool web = kIsWeb,
  TargetPlatform platform = TargetPlatform.android,
}) {
  if (supported) return null;
  if (platform == TargetPlatform.iOS) {
    return (
      title: 'iPhone cannot block apps',
      message:
          'Apple does not let one app close another, so HeyMey cannot block apps on iPhone. '
          'The study timer still works. For fewer interruptions, turn on Focus in your iPhone Settings.',
    );
  }
  if (web) {
    return (
      title: 'Blocking needs the Android app',
      message:
          'A browser cannot close other apps. The study timer works here, '
          'and the HeyMey Android app can also block distracting apps.',
    );
  }
  return (
    title: 'Blocking needs the Android app',
    message: 'App blocking works in the HeyMey Android app.',
  );
}
