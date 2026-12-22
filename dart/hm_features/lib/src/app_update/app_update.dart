import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';

import '../common/ports.dart';
import 'install_source.dart';
import 'update_download.dart';

/// The app's Google Play listing. The Play build sends people here when Play's own update screen is unavailable.
const playListingUrl =
    'https://play.google.com/store/apps/details?id=app.heymey.heymey_mobile';

/// How "Update now" installs the new version. GitHub APK (sideload): open the download link the server gives; the
/// browser saves HeyMey.apk and Android installs it over this one. Play build: Google Play's own update screen (Play
/// In-App Updates); the Play build never downloads an APK itself (Play policy).
final updateInstallerProvider = Provider<Future<void> Function(AppUpdate)>((
  ref,
) {
  final opener = ref.watch(linkOpenerProvider);
  if (!ref.watch(updateViaPlayProvider)) {
    return (u) => opener.open(u.downloadUrl);
  }
  return (_) async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }
    } on Object {
      // Not installed by Play (internal app sharing, a test device): the listing still has the update.
    }
    await opener.open(playListingUrl);
  };
});

/// In-app updates (release 2.1 item 11; reworked 2026-12-03). Android builds carry their build number (versionCode,
/// one ever-growing counter for the GitHub APK and the Play build). On start, and when the app comes back after a
/// while, it asks the server for the newest build and the oldest build that may still run. Staff set the policy in
/// Desk (App updates); the newest GitHub build comes straight from the release CI publishes.
enum UpdateLevel { none, soft, hard }

@immutable
class AppUpdate {
  const AppUpdate({
    required this.level,
    required this.currentVersion,
    required this.currentBuild,
    required this.latestVersion,
    required this.latestBuild,
    required this.notes,
    required this.downloadUrl,
  });

  static const none = AppUpdate(
    level: UpdateLevel.none,
    currentVersion: '',
    currentBuild: 0,
    latestVersion: '',
    latestBuild: 0,
    notes: '',
    downloadUrl: '',
  );

  final UpdateLevel level;
  final String currentVersion;
  final int currentBuild;
  final String latestVersion;
  final int latestBuild;
  final String notes;
  final String downloadUrl;

  /// Pure decision, tested without a server.
  /// - A build below `minBuild` must update (hard). A build below `latestBuild` is offered it when Desk allows (soft).
  /// - Build 0 is a local or test build: never offered anything; only the legacy `minVersion` name can stop it.
  static AppUpdate decide({
    required String currentVersion,
    required int currentBuild,
    required Map<String, dynamic> server,
  }) {
    final latestBuild = _int(server['latestBuild']);
    final minBuild = _int(server['minBuild']);
    final offer = server['softUpdate'] == true;
    final minVersion = '${server['minVersion'] ?? '0.0.0'}';
    final UpdateLevel level;
    if (currentBuild > 0) {
      level = minBuild > 0 && currentBuild < minBuild
          ? UpdateLevel.hard
          : offer && latestBuild > currentBuild
          ? UpdateLevel.soft
          : UpdateLevel.none;
    } else {
      level = isVersionLower(currentVersion, minVersion)
          ? UpdateLevel.hard
          : UpdateLevel.none;
    }
    final latestName = '${server['latestVersion'] ?? ''}';
    return AppUpdate(
      level: level,
      currentVersion: currentVersion,
      currentBuild: currentBuild,
      latestVersion: latestName == '0.0.0' ? '' : latestName,
      latestBuild: latestBuild,
      notes: '${server['releaseNotes'] ?? ''}'.trim(),
      downloadUrl: '${server['downloadUrl'] ?? ''}',
    );
  }

  /// The server answered APP_UPDATE_REQUIRED (426) to a request: this build must update even if the check said less.
  AppUpdate required() => AppUpdate(
    level: UpdateLevel.hard,
    currentVersion: currentVersion,
    currentBuild: currentBuild,
    latestVersion: latestVersion,
    latestBuild: latestBuild,
    notes: notes,
    downloadUrl: downloadUrl,
  );

  /// "0.1.0 · build 482000", or the part that is known.
  static String label(String version, int build) => [
    if (version.isNotEmpty) version,
    if (build > 0) 'build $build',
  ].join(' · ');
}

int _int(Object? v) => v is int && v > 0 ? v : 0;

/// True only on the Android app. Web and iOS never show the prompt.
final updatesSupportedProvider = Provider<bool>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
);

