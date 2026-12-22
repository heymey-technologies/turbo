import 'apk_installer_stub.dart'
    if (dart.library.io) 'apk_installer_io.dart'
    as impl;

/// Downloads the update APK into the app's own storage and hands it to Android's installer, so the learner never
/// leaves HeyMey for a browser. Only the sideload Android build uses it; Play builds use Google Play's update screen
/// and everything else has no installer ([supported] is false).
abstract interface class ApkInstaller {
  /// True on the Android app only.
  bool get supported;

  /// May HeyMey ask Android to install an APK? On Android 8+ the learner must switch on "Allow from this source" once.
  Future<bool> canInstall();

  /// Opens the system page where that switch lives.
  Future<void> openInstallSettings();

  /// Downloads [url] and returns the saved file's path. [onProgress] gets bytes received and the total (-1 when the
  /// server does not say). Throws [ApkDownloadException] with a plain-English reason; stops with the same exception
  /// (cancelled) when [isCancelled] turns true.
  Future<String> download(
    String url, {
    required void Function(int received, int total) onProgress,
    required bool Function() isCancelled,
  });

  /// Opens Android's install screen for the downloaded file.
  Future<void> install(String path);
}

class ApkDownloadException implements Exception {
  const ApkDownloadException(this.message, {this.cancelled = false});

  final String message;
  final bool cancelled;

  @override
  String toString() => message;
}

ApkInstaller createApkInstaller() => impl.createApkInstaller();
