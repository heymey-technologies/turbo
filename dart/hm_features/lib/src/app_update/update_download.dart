import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'apk_installer.dart';

/// The in-app installer. Overridden in tests; the real one only works on the sideload Android build.
final apkInstallerProvider = Provider<ApkInstaller>(
  (ref) => createApkInstaller(),
);

enum UpdateStage {
  /// Nothing started yet.
  idle,
  downloading,

  /// Downloaded; Android has not been allowed to install yet ("Allow from this source").
  needsPermission,

  /// Android's install screen is open or was just closed.
  installing,
  failed,
}

@immutable
class UpdateDownload {
  const UpdateDownload({
    this.stage = UpdateStage.idle,
    this.received = 0,
    this.total = -1,
    this.path,
    this.message,
  });

  final UpdateStage stage;
  final int received;
  final int total;

  /// The downloaded file, once it is complete.
  final String? path;
  final String? message;

  /// 0..1, or null while the size is not known.
  double? get fraction =>
      total > 0 ? (received / total).clamp(0.0, 1.0).toDouble() : null;

  UpdateDownload copy({
    UpdateStage? stage,
    int? received,
    int? total,
    String? path,
    String? message,
  }) => UpdateDownload(
    stage: stage ?? this.stage,
    received: received ?? this.received,
    total: total ?? this.total,
    path: path ?? this.path,
    message: message,
  );
}

/// Download, ask for the one-time install permission, open Android's installer. One download at a time; closing the
/// sheet does not stop it.
class UpdateDownloadController extends Notifier<UpdateDownload> {
  bool _cancel = false;

  @override
  UpdateDownload build() => const UpdateDownload();

  ApkInstaller get _installer => ref.read(apkInstallerProvider);

  /// Starts the download, or just installs again when the file is already here.
  Future<void> start(String url) async {
    if (state.stage == UpdateStage.downloading) return;
    final have = state.path;
    if (have != null) {
      await _install(have);
      return;
    }
    _cancel = false;
    state = const UpdateDownload(stage: UpdateStage.downloading);
    try {
      final path = await _installer.download(
        url,
        isCancelled: () => _cancel,
        onProgress: (received, total) {
          if (!ref.mounted) return;
          state = state.copy(
            stage: UpdateStage.downloading,
            received: received,
            total: total,
          );
        },
      );
      if (!ref.mounted) return;
      await _install(path);
    } on ApkDownloadException catch (e) {
      if (!ref.mounted) return;
      state = e.cancelled
          ? const UpdateDownload()
          : UpdateDownload(stage: UpdateStage.failed, message: e.message);
    } on Object {
      if (!ref.mounted) return;
      state = const UpdateDownload(
        stage: UpdateStage.failed,
        message: 'The update could not be downloaded. Please try again.',
      );
    }
  }

  Future<void> _install(String path) async {
    try {
      if (!await _installer.canInstall()) {
        state = UpdateDownload(
          stage: UpdateStage.needsPermission,
          path: path,
          received: state.received,
          total: state.total,
        );
        return;
      }
      state = UpdateDownload(
        stage: UpdateStage.installing,
        path: path,
        received: state.received,
        total: state.total,
      );
      await _installer.install(path);
    } on Object {
      if (!ref.mounted) return;
      state = UpdateDownload(
        stage: UpdateStage.failed,
        path: path,
        message:
            'Android could not open the installer. Tap Try again, or download the update from heymey.app.',
      );
    }
  }

  /// Opens "Allow from this source". The app calls [resume] when the learner comes back.
  Future<void> openPermissionSettings() => _installer.openInstallSettings();

  /// The app is in front again: if the learner allowed installs meanwhile, carry on without another tap.
  Future<void> resume() async {
    final path = state.path;
    if (state.stage != UpdateStage.needsPermission || path == null) return;
    if (await _installer.canInstall()) await _install(path);
  }

  void cancel() => _cancel = true;
}

final updateDownloadProvider =
    NotifierProvider<UpdateDownloadController, UpdateDownload>(
      UpdateDownloadController.new,
    );