/// The check. A failure (offline, slow, old server) means "no prompt" for now: an update check never blocks study.
/// It is an error state, not a cached "no update", so [UpdateGate] asks again on the next resume or after a short
/// wait instead of staying silent for hours.
final appUpdateProvider = FutureProvider<AppUpdate>((ref) async {
  if (!ref.watch(updatesSupportedProvider)) return AppUpdate.none;
  final config = ref.watch(apiConfigProvider);
  final play = ref.watch(updateViaPlayProvider);
  try {
    final server = await ref
        .watch(hmApiProvider)
        .appVersion(channel: play ? 'play' : 'sideload');
    return AppUpdate.decide(
      currentVersion: config.appVersion,
      currentBuild: config.appBuild,
      server: server,
    );
  } on Object {
    throw const AppUpdateCheckFailed();
  }
});

/// The update check could not reach the server. Never shown to the learner.
class AppUpdateCheckFailed implements Exception {
  const AppUpdateCheckFailed();
}

/// "Later" hides a soft update for 3 days, per build, on this phone.
class UpdateSnooze {
  UpdateSnooze(this._kv, this._now);

  static const key = 'hm.update.snooze';
  static const period = Duration(days: 3);

  final SecureKeyValue _kv;
  final DateTime Function() _now;

  Future<bool> isSnoozed(int build) async {
    final raw = await _kv.read(key);
    if (raw == null) return false;
    final parts = raw.split('|');
    if (parts.length != 2 || parts[0] != '$build') return false;
    final at = DateTime.tryParse(parts[1]);
    return at != null && _now().difference(at) < period;
  }

  Future<void> snooze(int build) =>
      _kv.write(key, '$build|${_now().toIso8601String()}');
}

final updateSnoozeProvider = Provider<UpdateSnooze>(
  (ref) =>
      UpdateSnooze(ref.watch(secureKeyValueProvider), ref.watch(clockProvider)),
);

/// Wrap the app's routes with this. A hard update replaces the app with [UpdateRequiredScreen]; a soft update opens
/// [UpdateSheet] once per build, unless the learner chose "Later" in the last 3 days. The check runs again when the
/// app comes back to the front after [recheckAfter], so a phone that stays open for days still learns of a release.
class UpdateGate extends ConsumerStatefulWidget {
  const UpdateGate({super.key, required this.child, this.navigatorKey});

  final Widget child;

  /// The router's navigator, so the sheet can open above the routes.
  final GlobalKey<NavigatorState>? navigatorKey;

  static const recheckAfter = Duration(hours: 6);

  /// A failed check is retried after 1, 2, 4 and 8 minutes while the app stays open, then on the next resume.
  static const firstRetry = Duration(minutes: 1);
  static const maxRetries = 4;

  @override
  ConsumerState<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends ConsumerState<UpdateGate>
    with WidgetsBindingObserver {
  int? _offeredBuild;
  DateTime? _checkedAt;
  Timer? _retry;
  int _failedChecks = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _retry?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (ref.read(appUpdateProvider).hasError) {
      // The last check failed: ask again now rather than wait for the 6 hour recheck.
      _retry?.cancel();
      ref.invalidate(appUpdateProvider);
      return;
    }
    final at = _checkedAt;
    final now = ref.read(clockProvider)();
    if (at != null && now.difference(at) >= UpdateGate.recheckAfter) {
      _checkedAt = now;
      ref.invalidate(appUpdateProvider);
    }
  }

  Future<void> _offer(AppUpdate u) async {
    if (await ref.read(updateSnoozeProvider).isSnoozed(u.latestBuild)) return;
    final nav = widget.navigatorKey?.currentState;
    final ctx = nav?.context ?? (mounted ? context : null);
    if (ctx == null || !ctx.mounted) return;
    final updating = await showHmSheet<bool>(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => UpdateSheet(update: u),
    );
    if (updating != true) {
      await ref.read(updateSnoozeProvider).snooze(u.latestBuild);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(appUpdateProvider);
    if (async.hasValue && _checkedAt == null) {
      _checkedAt = ref.read(clockProvider)();
    }
    if (async.hasValue) _failedChecks = 0;
    if (async.hasError && !async.isLoading && _retry == null) {
      if (_failedChecks < UpdateGate.maxRetries) {
        final wait = UpdateGate.firstRetry * (1 << _failedChecks);
        _failedChecks++;
        _retry = Timer(wait, () {
          _retry = null;
          if (mounted) ref.invalidate(appUpdateProvider);
        });
      }
    }
    var u = async.value ?? AppUpdate.none;
    if (ref.watch(updateRequiredProvider) && u.level != UpdateLevel.hard) {
      u = u.required();
    }
    if (u.level == UpdateLevel.hard) return UpdateRequiredScreen(update: u);
    if (u.level == UpdateLevel.soft && _offeredBuild != u.latestBuild) {
      _offeredBuild = u.latestBuild;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_offer(u));
      });
    }
    return widget.child;
  }
}

