// Flags and switches > App updates: what Android phones are told about new versions (reworked 2026-12-03).
// GitHub APK: the newest build comes from the release the android-beta workflow publishes (heymey-latest.json);
// staff choose whether to offer it (soft update) and the oldest build that may still run (hard update).
// Google Play: staff enter the live build once Play has rolled it out, and the required build.
// Every change goes through the audited settings API; only Admins edit.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';
import 'settings_card.dart';

typedef AppUpdatesDeskApi = ({
  Future<Map<String, dynamic>> Function(String channel) version,
  Future<Map<String, dynamic>> Function() settings,
  Future<void> Function(String key, Object value) set,
});

final appUpdatesDeskApiProvider = Provider<AppUpdatesDeskApi>((ref) {
  final api = ref.watch(hmApiProvider);
  return (
    version: (channel) => api.appVersion(channel: channel),
    settings: api.listSettings,
    set: api.setSetting,
  );
});

class AppUpdatesView {
  const AppUpdatesView({
    required this.githubVersion,
    required this.githubBuild,
    required this.githubPublishedAt,
    required this.offer,
    required this.minBuild,
    required this.playLatest,
    required this.playMin,
    required this.notes,
  });

  final String githubVersion;
  final int githubBuild;
  final String? githubPublishedAt;
  final bool offer;
  final int minBuild;
  final int playLatest;
  final int playMin;
  final String notes;
}

final appUpdatesProvider = FutureProvider.autoDispose<AppUpdatesView>((
  ref,
) async {
  final api = ref.watch(appUpdatesDeskApiProvider);
  final (github, settings) = await (
    api.version('sideload'),
    api.settings(),
  ).wait;
  final values = <String, Object?>{
    for (final x in (settings['items'] as List? ?? const []))
      if (x is Map) '${x['key']}': x['value'],
  };
  int n(String key) => switch (values[key]) {
    final int v => v,
    final Object v => int.tryParse('$v') ?? 0,
    null => 0,
  };
  final name = '${github['latestVersion'] ?? ''}';
  return AppUpdatesView(
    githubVersion: name == '0.0.0' ? '' : name,
    githubBuild: github['latestBuild'] is int
        ? github['latestBuild'] as int
        : 0,
    githubPublishedAt: github['publishedAt'] as String?,
    offer:
        n('app.android.soft_update') == 1 ||
        !values.containsKey('app.android.soft_update'),
    minBuild: n('app.android.min_build'),
    playLatest: n('app.play.latest_build'),
    playMin: n('app.play.min_build'),
    notes: '${values['app.android.release_notes'] ?? ''}',
  );
});

/// "3 Dec 2026, 10:00 UTC" from an ISO time; empty when unknown.
String publishedLine(String? iso) {
  final t = iso == null ? null : DateTime.tryParse(iso)?.toUtc();
  if (t == null) return '';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  String two(int v) => v.toString().padLeft(2, '0');
  return '${t.day} ${months[t.month - 1]} ${t.year}, ${two(t.hour)}:${two(t.minute)} UTC';
}

class AppUpdatesCard extends ConsumerWidget {
  const AppUpdatesCard({super.key, required this.isAdmin});

