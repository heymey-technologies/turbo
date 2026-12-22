// Permission explainers for app blocking (Phase 5, plan V2 Permissions table): the reason first, on its own
// screen, then the system settings page. Coming back to HeyMey checks again and closes the screen once granted.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import 'focus_blocker.dart';

enum FocusPermission { usageAccess, overlay }

/// What each permission is for, in plain words. Shown before the system page opens.
class FocusPermissionCopy {
  const FocusPermissionCopy({
    required this.title,
    required this.why,
    required this.sees,
    required this.neverDoes,
    required this.steps,
  });
  final String title;
  final String why;
  final String sees;
  final String neverDoes;
  final List<String> steps;

  static FocusPermissionCopy of(FocusPermission p) => switch (p) {
    FocusPermission.usageAccess => const FocusPermissionCopy(
      title: 'Let HeyMey see which app is open',
      why:
          'To keep other apps closed during a focus session, HeyMey needs to know when one opens.',
      sees:
          'Only the name of the app on screen, and only while a session runs.',
      neverDoes:
          'HeyMey never reads what is inside other apps, and this list never leaves your phone.',
      steps: [
        'Tap Open settings.',
        'Find HeyMey in the list and tap it.',
        'Turn on "Permit usage access", then come back.',
      ],
    ),
    FocusPermission.overlay => const FocusPermissionCopy(
      title: 'Let HeyMey bring you back',
      why:
          'When a blocked app opens during a session, HeyMey shows itself on top so you can return to your study.',
      sees: 'Nothing new. This only lets HeyMey appear over other apps.',
      neverDoes:
          'HeyMey never draws over other apps outside a focus session you started.',
      steps: [
        'Tap Open settings.',
        'Turn on "Allow display over other apps" for HeyMey.',
        'Come back to HeyMey.',
      ],
    ),
  };
}

/// Shows the explainer for [permission]. True when the permission is on when the screen closes.
Future<bool> explainFocusPermission(
  BuildContext context,
  FocusPermission permission,
) async =>
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FocusPermissionScreen(permission: permission),
      ),
    ) ??
    false;

class FocusPermissionScreen extends ConsumerStatefulWidget {
  const FocusPermissionScreen({super.key, required this.permission});
  final FocusPermission permission;

  @override
  ConsumerState<FocusPermissionScreen> createState() =>
      _FocusPermissionScreenState();
}

