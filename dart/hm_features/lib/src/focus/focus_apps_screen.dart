// Choose the apps that stay closed during focus (CLAUDE.md 10a, item 10). Installed apps show their real icons and
// are sorted into Social, Games, Video, Shopping, Chat and Other. Essential apps are listed as always open.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import 'focus_apps.dart';
import 'focus_blocker.dart';
import 'focus_permissions.dart';

/// The apps screen behind "Choose apps to block". The block list stays on this phone.
class AllowedAppsScreen extends ConsumerStatefulWidget {
  const AllowedAppsScreen({super.key});
  @override
  ConsumerState<AllowedAppsScreen> createState() => _AllowedAppsScreenState();
}

/// One row of the lazy list.
sealed class _Row {
  const _Row();
}

class _Header extends _Row {
  const _Header(this.group, this.blockedCount);
  final AppGroup group;
  final int blockedCount;
}

class _App extends _Row {
  const _App(this.app, {required this.essential});
  final InstalledApp app;
  final bool essential;
}

class _AllowedAppsScreenState extends ConsumerState<AllowedAppsScreen>
    with WidgetsBindingObserver {
  String _q = '';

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
    // Back from Settings or the app store: permissions or installed apps may have changed.
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(blockingReadinessProvider);
      ref.invalidate(installedAppsProvider);
    }
  }

  Future<void> _save(Set<String> blocked, List<InstalledApp> apps) async {
    final prefs = ref.read(focusPrefsProvider).value ?? FocusPrefs.empty;
    final installed = {for (final a in apps) a.package};
    await ref
        .read(focusPrefsProvider.notifier)
        .save(
          prefs.copyWith(
            blocked: (blocked.intersection(installed).toList()..sort()),
          ),
        );
  }

  Future<void> _fixPermission(BlockingReadiness r) async {
    await explainFocusPermission(
      context,
      r.usageAccess ? FocusPermission.overlay : FocusPermission.usageAccess,
    );
    ref.invalidate(blockingReadinessProvider);
  }

  @override
  Widget build(BuildContext context) {
    final blocker = ref.watch(focusBlockerProvider);
    final reason = blockingUnavailableReason(
      supported: blocker.isSupported,
      platform: defaultTargetPlatform,
    );
    if (reason != null) {
      return HmScreen(
        title: 'Apps during focus',
        body: HmEmptyView(
          key: const Key('apps-unsupported'),
          title: reason.title,
          message: reason.message,
        ),
      );
    }
    final apps = ref.watch(installedAppsProvider);
    final known = ref.watch(distractingAppsProvider);
    return HmScreen(
      title: 'Apps during focus',
      body: apps.hasError && !apps.hasValue
          ? HmErrorView(
              key: const Key('apps-error'),
              message:
                  'HeyMey could not read the apps on this phone. Try again, or restart the app.',
              onRetry: () => ref.invalidate(installedAppsProvider),
            )
          : !apps.hasValue || (known.isLoading && !known.hasValue)
          ? const HmLoadingView(label: 'Finding your apps')
          // Without the list (offline, never fetched) Android's own categories still sort the apps.
          : _list(context, apps.requireValue, known.value ?? const {}),
    );
  }

  Widget _list(
    BuildContext context,
    List<InstalledApp> apps,
    Map<String, DistractingEntry> known,
  ) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final prefs = ref.watch(focusPrefsProvider).value ?? FocusPrefs.empty;
    final readiness = ref.watch(blockingReadinessProvider).value;
    final blocked = effectiveBlocked(prefs, apps, known);
    final distracting = allDistracting(apps, known);
    final q = _q.trim().toLowerCase();
    final shown = [
      for (final a in apps)
        if (q.isEmpty || a.label.toLowerCase().contains(q)) a,
    ];
    final rows = <_Row>[
      for (final g in groupApps(shown, known)) ...[
        _Header(g, g.apps.where((a) => blocked.contains(a.package)).length),
        for (final a in g.apps) _App(a, essential: g.category == null),
      ],
    ];

    void toggle(String package, bool on) {
      final next = {...blocked};
      on ? next.add(package) : next.remove(package);
      _save(next, apps);
    }

    final top = <Widget>[
      _Summary(
        blocked: blocked.length,
        allDistractingOn: distracting.every(blocked.contains),
        canBlockAll: distracting.isNotEmpty,
        onBlockAll: () => _save({...blocked, ...distracting}, apps),
        onUnblockAll: blocked.isEmpty ? null : () => _save(const {}, apps),
      ),
      if (readiness != null && !(readiness.usageAccess && readiness.overlay))
        Padding(
          padding: const EdgeInsets.only(top: HmSpace.md),
          child: HmCard(
            key: const Key('apps-permission'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Blocking is not ready yet',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  !readiness.usageAccess
                      ? 'Your choices are saved. HeyMey also needs Usage Access to see which app is open.'
                      : 'Your choices are saved. HeyMey also needs "Display over other apps" to bring you back.',
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
                const SizedBox(height: HmSpace.sm),
                TextButton(
                  key: const Key('apps-permission-fix'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => _fixPermission(readiness),
                  child: const Text('Turn on permission'),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: HmSpace.md),
      TextField(
        key: const Key('allow-search'),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search_rounded),
          labelText: 'Search apps',
        ),
        onChanged: (v) => setState(() => _q = v),
      ),
      if (shown.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: HmSpace.lg),
          child: Text(
            apps.isEmpty
                ? 'No apps found on this phone.'
                : 'No apps match "${_q.trim()}".',
            key: const Key('apps-none'),
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
        ),
    ];

    return ListView.builder(
      key: const Key('apps-list'),
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.md,
        HmSpace.lg,
        HmSpace.xxl,
      ),
      itemCount: 1 + rows.length,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: top,
          );
        }
        return switch (rows[i - 1]) {
          _Header(:final group, :final blockedCount) => _GroupHeader(
            group: group,
            blockedCount: blockedCount,
            onAll: group.category == null
                ? null
                : (on) {
                    final next = {...blocked};
                    for (final a in group.apps) {
                      on ? next.add(a.package) : next.remove(a.package);
                    }
                    _save(next, apps);
                  },
          ),
          _App(:final app, :final essential) => _AppTile(
            app: app,
            essential: essential,
            blocked: blocked.contains(app.package),
            onChanged: (on) => toggle(app.package, on),
          ),
        };
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.blocked,
    required this.allDistractingOn,
    required this.canBlockAll,
    required this.onBlockAll,
    required this.onUnblockAll,
  });
  final int blocked;
  final bool allDistractingOn;
  final bool canBlockAll;
  final VoidCallback onBlockAll;
  final VoidCallback? onUnblockAll;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return HmCard(
      key: const Key('apps-summary'),
      highlighted: blocked > 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              blocked == 0
                  ? 'No apps blocked'
                  : '$blocked ${blocked == 1 ? 'app' : 'apps'} blocked',
              key: const Key('apps-count'),
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: HmSpace.xs),
          Text(
            'They close when you start a focus session and open again when it ends. '
            'Calls, messages, maps and payment apps always stay open. This list stays on this phone.',
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: HmSpace.md),
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                key: const Key('apps-block-all'),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: canBlockAll && !allDistractingOn ? onBlockAll : null,
                icon: const Icon(Icons.block_rounded),
                label: Text(
                  allDistractingOn && canBlockAll
                      ? 'Distracting apps blocked'
                      : 'Block all distracting',
                ),
              ),
              TextButton(
                key: const Key('apps-unblock-all'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: onUnblockAll,
                child: const Text('Unblock all'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.group,
    required this.blockedCount,
    required this.onAll,
  });
  final AppGroup group;
  final int blockedCount;
  final ValueChanged<bool>? onAll;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final c = group.category;
    final total = group.apps.length;
    final all = blockedCount == total;
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.xl, bottom: HmSpace.xs),
      child: Row(
        children: [
          Icon(
            c?.icon ?? Icons.lock_outline_rounded,
            size: 20,
            color: p.textMuted,
          ),
          const SizedBox(width: HmSpace.sm),
          Expanded(
            child: Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  text: c?.label ?? 'Always open',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  children: [
                    TextSpan(
                      text: c == null
                          ? '  Phone, messages, maps, payments'
                          : '  $blockedCount of $total blocked',
                      style: text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
                key: Key('apps-group-${c?.name ?? 'essential'}'),
              ),
            ),
          ),
          if (onAll case final set?)
            TextButton(
              key: Key('apps-group-toggle-${c!.name}'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => set(!all),
              child: Text(
                all ? 'Unblock all' : 'Block all',
                semanticsLabel: all
                    ? 'Unblock all ${c.label} apps'
                    : 'Block all ${c.label} apps',
              ),
            ),
        ],
      ),
    );
  }
}

