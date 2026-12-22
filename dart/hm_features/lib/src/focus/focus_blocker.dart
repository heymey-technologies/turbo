// App blocking during focus sessions (BOLT-0134, ADR 0015). Android only: the native FocusGuardService brings
// HeyMey back when an app on the learner's block list opens. The block list stays on this phone.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

/// A launchable app on this phone. [androidCategory] is Android's own category (games, social, video, maps or
/// other); [essential] marks apps that are never blocked (phone, messages, home screen, maps).
typedef InstalledApp = ({
  String package,
  String label,
  String androidCategory,
  bool essential,
});

abstract interface class FocusBlocker {
  /// True only in the Android app.
  bool get isSupported;
  Future<bool> hasUsageAccess();
  Future<void> openUsageAccess();
  Future<bool> canDrawOverlays();
  Future<void> openOverlaySettings();
  Future<List<InstalledApp>> installedApps();

  /// The app's icon as PNG bytes (96 px), or null when the app is gone.
  Future<Uint8List?> appIcon(String package);

  /// Blocks the [blocked] apps until [endsAt]. False when a permission is missing.
  Future<bool> start({
    required List<String> blocked,
    required DateTime endsAt,
    required String subject,
  });
  Future<void> stop();

  /// Labels of apps the guard closed (to say "Back to focus").
  Stream<String> get blocked;
}

class AndroidFocusBlocker implements FocusBlocker {
  AndroidFocusBlocker() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'blocked') {
        final args = (call.arguments as Map?) ?? const {};
        _blocked.add('${args['label'] ?? args['package'] ?? 'That app'}');
      }
      return null;
    });
  }

  static const _channel = MethodChannel('app.heymey/focus');
  final _blocked = StreamController<String>.broadcast();

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<T?> _call<T>(String m, [Object? args]) async {
    if (!isSupported) return null;
    try {
      return await _channel.invokeMethod<T>(m, args);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> hasUsageAccess() async =>
      await _call<bool>('hasUsageAccess') ?? false;

  @override
  Future<void> openUsageAccess() async => _call<bool>('openUsageAccess');

  @override
  Future<bool> canDrawOverlays() async =>
      await _call<bool>('canDrawOverlays') ?? false;

  @override
  Future<void> openOverlaySettings() async =>
      _call<bool>('openOverlaySettings');

  @override
  Future<List<InstalledApp>> installedApps() async {
    final rows = await _call<List<Object?>>('installedApps') ?? const [];
    return [
      for (final r in rows)
        if (r is Map)
          (
            package: '${r['package']}',
            label: '${r['label']}',
            androidCategory: '${r['category'] ?? 'other'}',
            essential: r['essential'] == true,
          ),
    ];
  }

  @override
  Future<Uint8List?> appIcon(String package) =>
      _call<Uint8List>('appIcon', {'package': package});

  @override
  Future<bool> start({
    required List<String> blocked,
    required DateTime endsAt,
    required String subject,
  }) async =>
      await _call<bool>('start', {
        'blocked': blocked,
        'endsAt': endsAt.millisecondsSinceEpoch,
        'subject': subject,
      }) ??
      false;

  @override
  Future<void> stop() async => _call<bool>('stop');

  @override
  Stream<String> get blocked => _blocked.stream;
}

final focusBlockerProvider = Provider<FocusBlocker>(
  (ref) => AndroidFocusBlocker(),
);

/// Whether blocking is on, and the packages the learner blocks during focus. [blocked] is null until the learner
/// chooses, and then the default (distracting apps) applies. Stored on this phone only.
class FocusPrefs {
  const FocusPrefs({
    required this.blockApps,
    this.blocked,
    this.breakMinutes = defaultBreakMinutes,
  });
  final bool blockApps;
  final List<String>? blocked;

  /// Pomodoro break length, 5 to 30 minutes. Kept on this phone with the other timer choices.
  final int breakMinutes;

  static const defaultBreakMinutes = 5;

  static const key = 'hm.focus.prefs';
  static const empty = FocusPrefs(blockApps: false);

  String toJson() => jsonEncode({
    'blockApps': blockApps,
    'blocked': ?blocked,
    'breakMinutes': breakMinutes,
  });

  static FocusPrefs fromJson(String? s) {
    if (s == null) return empty;
    try {
      final m = jsonDecode(s) as Map;
      final b = m['blocked'];
      return FocusPrefs(
        blockApps: m['blockApps'] == true,
        blocked: b is List ? [for (final a in b) '$a'] : null,
        breakMinutes: m['breakMinutes'] is int
            ? (m['breakMinutes'] as int).clamp(5, 30)
            : defaultBreakMinutes,
      );
    } on Object {
      return empty;
    }
  }

  FocusPrefs copyWith({
    bool? blockApps,
    List<String>? blocked,
    int? breakMinutes,
  }) => FocusPrefs(
    blockApps: blockApps ?? this.blockApps,
    blocked: blocked ?? this.blocked,
    breakMinutes: breakMinutes ?? this.breakMinutes,
  );
}

class FocusPrefsNotifier extends AsyncNotifier<FocusPrefs> {
  @override
  Future<FocusPrefs> build() async => FocusPrefs.fromJson(
    await ref.read(secureKeyValueProvider).read(FocusPrefs.key),
  );

  Future<void> save(FocusPrefs p) async {
    await ref.read(secureKeyValueProvider).write(FocusPrefs.key, p.toJson());
    state = AsyncData(p);
  }
}

final focusPrefsProvider =
    AsyncNotifierProvider<FocusPrefsNotifier, FocusPrefs>(
      FocusPrefsNotifier.new,
    );
