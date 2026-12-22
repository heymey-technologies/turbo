import 'package:credential_manager/credential_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The phone or browser side of passwordless sign-in: the Google account sheet and passkeys.
///
/// Android uses the Credential Manager, the web app uses WebAuthn (`navigator.credentials`) and Google Identity
/// Services, both through the `credential_manager` package. A `null` answer means the learner closed the sheet.
abstract interface class SignInPlatform {
  bool get supportsGoogle;
  bool get supportsPasskeys;

  /// A Google ID token for HeyMey's OAuth client, or null when the learner cancelled.
  Future<String?> googleIdToken();

  /// Creates a passkey from the server's WebAuthn creation options; returns the credential JSON for the server.
  Future<Map<String, dynamic>?> createPasskey(Map<String, dynamic> options);

  /// Signs with an existing passkey from the server's request options; returns the assertion JSON for the server.
  Future<Map<String, dynamic>?> getPasskey(Map<String, dynamic> options);

  /// Clears the platform's remembered sign-in (Android `CredentialManager.logout()`). Never throws.
  Future<void> signOut();
}

/// Passkeys need Android 11 (API 30) or newer; on Android 10 and lower they are hidden.
const minPasskeyAndroidSdk = 30;

/// Shown instead of an error when this phone or browser cannot do passkeys (yet).
const passkeysComingSoon =
    'Passkeys are coming soon on this device. Use your password for now.';

/// The plain-English reason a passkey or Google sheet failed. [details] is the platform's own text.
String signInFailureMessage(int code, String? details, String fallback) {
  final d = (details ?? '').toLowerCase();
  if (code == 207) {
    return 'Add a Google account to this phone first, then try again.';
  }
  if (code == 209) {
    return 'Google Play services are needed for this. Use your email and password instead.';
  }
  if (code == 205) {
    return 'Android paused this after several cancelled tries. Wait a little, or use your password.';
  }
  if (d.contains('rp id') ||
      d.contains('cannot be validated') ||
      d.contains('securityerror')) {
    return passkeysComingSoon;
  }
  if (d.contains('reauth')) {
    return 'Google needs to confirm this account again. Pick another Google account, or open your phone Settings, Google, and sign in again, then try once more.';
  }
  if (d.contains('screen lock') || d.contains('no create options')) {
    return 'Set a screen lock (PIN, pattern or fingerprint) and turn on Google Password Manager, then try again.';
  }
  if (code == 202) {
    return 'No passkey for HeyMey is saved on this phone. Sign in with your password, then add one in Settings.';
  }
  return fallback;
}

/// A sign-in sheet failed for a reason other than the learner closing it. [message] is safe to show.
class SignInPlatformException implements Exception {
  const SignInPlatformException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// The Web OAuth client ID (Google Cloud Console). Android uses it as the "server client ID" so the ID token's
/// audience is a client the API accepts (GOOGLE_OAUTH_CLIENT_IDS). Set with
/// `--dart-define=GOOGLE_WEB_CLIENT_ID=...`; empty hides "Continue with Google".
const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

class CredentialManagerSignIn implements SignInPlatform {
  CredentialManagerSignIn({CredentialManager? manager, this.androidSdk})
    : _manager = manager ?? CredentialManager();

  /// The phone's Android API level; null on the web or while it is not known yet.
  final int? androidSdk;

  final CredentialManager _manager;
  Future<void>? _ready;

  bool get _platformOk =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  @override
  bool get supportsGoogle => googleWebClientId.isNotEmpty && _platformOk;

  @override
  bool get supportsPasskeys =>
      _platformOk &&
      _manager.isSupportedPlatform &&
      (kIsWeb || (androidSdk ?? 0) >= minPasskeyAndroidSdk);

  @override
  Future<void> signOut() async {
    if (!_platformOk) return;
    try {
      await _init();
      await _manager.logout();
    } on Object {
      // Nothing to forget, or the phone has no credential service.
    }
  }

  Future<void> _init() => _ready ??= _manager.init(
    preferImmediatelyAvailableCredentials: false,
    googleClientId: googleWebClientId.isEmpty ? null : googleWebClientId,
  );

  /// Codes the plugin uses when the learner closes the sheet (see CredentialException).
  static const _cancelled = {201, 301, 601};