class _AppTile extends StatelessWidget {
  const _AppTile({
    required this.app,
    required this.essential,
    required this.blocked,
    required this.onChanged,
  });
  final InstalledApp app;
  final bool essential;
  final bool blocked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    if (essential) {
      return ListTile(
        key: Key('block-${app.package}'),
        contentPadding: EdgeInsets.zero,
        minTileHeight: 56,
        leading: AppIconImage(package: app.package, label: app.label),
        title: Text(app.label),
        trailing: Icon(
          Icons.lock_outline_rounded,
          color: p.textMuted,
          semanticLabel: 'Always open',
        ),
      );
    }
    return SwitchListTile(
      key: Key('block-${app.package}'),
      contentPadding: EdgeInsets.zero,
      secondary: AppIconImage(package: app.package, label: app.label),
      title: Text(app.label),
      subtitle: blocked
          ? Text('Closed during focus', style: TextStyle(color: p.textMuted))
          : null,
      value: blocked,
      onChanged: onChanged,
    );
  }
}

/// The app's real icon from the phone, with its first letter while it loads or when there is none.
class AppIconImage extends ConsumerStatefulWidget {
  const AppIconImage({
    super.key,
    required this.package,
    required this.label,
    this.size = 40,
  });
  final String package;
  final String label;
  final double size;

  @override
  ConsumerState<AppIconImage> createState() => _AppIconImageState();
}

class _AppIconImageState extends ConsumerState<AppIconImage> {
  late Future<Uint8List?> _icon;

  @override
  void initState() {
    super.initState();
    _icon = ref.read(appIconCacheProvider).of(widget.package);
  }

  @override
  void didUpdateWidget(AppIconImage old) {
    super.didUpdateWidget(old);
    if (old.package != widget.package) {
      _icon = ref.read(appIconCacheProvider).of(widget.package);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final s = widget.size;
    final px = (s * MediaQuery.devicePixelRatioOf(context)).round();
    final letter = Container(
      width: s,
      height: s,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(HmRadius.sm),
      ),
      child: Text(
        widget.label.isEmpty ? '?' : widget.label.characters.first,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(color: p.textMuted),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: s,
        child: FutureBuilder<Uint8List?>(
          future: _icon,
          builder: (context, snap) => switch (snap.data) {
            final bytes? when bytes.isNotEmpty => Image.memory(
              bytes,
              width: s,
              height: s,
              cacheWidth: px,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => letter,
            ),
            _ => letter,
          },
        ),
      ),
    );
  }
}
