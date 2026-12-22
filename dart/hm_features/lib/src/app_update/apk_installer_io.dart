import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'apk_installer.dart';

ApkInstaller createApkInstaller() => AndroidApkInstaller();

/// Talks to MainActivity over "app.heymey/installer": where to save, whether installing is allowed, the settings page
/// and the install screen itself (through a FileProvider, so no storage permission is needed).
class AndroidApkInstaller implements ApkInstaller {
  AndroidApkInstaller({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('app.heymey/installer');

  final MethodChannel _channel;

  /// An APK is tens of MB; anything under this is an error page or a cut-off download.
  static const _minBytes = 1024 * 1024;

  @override
  bool get supported => !kIsWeb && Platform.isAndroid;

  @override
  Future<bool> canInstall() async =>
      (await _channel.invokeMethod<bool>('canInstall')) ?? false;

  @override
  Future<void> openInstallSettings() async {
    await _channel.invokeMethod<bool>('openInstallSettings');
  }

  @override
  Future<String> download(
    String url, {
    required void Function(int received, int total) onProgress,
    required bool Function() isCancelled,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      throw const ApkDownloadException(
        'The update link is not valid. Please try again later.',
      );
    }
    final dirPath = await _channel.invokeMethod<String>('updateDir');
    if (dirPath == null) {
      throw const ApkDownloadException('There is no room to save the update.');
    }
    final dir = Directory(dirPath)..createSync(recursive: true);
    // Older downloads are no use any more.
    for (final f in dir.listSync()) {
      if (f is File) {
        try {
          f.deleteSync();
        } on FileSystemException {
          // Still open somewhere: the new file gets its own name.
        }
      }
    }
    final part = File('${dir.path}/heymey-update.apk.part');
    final done = File('${dir.path}/heymey-update.apk');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..userAgent = 'HeyMey-app-update';
    IOSink? sink;
    try {
      final request = await client.getUrl(uri);
      final response = await request.close().timeout(
        const Duration(seconds: 30),
      );
      if (response.statusCode != 200) {
        throw const ApkDownloadException(
          'The update is not available right now. Please try again in a few minutes.',
        );
      }
      final total = response.contentLength;
      sink = part.openWrite();
      var received = 0;
      onProgress(0, total);
      await for (final chunk in response.timeout(const Duration(seconds: 30))) {
        if (isCancelled()) {
          throw const ApkDownloadException('Cancelled.', cancelled: true);
        }
        sink.add(chunk);
        received += chunk.length;
        onProgress(received, total);
      }
      await sink.flush();
      await sink.close();
      sink = null;
      if (received < _minBytes || (total > 0 && received != total)) {
        throw const ApkDownloadException(
          'The download did not finish. Check your connection and try again.',
        );
      }
      if (await _looksLikeApk(part) == false) {
        throw const ApkDownloadException(
          'The downloaded file is not a valid update. Please try again.',
        );
      }
      if (done.existsSync()) done.deleteSync();
      await part.rename(done.path);
      return done.path;
    } on ApkDownloadException {
      rethrow;
    } on TimeoutException {
      throw const ApkDownloadException(
        'The connection is too slow. Check your network and try again.',
      );
    } on SocketException {
      throw const ApkDownloadException(
        'No internet connection. Connect and try again.',
      );
    } on HandshakeException {
      throw const ApkDownloadException(
        'A secure connection could not be made. Try another network.',
      );
    } on FileSystemException {
      throw const ApkDownloadException(
        'There is not enough storage to save the update. Free some space and try again.',
      );
    } finally {
      client.close(force: true);
      try {
        await sink?.close();
      } on Object {
        // Already closed or failed; the partial file is replaced next time.
      }
      if (part.existsSync() && !done.existsSync()) {
        try {
          part.deleteSync();
        } on FileSystemException {
          // Ignored: the next download clears the folder.
        }
      }
    }
  }

  /// An APK is a zip file: it starts with "PK".
  Future<bool> _looksLikeApk(File f) async {
    final head = await f
        .openRead(0, 4)
        .fold<List<int>>(<int>[], (a, b) => a..addAll(b));
    return head.length >= 4 &&
        head[0] == 0x50 &&
        head[1] == 0x4B &&
        head[2] == 0x03 &&
        head[3] == 0x04;
  }

  @override
  Future<void> install(String path) async {
    await _channel.invokeMethod<bool>('install', {'path': path});
  }
}