  Future<T?> _guard<T>(Future<T?> Function() run, String failure) async {
    try {
      await _init();
      return await run();
    } on CredentialException catch (e) {
      if (_cancelled.contains(e.code)) return null;
      // Raw platform text goes to the logs only, so a failure can be traced without showing it to the learner.
      debugPrint(
        'sign-in sheet failed: code=${e.code} message=${e.message} details=${e.details}',
      );
      throw SignInPlatformException(
        signInFailureMessage(e.code, '${e.message} ${e.details}', failure),
      );
    } on Object catch (e) {
      // The plugin or Android failed outside its own error codes. Show what it said, so it can be fixed, and
      // let the next try initialise again.
      _ready = null;
      // The platform's own text goes to the logs, not to the learner.
      debugPrint('sign-in sheet failed: ${e.runtimeType}');
      throw SignInPlatformException(failure);
    }
  }

  @override
  Future<String?> googleIdToken() => _guard(() async {
    final credential = await _manager.saveGoogleCredential(useButtonFlow: true);
    return credential?.idToken;
  }, 'Google sign-in did not open. Please try again.');

  @override
  Future<Map<String, dynamic>?> createPasskey(Map<String, dynamic> options) =>
      _guard(() async {
        final credential = await _manager.savePasskeyCredentials(
          request: CredentialCreationOptions.fromJson(_withTypes(options)),
        );
        return _clean(credential.toJson());
      }, 'This phone could not create a passkey. Please try again.');

  @override
  Future<Map<String, dynamic>?> getPasskey(
    Map<String, dynamic> options,
  ) => _guard(
    () async {
      final credentials = await _manager.getCredentials(
        passKeyOption: CredentialLoginOptions.fromJson(_withTypes(options)),
      );
      final credential = credentials.publicKeyCredential;
      return credential == null ? null : _clean(credential.toJson());
    },
    'The passkey sign-in did not work. Please try again or use your password.',
  );
}

/// Newer WebAuthn servers leave out `type` on credential descriptors and `displayName` on the user; the plugin's
/// parser reads both as required text and throws on null. Fill them in.
Map<String, dynamic> _withTypes(Map<String, dynamic> options) {
  List<Object?>? typed(Object? list) => list is List
      ? [
          for (final e in list)
            e is Map ? {'type': 'public-key', ...e.cast<String, dynamic>()} : e,
        ]
      : null;
  final out = Map<String, dynamic>.from(options);
  for (final key in const ['excludeCredentials', 'allowCredentials']) {
    final fixed = typed(out[key]);
    if (fixed != null) out[key] = fixed;
  }
  // Google's FIDO service throws "Attachment null not supported" when the field is missing from the creation
  // options. Passkeys here live on the phone, so say so.
  final selection = out['authenticatorSelection'];
  if (selection is Map) {
    final sel = selection.cast<String, dynamic>();
    out['authenticatorSelection'] = {
      ...sel,
      'authenticatorAttachment': sel['authenticatorAttachment'] ?? 'platform',
    };
  }
  final user = out['user'];
  if (user is Map) {
    final u = user.cast<String, dynamic>();
    out['user'] = {...u, 'displayName': u['displayName'] ?? u['name'] ?? ''};
  }
  return out;
}

/// The plugin writes `null` for fields it does not have; the server's WebAuthn checks expect them absent, and
/// `clientExtensionResults` to be an object.
Map<String, dynamic> _clean(Map<String, dynamic> json) {
  Object? strip(Object? v) => switch (v) {
    final Map<String, dynamic> m => {
      for (final e in m.entries)
        if (e.value != null) e.key: strip(e.value),
    },
    final List<Object?> l => [for (final x in l) strip(x)],
    _ => v,
  };
  final out = strip(json)! as Map<String, dynamic>;
  out['clientExtensionResults'] ??= <String, dynamic>{};
  out['type'] ??= 'public-key';
  return out;
}

/// The Android API level, asked once from MainActivity. Null off Android or when the app cannot tell.
final androidSdkProvider = FutureProvider<int?>((ref) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    return await const MethodChannel(
      'heymey/device',
    ).invokeMethod<int>('sdkInt');
  } on Exception {
    return null;
  }
});

final signInPlatformProvider = Provider<SignInPlatform>(
  (ref) =>
      CredentialManagerSignIn(androidSdk: ref.watch(androidSdkProvider).value),
);