String _notes(AppUpdate u) =>
    u.notes.isEmpty ? 'Fixes and small improvements.' : u.notes;

/// "What's new" box shared by both screens.
class _WhatsNew extends StatelessWidget {
  const _WhatsNew(this.update);

  final AppUpdate update;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Container(
      padding: const EdgeInsets.all(HmSpace.md),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(HmRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "What's new",
            style: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.xs),
          Text(_notes(update), style: text.bodyMedium),
        ],
      ),
    );
  }
}

/// "Yours · New" line, so people can see which build they are on.
class _BuildLine extends StatelessWidget {
  const _BuildLine(this.update);

  final AppUpdate update;

  @override
  Widget build(BuildContext context) {
    final mine = AppUpdate.label(update.currentVersion, update.currentBuild);
    final next = AppUpdate.label(update.latestVersion, update.latestBuild);
    final line = [
      if (mine.isNotEmpty) 'Yours: $mine',
      if (next.isNotEmpty) 'New: $next',
    ].join('\n');
    if (line.isEmpty) return const SizedBox.shrink();
    return Text(
      line,
      key: const Key('update-builds'),
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: context.hm.textMuted),
    );
  }
}

/// The three steps after the GitHub APK download starts.
class UpdateInstallSteps extends StatelessWidget {
  const UpdateInstallSteps({super.key});

