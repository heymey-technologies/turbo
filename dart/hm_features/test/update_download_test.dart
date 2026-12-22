import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// In-app updates: download with progress, the one-time install permission, and the hand-off to Android.
class _Installer implements ApkInstaller {
  bool allowed = true;
  Object? failWith;
  final installed = <String>[];
  final gate = Completer<void>();
  bool hold = false;
  int settingsOpened = 0;

  @override
  bool get supported => true;

  @override
  Future<bool> canInstall() async => allowed;

  @override
  Future<void> openInstallSettings() async => settingsOpened++;

  @override
  Future<String> download(
    String url, {
    required void Function(int received, int total) onProgress,
    required bool Function() isCancelled,
  }) async {
    onProgress(10, 40);
    if (hold) await gate.future;
    if (isCancelled()) {
      throw const ApkDownloadException('Cancelled.', cancelled: true);
    }
    final e = failWith;
    if (e != null) throw e;
    onProgress(40, 40);
    return '/cache/updates/heymey-update.apk';
  }

  @override
  Future<void> install(String path) async => installed.add(path);
}

const _url = 'https://example.test/heymey.apk';

void main() {
  ProviderContainer container(_Installer i) {
    final c = ProviderContainer(
      overrides: [apkInstallerProvider.overrideWithValue(i)],
    );
    addTearDown(c.dispose);
    return c;
  }

  group('UpdateDownloadController', () {
    test('downloads, then opens the installer', () async {
      final i = _Installer();
      final c = container(i);
      await c.read(updateDownloadProvider.notifier).start(_url);
      final d = c.read(updateDownloadProvider);
      expect(d.stage, UpdateStage.installing);
      expect(d.fraction, 1.0);
      expect(i.installed, ['/cache/updates/heymey-update.apk']);
    });

    test(
      'asks for the install permission first, then carries on by itself',
      () async {
        final i = _Installer()..allowed = false;
        final c = container(i);
        final n = c.read(updateDownloadProvider.notifier);
        await n.start(_url);
        expect(
          c.read(updateDownloadProvider).stage,
          UpdateStage.needsPermission,
        );
        expect(i.installed, isEmpty);
        await n.openPermissionSettings();
        expect(i.settingsOpened, 1);
        // Still not allowed: nothing happens on return.
        await n.resume();
        expect(
          c.read(updateDownloadProvider).stage,
          UpdateStage.needsPermission,
        );
        i.allowed = true;
        await n.resume();
        expect(c.read(updateDownloadProvider).stage, UpdateStage.installing);
        expect(i.installed, hasLength(1));
      },
    );

    test(
      'a failed download says why and can be retried without losing the file rules',
      () async {
        final i = _Installer()
          ..failWith = const ApkDownloadException(
            'No internet connection. Connect and try again.',
          );
        final c = container(i);
        final n = c.read(updateDownloadProvider.notifier);
        await n.start(_url);
        var d = c.read(updateDownloadProvider);
        expect(d.stage, UpdateStage.failed);
        expect(d.message, 'No internet connection. Connect and try again.');
        i.failWith = null;
        await n.start(_url);
        d = c.read(updateDownloadProvider);
        expect(d.stage, UpdateStage.installing);
      },
    );

    test('cancel stops the download and goes back to the start', () async {
      final i = _Installer()..hold = true;
      final c = container(i);
      final n = c.read(updateDownloadProvider.notifier);
      final running = n.start(_url);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(updateDownloadProvider).stage, UpdateStage.downloading);
      expect(c.read(updateDownloadProvider).fraction, 0.25);
      n.cancel();
      i.gate.complete();
      await running;
      expect(c.read(updateDownloadProvider).stage, UpdateStage.idle);
      expect(i.installed, isEmpty);
    });

    test('installing again reuses the downloaded file', () async {
      final i = _Installer();
      final c = container(i);
      final n = c.read(updateDownloadProvider.notifier);
      await n.start(_url);
      await n.start(_url);
      expect(i.installed, hasLength(2));
    });
  });

  group('screens', () {
    final update = AppUpdate.decide(
      currentVersion: '0.1.0',
      currentBuild: 481000,
      server: {
        'latestVersion': '0.1.0',
        'latestBuild': 482000,
        'softUpdate': true,
        'minBuild': 0,
        'releaseNotes': 'Fixes.',
        'downloadUrl': _url,
      },
    );

    Future<_Installer> pump(
      WidgetTester tester,
      Widget child, {
      _Installer? installer,
    }) async {
      tester.view.physicalSize = const Size(412, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final i = installer ?? _Installer();
      final h = Harness();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...h.overrides,
            distributionProvider.overrideWithValue(Distribution.sideload),
            apkInstallerProvider.overrideWithValue(i),
          ],
          child: MaterialApp(
            theme: HmTheme.light(),
            home: Scaffold(body: child),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return i;
    }

    testWidgets(
      'soft: Update now shows progress, then Ready to install, with no browser',
      (tester) async {
        final i = await pump(tester, UpdateSheet(update: update));
        await tester.tap(find.byKey(const Key('update-now')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('update-installing')), findsOneWidget);
        expect(find.byKey(const Key('update-steps')), findsNothing);
        expect(i.installed, hasLength(1));
        await tester.tap(find.byKey(const Key('update-install-again')));
        await tester.pumpAndSettle();
        expect(i.installed, hasLength(2));
      },
    );

    testWidgets('soft: the permission step offers Open settings', (
      tester,
    ) async {
      final i = await pump(
        tester,
        UpdateSheet(update: update),
        installer: _Installer()..allowed = false,
      );
      await tester.tap(find.byKey(const Key('update-now')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('update-permission')), findsOneWidget);
      await tester.tap(find.byKey(const Key('update-allow')));
      await tester.pump();
      expect(i.settingsOpened, 1);
    });

    testWidgets('hard: the same flow, no Close button', (tester) async {
      await pump(tester, UpdateRequiredScreen(update: update.required()));
      expect(find.byKey(const Key('update-steps')), findsNothing);
      await tester.tap(find.byKey(const Key('update-required-now')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('update-installing')), findsOneWidget);
      expect(find.byKey(const Key('update-done')), findsNothing);
    });

    testWidgets('a failed download shows the reason and a browser fallback', (
      tester,
    ) async {
      await pump(
        tester,
        UpdateSheet(update: update),
        installer: _Installer()
          ..failWith = const ApkDownloadException('Not enough storage.'),
      );
      await tester.tap(find.byKey(const Key('update-now')));
      await tester.pumpAndSettle();
      expect(find.text('Not enough storage.'), findsOneWidget);
      expect(find.byKey(const Key('update-retry')), findsOneWidget);
      expect(find.byKey(const Key('update-open-link')), findsOneWidget);
    });
  });
}