class _FocusPermissionScreenState extends ConsumerState<FocusPermissionScreen>
    with WidgetsBindingObserver {
  bool _sentToSettings = false;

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

  Future<bool> _granted() {
    final b = ref.read(focusBlockerProvider);
    return widget.permission == FocusPermission.usageAccess
        ? b.hasUsageAccess()
        : b.canDrawOverlays();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !_sentToSettings) return;
    _granted().then((ok) {
      if (ok && mounted) Navigator.of(context).pop(true);
    });
  }

  Future<void> _open() async {
    final b = ref.read(focusBlockerProvider);
    _sentToSettings = true;
    widget.permission == FocusPermission.usageAccess
        ? await b.openUsageAccess()
        : await b.openOverlaySettings();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final c = FocusPermissionCopy.of(widget.permission);
    Widget point(IconData icon, String s, Color color) => Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: HmSpace.md),
          Expanded(child: Text(s, style: text.bodyLarge)),
        ],
      ),
    );
    return HmScreen(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            const Center(
              child: ExcludeSemantics(child: HmMey(HmPic.meyThink, size: 96)),
            ),
            const SizedBox(height: HmSpace.lg),
            Semantics(
              header: true,
              child: Text(
                c.title,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: HmSpace.md),
            Text(c.why, style: text.bodyLarge),
            const SizedBox(height: HmSpace.lg),
            point(Icons.visibility_outlined, c.sees, p.primaryText),
            point(Icons.shield_outlined, c.neverDoes, p.success),
            const SizedBox(height: HmSpace.sm),
            HmCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How to turn it on',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: HmSpace.sm),
                  for (final (i, s) in c.steps.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: HmSpace.xs),
                      child: Text('${i + 1}. $s', style: text.bodyMedium),
                    ),
                ],
              ),
            ),
            const SizedBox(height: HmSpace.xl),
            HmPrimaryButton(
              key: const Key('focus-perm-open'),
              label: 'Open settings',
              icon: Icons.open_in_new_rounded,
              onPressed: _open,
            ),
            const SizedBox(height: HmSpace.sm),
            HmSecondaryButton(
              key: const Key('focus-perm-not-now'),
              label: 'Not now',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

/// Live permission state, checked again whenever HeyMey comes back to the front.
typedef BlockingReadiness = ({bool usageAccess, bool overlay});

final blockingReadinessProvider = FutureProvider.autoDispose<BlockingReadiness>(
  (ref) async {
    final b = ref.watch(focusBlockerProvider);
    if (!b.isSupported) return (usageAccess: false, overlay: false);
    return (
      usageAccess: await b.hasUsageAccess(),
      overlay: await b.canDrawOverlays(),
    );
  },
);

/// The Study Timer's blocking card: says plainly whether blocking is on, what is still needed, and the apps to block.
class FocusBlockingCard extends ConsumerStatefulWidget {
  const FocusBlockingCard({super.key, required this.onOpenAllowedApps});
  final VoidCallback onOpenAllowedApps;

  @override
  ConsumerState<FocusBlockingCard> createState() => _FocusBlockingCardState();
}

class _FocusBlockingCardState extends ConsumerState<FocusBlockingCard>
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
      ref.invalidate(blockingReadinessProvider);
    }
  }

  Future<void> _fix(BlockingReadiness r) async {
    if (!r.usageAccess) {
      await explainFocusPermission(context, FocusPermission.usageAccess);
    } else if (!r.overlay) {
      await explainFocusPermission(context, FocusPermission.overlay);
    }
    ref.invalidate(blockingReadinessProvider);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final prefs = ref.watch(focusPrefsProvider).value ?? FocusPrefs.empty;
    final r =
        ref.watch(blockingReadinessProvider).value ??
        (usageAccess: false, overlay: false);
    final ready = r.usageAccess && r.overlay;
    final on = prefs.blockApps && ready;
    final status = !prefs.blockApps
        ? 'Blocking is off'
        : ready
        ? 'Blocking is on'
        : 'Blocking needs a permission';
    final detail = !prefs.blockApps
        ? 'Other apps stay open during focus.'
        : ready
        ? switch (prefs.blocked?.length) {
            null =>
              'Social, games, video and shopping apps stay closed during focus. Calls and messages stay open.',
            0 => 'No apps chosen yet. Choose the apps to close during focus.',
            final n =>
              '$n ${n == 1 ? 'app stays' : 'apps stay'} closed during focus. Calls and messages stay open.',
          }
        : !r.usageAccess
        ? 'Turn on Usage Access so HeyMey can see which app is open.'
        : 'Turn on "Display over other apps" so HeyMey can bring you back.';
    return HmCard(
      key: const Key('focus-blocking-card'),
      highlighted: on,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                on ? Icons.lock_rounded : Icons.lock_open_rounded,
                color: on ? p.success : p.textMuted,
              ),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    status,
                    key: const Key('focus-blocking-status'),
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              Switch(
                key: const Key('focus-block'),
                value: prefs.blockApps,
                onChanged: (v) async {
                  await ref
                      .read(focusPrefsProvider.notifier)
                      .save(prefs.copyWith(blockApps: v));
                  if (v && !ready) await _fix(r);
                },
              ),
            ],
          ),
          const SizedBox(height: HmSpace.xs),
          Text(detail, style: text.bodyMedium?.copyWith(color: p.textMuted)),
          const SizedBox(height: HmSpace.xs),
          Wrap(
            spacing: HmSpace.sm,
            children: [
              if (prefs.blockApps && !ready)
                TextButton(
                  key: const Key('focus-block-fix'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => _fix(r),
                  child: const Text('Turn on permission'),
                ),
              TextButton.icon(
                key: const Key('focus-allowed-apps'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.apps_rounded),
                label: const Text('Choose apps to block'),
                onPressed: widget.onOpenAllowedApps,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