  static const steps = [
    (
      'Open the download',
      'Tap HeyMey.apk in your notifications or in the Downloads folder.',
    ),
    (
      'Allow the install if Android asks',
      'Turn on "Allow from this source" for your browser, then go back.',
    ),
    (
      'Tap Update',
      'Android installs it over this version. Your account, lamps and plan stay as they are.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    // The number badge grows with the text size, so "1" never spills out of it at 200%.
    final badge = MediaQuery.textScalerOf(context).scale(28).clamp(28.0, 64.0);
    return Column(
      key: const Key('update-steps'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (title, body)) in steps.indexed) ...[
          if (i > 0) const SizedBox(height: HmSpace.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: badge,
                height: badge,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.primary,
                  shape: BoxShape.circle,
                ),
                child: ExcludeSemantics(
                  child: Text(
                    '${i + 1}',
                    style: text.labelLarge?.copyWith(
                      color: p.onPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: HmSpace.sm),
              Expanded(
                child: Semantics(
                  label: 'Step ${i + 1}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        body,
                        style: text.bodyMedium?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

/// True when "Update now" downloads inside the app: the sideload Android build.
bool _installsInApp(WidgetRef ref) =>
    !ref.read(updateViaPlayProvider) &&
    ref.read(apkInstallerProvider).supported;

/// Progress, the one-time install permission and the install hand-off, shared by the soft sheet and the hard screen.
/// Coming back from Android's settings page carries on by itself.
class UpdateProgressPanel extends ConsumerStatefulWidget {
  const UpdateProgressPanel({super.key, required this.update, this.onClose});

  final AppUpdate update;

  /// Soft update only: closes the sheet. A hard update has nothing to close to.
  final VoidCallback? onClose;

  @override
  ConsumerState<UpdateProgressPanel> createState() =>
      _UpdateProgressPanelState();
}

class _UpdateProgressPanelState extends ConsumerState<UpdateProgressPanel>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(updateDownloadProvider.notifier).resume());
    }
  }

  void _start() => unawaited(
    ref.read(updateDownloadProvider.notifier).start(widget.update.downloadUrl),
  );

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(updateDownloadProvider);
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final title = text.titleMedium?.copyWith(fontWeight: FontWeight.w800);
    final muted = text.bodyMedium?.copyWith(color: p.textMuted);
    final hard = widget.onClose == null;
    switch (d.stage) {
      case UpdateStage.idle:
        return const SizedBox.shrink();
      case UpdateStage.downloading:
        final pct = d.fraction == null ? null : (d.fraction! * 100).round();
        final size = d.total > 0
            ? '${_mb(d.received)} of ${_mb(d.total)} MB'
            : '${_mb(d.received)} MB';
        return Column(
          key: const Key('update-progress'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Downloading the update',
                textAlign: TextAlign.center,
                style: title,
              ),
            ),
            const SizedBox(height: HmSpace.md),
            Semantics(
              label: pct == null ? 'Downloading' : 'Downloading, $pct percent',
              excludeSemantics: true,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(HmRadius.pill),
                child: LinearProgressIndicator(
                  value: d.fraction,
                  minHeight: 12,
                  backgroundColor: p.surface2,
                  color: p.primary,
                ),
              ),
            ),
            const SizedBox(height: HmSpace.sm),
            Text(
              pct == null ? size : '$pct% · $size',
              key: const Key('update-percent'),
              textAlign: TextAlign.center,
              style: muted,
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              'Keep HeyMey open. This takes a minute on most connections.',
              textAlign: TextAlign.center,
              style: muted,
            ),
            if (!hard) ...[
              const SizedBox(height: HmSpace.lg),
              HmSecondaryButton(
                key: const Key('update-cancel'),
                label: 'Cancel',
                onPressed: () {
                  ref.read(updateDownloadProvider.notifier).cancel();
                  widget.onClose?.call();
                },
              ),
            ],
          ],
        );
      case UpdateStage.needsPermission:
        return Column(
          key: const Key('update-permission'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'One quick permission',
                textAlign: TextAlign.center,
                style: title,
              ),
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              'The update is downloaded. Android needs your OK once to install it: '
              'turn on "Allow from this source", then come back. HeyMey carries on by itself.',
              textAlign: TextAlign.center,
              style: muted,
            ),
            const SizedBox(height: HmSpace.lg),
            HmPrimaryButton(
              key: const Key('update-allow'),
              label: 'Open settings',
              onPressed: () => unawaited(
                ref
                    .read(updateDownloadProvider.notifier)
                    .openPermissionSettings(),
              ),
            ),
          ],
        );
      case UpdateStage.installing:
        return Column(
          key: const Key('update-installing'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Ready to install',
                textAlign: TextAlign.center,
                style: title,
              ),
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              'Tap Install on the next screen. Your account, lamps and plan stay as they are.',
              textAlign: TextAlign.center,
              style: muted,
            ),
            const SizedBox(height: HmSpace.lg),
            HmPrimaryButton(
              key: const Key('update-install-again'),
              label: 'Install',
              onPressed: _start,
            ),
            if (!hard) ...[
              const SizedBox(height: HmSpace.sm),
              HmSecondaryButton(
                key: const Key('update-done'),
                label: 'Close',
                onPressed: widget.onClose,
              ),
            ],
          ],
        );
      case UpdateStage.failed:
        return Column(
          key: const Key('update-failed'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'The update did not finish',
                textAlign: TextAlign.center,
                style: title,
              ),
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              d.message ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: muted,
            ),
            const SizedBox(height: HmSpace.lg),
            HmPrimaryButton(
              key: const Key('update-retry'),
              label: 'Try again',
              onPressed: _start,
            ),
            const SizedBox(height: HmSpace.sm),
            HmSecondaryButton(
              key: const Key('update-open-link'),
              label: 'Download in the browser',
              onPressed: () => unawaited(
                ref.read(linkOpenerProvider).open(widget.update.downloadUrl),
              ),
            ),
            if (!hard) ...[
              const SizedBox(height: HmSpace.sm),
              HmSecondaryButton(
                key: const Key('update-close'),
                label: 'Close',
                onPressed: widget.onClose,
              ),
            ],
          ],
        );
    }
  }
}

/// Soft update: a sheet with Mey, what changed, "Update now" and "Later". On the GitHub APK, "Update now" starts the
/// download and the sheet turns into the three install steps; on the Play build it hands over to Google Play.
class UpdateSheet extends ConsumerStatefulWidget {
  const UpdateSheet({super.key, required this.update, this.started = false});

  final AppUpdate update;

  /// Opens straight on the install steps (goldens).
  final bool started;