  final bool isAdmin;

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    String key,
    Object value,
    String done,
  ) async {
    final toast = HmToast.of(context);
    try {
      await ref.read(appUpdatesDeskApiProvider).set(key, value);
      ref
        ..invalidate(appUpdatesProvider)
        ..invalidate(settingsProvider);
      toast.show(done, kind: HmToastKind.success);
    } on Object catch (e) {
      toast.show(
        e is HmApiException ? e.message : 'Could not save. Try again.',
        kind: HmToastKind.error,
      );
    }
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String body,
    required String action,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => HmDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('app-updates-confirm'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(action),
            ),
          ],
        ),
      ) ==
      true;

  Future<String?> _ask(
    BuildContext context, {
    required String title,
    required String helper,
    required String initial,
    bool number = true,
  }) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _InputDialog(
        title: title,
        helper: helper,
        initial: initial,
        number: number,
      ),
    );
    return text?.trim();
  }

  Future<void> _number(
    BuildContext context,
    WidgetRef ref, {
    required String key,
    required String title,
    required String helper,
    required int current,
  }) async {
    final text = await _ask(
      context,
      title: title,
      helper: helper,
      initial: current > 0 ? '$current' : '',
    );
    if (text == null || !context.mounted) return;
    final v = text.isEmpty ? 0 : int.tryParse(text);
    if (v == null || v < 0) {
      HmToast.of(context).show(
        'Enter a build number (whole number), or 0.',
        kind: HmToastKind.warning,
      );
      return;
    }
    await _save(context, ref, key, v, 'Saved. Phones see it within a minute.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appUpdatesProvider);
    return DeskCard(
      key: const Key('app-updates-card'),
      title: 'App updates',
      subtitle: isAdmin
          ? 'What Android phones are told when a new version is out. Changes reach phones within a minute and are '
                'recorded in the audit log.'
          : 'What Android phones are told when a new version is out. Only Admins change it.',
      child: data.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: e is HmApiException
              ? e.message
              : 'Could not load the update settings.',
          onAction: () => ref.invalidate(appUpdatesProvider),
        ),
        data: (v) => _body(context, ref, v),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, AppUpdatesView v) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: context.hm.textMuted);
    final strong = text.titleSmall?.copyWith(fontWeight: FontWeight.w800);
    final newest = v.githubBuild > 0
        ? [
            if (v.githubVersion.isNotEmpty) v.githubVersion,
            'build ${v.githubBuild}',
          ].join(' · ')
        : '';
    final published = publishedLine(v.githubPublishedAt);
    final requireNewest =
        isAdmin && v.githubBuild > 0 && v.minBuild != v.githubBuild;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('GitHub APK (heymey.app download)', style: strong),
        const SizedBox(height: HmSpace.xs),
        Text(
          newest.isEmpty
              ? 'No release found yet. The newest build shows here once the android-beta workflow publishes one.'
              : 'Newest: $newest${published.isEmpty ? '' : ', published $published'}',
          key: const Key('app-updates-newest'),
        ),
        SwitchListTile(
          key: const Key('app-updates-offer'),
          contentPadding: EdgeInsets.zero,
          value: v.offer,
          title: const Text('Offer the newest build'),
          subtitle: const Text(
            'Phones on an older build see a sheet with Mey. They can choose Later, which hides it for 3 days.',
          ),
          onChanged: isAdmin
              ? (on) => _save(
                  context,
                  ref,
                  'app.android.soft_update',
                  on ? 1 : 0,
                  on
                      ? 'Phones will be offered the newest build.'
                      : 'Phones will not be offered new builds.',
                )
              : null,
        ),
        Text(
          v.minBuild > 0
              ? 'Required: build ${v.minBuild}. Older builds are blocked until they update.'
              : 'Required: none. Every build can keep running.',
          key: const Key('app-updates-required'),
        ),
        if (v.minBuild > 0 && v.githubBuild > 0 && v.minBuild > v.githubBuild)
          Padding(
            padding: const EdgeInsets.only(top: HmSpace.xs),
            child: Text(
              'This is newer than the newest release, so phones are asked for build ${v.githubBuild} instead.',
              style: muted,
            ),
          ),
        const SizedBox(height: HmSpace.sm),
        Wrap(
          spacing: HmSpace.sm,
          runSpacing: HmSpace.sm,
          children: [
            if (requireNewest)
              FilledButton(
                key: const Key('app-updates-require'),
                onPressed: () async {
                  final ok = await _confirm(
                    context,
                    title: 'Require build ${v.githubBuild}?',
                    body:
                        'Every phone on an older GitHub build is blocked until it installs build ${v.githubBuild}. '
                        'Use this when an older version is broken or unsafe.',
                    action: 'Require it',
                  );
                  if (ok && context.mounted) {
                    await _save(
                      context,
                      ref,
                      'app.android.min_build',
                      v.githubBuild,
                      'Build ${v.githubBuild} is now required.',
                    );
                  }
                },
                child: const Text('Require the newest build'),
              ),
            if (isAdmin && v.minBuild > 0)
              OutlinedButton(
                key: const Key('app-updates-release'),
                onPressed: () => _save(
                  context,
                  ref,
                  'app.android.min_build',
                  0,
                  'No build is required now.',
                ),
                child: const Text('Stop requiring'),
              ),
          ],
        ),
        const Divider(height: HmSpace.xl * 2),
        Text('Google Play', style: strong),
        const SizedBox(height: HmSpace.xs),
        Text(
          'Enter the build number after Google Play has rolled it out. Play builds update through Google Play.',
          style: muted,
        ),
        ListTile(
          key: const Key('app-updates-play-latest'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Live build'),
          subtitle: Text(
            v.playLatest > 0
                ? 'Build ${v.playLatest}'
                : 'Not set. Play phones are offered nothing.',
          ),
          trailing: isAdmin ? const Icon(Icons.edit_outlined) : null,
          onTap: isAdmin
              ? () => _number(
                  context,
                  ref,
                  key: 'app.play.latest_build',
                  title: 'Live Play build',
                  helper:
                      'The versionCode Google Play shows for the release that is live. 0 = none.',
                  current: v.playLatest,
                )
              : null,
        ),
        ListTile(
          key: const Key('app-updates-play-min'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Required Play build'),
          subtitle: Text(
            v.playMin > 0
                ? 'Build ${v.playMin}'
                : 'None. Every Play build can keep running.',
          ),
          trailing: isAdmin ? const Icon(Icons.edit_outlined) : null,
          onTap: isAdmin
              ? () => _number(
                  context,
                  ref,
                  key: 'app.play.min_build',
                  title: 'Required Play build',
                  helper:
                      'Play builds below this must update first. 0 = none. Never above the live build.',
                  current: v.playMin,
                )
              : null,
        ),
        const Divider(height: HmSpace.xl * 2),
        Text("What's new", style: strong),
        const SizedBox(height: HmSpace.xs),
        Text(
          v.notes.trim().isEmpty ? 'Fixes and small improvements.' : v.notes,
          key: const Key('app-updates-notes'),
        ),
        if (isAdmin)
          TextButton(
            key: const Key('app-updates-notes-edit'),
            onPressed: () async {
              final text = await _ask(
                context,
                title: "What's new",
                helper:
                    'One or two plain sentences. Both update screens show it.',
                initial: v.notes,
                number: false,
              );
              if (text != null && context.mounted) {
                await _save(
                  context,
                  ref,
                  'app.android.release_notes',
                  text,
                  'Saved.',
                );
              }
            },
            child: const Text('Edit'),
          ),
      ],
    );
  }
}

/// One-field dialog. It owns its controller, so the field is never left with a disposed controller while the dialog
/// animates out.
class _InputDialog extends StatefulWidget {
  const _InputDialog({
    required this.title,
    required this.helper,
    required this.initial,
    required this.number,
  });

  final String title;
  final String helper;
  final String initial;
  final bool number;

  @override
  State<_InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<_InputDialog> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text(widget.title),
    content: TextField(
      key: const Key('app-updates-input'),
      controller: _c,
      maxLines: widget.number ? 1 : 4,
      keyboardType: widget.number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(helperText: widget.helper, helperMaxLines: 3),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('app-updates-save'),
        onPressed: () => Navigator.pop(context, _c.text),
        child: const Text('Save'),
      ),
    ],
  );
}
