import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen protection for the Expo Challenge (release 2.1, CLAUDE.md 10a item 5). On Android the app sets
/// FLAG_SECURE (no screenshots or screen recording) while the challenge is open, and Android 14+ reports capture
/// attempts. Elsewhere (web, iOS for now) protection is the blur shown while the app is hidden.
abstract interface class ScreenGuard {
  /// Turns protection on or off. Never throws: a phone without support simply stays unprotected.
  Future<void> protect(bool on);

  /// Called each time the phone reports a screenshot or recording. Null stops listening.
  set onCapture(VoidCallback? callback);
}

class MethodChannelScreenGuard implements ScreenGuard {
  MethodChannelScreenGuard() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'captured') _onCapture?.call();
    });
  }

  static const _channel = MethodChannel('app.heymey/secure');
  VoidCallback? _onCapture;

  @override
  set onCapture(VoidCallback? callback) => _onCapture = callback;

  @override
  Future<void> protect(bool on) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<bool>('setSecure', {'on': on});
    } on MissingPluginException {
      // iOS and desktop: no native side yet.
    } on PlatformException {
      // Protection is best effort; the challenge still runs and leaving the app is still counted.
    }
  }
}

final screenGuardProvider = Provider<ScreenGuard>(
  (ref) => MethodChannelScreenGuard(),
);