  @override
  ConsumerState<UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends ConsumerState<UpdateSheet> {
  late bool _started = widget.started;

  /// "Update now" downloaded inside the app (sideload Android): the sheet shows progress instead of install steps.
  bool _inApp = false;

  void _update() {
    final play = ref.read(updateViaPlayProvider);
    if (_installsInApp(ref)) {
      unawaited(
        ref
            .read(updateDownloadProvider.notifier)
            .start(widget.update.downloadUrl),
      );
      setState(() => _inApp = true);
      return;
    }
    unawaited(ref.read(updateInstallerProvider)(widget.update));
    if (play) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _started = true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final title = text.titleLarge?.copyWith(fontWeight: FontWeight.w900);
    final muted = text.bodyMedium?.copyWith(color: p.textMuted);
    return SingleChildScrollView(
      key: const Key('update-sheet'),
      padding: const EdgeInsets.fromLTRB(HmSpace.xl, 0, HmSpace.xl, HmSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _inApp
            ? [
                const Center(child: HmMey(HmPic.meyThumbs, size: 96)),
                const SizedBox(height: HmSpace.md),
                UpdateProgressPanel(
                  update: widget.update,
                  onClose: () => Navigator.of(context).pop(true),
                ),
              ]
            : _started
            ? [
                const Center(child: HmMey(HmPic.meyThumbs, size: 96)),
                const SizedBox(height: HmSpace.md),
                Semantics(
                  header: true,
                  child: Text(
                    'Your download has started',
                    textAlign: TextAlign.center,
                    style: title,
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  'Three quick steps and you are on the new version.',
                  textAlign: TextAlign.center,
                  style: muted,
                ),
                const SizedBox(height: HmSpace.lg),
                const UpdateInstallSteps(),
                const SizedBox(height: HmSpace.lg),
                HmPrimaryButton(
                  key: const Key('update-done'),
                  label: 'Got it',
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: HmSpace.sm),
                HmSecondaryButton(
                  key: const Key('update-download-again'),
                  label: 'Download again',
                  onPressed: () => unawaited(
                    ref.read(updateInstallerProvider)(widget.update),
                  ),
                ),
              ]
            : [
                const Center(child: HmMey(HmPic.meyWink, size: 96)),
                const SizedBox(height: HmSpace.md),
                Semantics(
                  header: true,
                  child: Text(
                    'A new HeyMey is ready',
                    textAlign: TextAlign.center,
                    style: title,
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  'It takes about a minute. Your progress stays as it is.',
                  textAlign: TextAlign.center,
                  style: muted,
                ),
                const SizedBox(height: HmSpace.sm),
                _BuildLine(widget.update),
                const SizedBox(height: HmSpace.lg),
                _WhatsNew(widget.update),
                const SizedBox(height: HmSpace.lg),
                HmPrimaryButton(
                  key: const Key('update-now'),
                  label: ref.watch(updateViaPlayProvider)
                      ? 'Update on Google Play'
                      : 'Update now',
                  onPressed: _update,
                ),
                const SizedBox(height: HmSpace.sm),
                HmSecondaryButton(
                  key: const Key('update-later'),
                  label: 'Later',
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
      ),
    );
  }
}

/// Hard update: this build is too old to keep using. Nothing else on screen; the learner's data is safe on the
/// account. "Check again" asks the server once more, for someone who has just installed the new version or whose
/// network was down.
class UpdateRequiredScreen extends ConsumerWidget {
  const UpdateRequiredScreen({super.key, required this.update});

  final AppUpdate update;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final play = ref.watch(updateViaPlayProvider);
    final inApp = !play && ref.watch(apkInstallerProvider).supported;
    final stage = ref.watch(updateDownloadProvider).stage;
    return Scaffold(
      key: const Key('update-required'),
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HmSpace.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: HmMey(HmPic.meyHoldLamp, size: 140)),
                  const SizedBox(height: HmSpace.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      'Update HeyMey to keep studying',
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: HmSpace.sm),
                  Text(
                    'This version is too old for HeyMey now. Your lamps, plan and progress are saved on your '
                    'account, so nothing is lost when you update.',
                    textAlign: TextAlign.center,
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: HmSpace.sm),
                  _BuildLine(update),
                  const SizedBox(height: HmSpace.lg),
                  _WhatsNew(update),
                  const SizedBox(height: HmSpace.xl),
                  if (inApp && stage != UpdateStage.idle)
                    UpdateProgressPanel(update: update)
                  else ...[
                    HmPrimaryButton(
                      key: const Key('update-required-now'),
                      label: play
                          ? 'Update on Google Play'
                          : inApp
                          ? 'Update now'
                          : 'Download the update',
                      onPressed: () => inApp
                          ? unawaited(
                              ref
                                  .read(updateDownloadProvider.notifier)
                                  .start(update.downloadUrl),
                            )
                          : ref.read(updateInstallerProvider)(update),
                    ),
                    if (!play && !inApp) ...[
                      const SizedBox(height: HmSpace.xl),
                      const UpdateInstallSteps(),
                    ],
                  ],
                  const SizedBox(height: HmSpace.lg),
                  HmSecondaryButton(
                    key: const Key('update-check-again'),
                    label: 'I have updated. Check again',
                    onPressed: () {
                      ref.read(hmApiProvider).updateRequired.value = false;
                      ref.invalidate(appUpdateProvider);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
