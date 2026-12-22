import 'apk_installer.dart';

/// Web and other platforms: no in-app installer.
ApkInstaller createApkInstaller() => const _NoInstaller();

class _NoInstaller implements ApkInstaller {
  const _NoInstaller();

  @override
  bool get supported => false;

  @override
  Future<bool> canInstall() async => false;

  @override
  Future<void> openInstallSettings() async {}

  @override
  Future<String> download(
    String url, {
    required void Function(int received, int total) onProgress,
    required bool Function() isCancelled,
  }) => throw const ApkDownloadException(
    'Updates install from the app store here.',
  );

  @override
  Future<void> install(String path) async {}
}
