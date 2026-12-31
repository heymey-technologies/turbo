// Ops: Paper sources. The official sites the papers service crawls. Turn one on or off, see how its last crawl went and
// whether robots.txt allowed it, how much it has found, and queue a crawl of one source now. Every change is audited.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

final paperSourcesProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskPaperSources(),
);

const _statusWords = {
  'ok': ('Crawled fine', DeskColors.success),
  'partial': ('Partly crawled', DeskColors.warning),
  'skipped_by_robots': ('Blocked by robots.txt', DeskColors.warning),
  'failed': ('Failed', DeskColors.danger),
};

const _robotsWords = {
  'allowed': 'allowed',
  'no_robots_file': 'no robots file',
  'refused_403': 'refused (403)',
  'unreachable': 'unreachable',
};

String _when(Object? iso) {
  final t = DateTime.tryParse('$iso')?.toLocal();
  if (t == null) return 'never';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}

class PaperSourcesScreen extends ConsumerWidget {
  const PaperSourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(paperSourcesProvider);
    final items = [
      for (final i in (data.value?['items'] as List? ?? const []))
        Map<String, dynamic>.from(i as Map),
    ];
    int sum(String k) =>
        items.fold(0, (a, i) => a + ((i[k] as num?)?.toInt() ?? 0));
    return DeskPage(
      title: 'Paper sources',
      subtitle:
          'Official exam-body sites the papers service reads. Switch a source '
          'off to stop it; run one now to look for new papers straight away. '
          'What passes the automatic checks goes live; the rest waits here.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(paperSourcesProvider),
      stats: [
        DeskStat(
          label: 'On',
          value:
              '${items.where((i) => i['enabled'] == true).length} of ${items.length}',
          icon: Icons.power_settings_new,
        ),
        DeskStat(
          label: 'Files found',
          value: '${sum('files')}',
          icon: Icons.description_outlined,
        ),
        DeskStat(
          label: 'Draft questions',
          value: '${sum('drafts')}',
          icon: Icons.quiz_outlined,
        ),
      ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(paperSourcesProvider),
          ),
          data: (_) => items.isEmpty
              ? const DeskState(message: 'No sources are set up yet.')
              : Column(
                  children: [for (final s in items) PaperSourceCard(source: s)],
                ),
        ),
      ],
    );
  }
}

/// One source. Public so tests can pump it.
class PaperSourceCard extends ConsumerStatefulWidget {
  const PaperSourceCard({super.key, required this.source});
  final Map<String, dynamic> source;

  @override
  ConsumerState<PaperSourceCard> createState() => _PaperSourceCardState();
}

class _PaperSourceCardState extends ConsumerState<PaperSourceCard> {
  bool _busy = false;
  String? _note;
  String? _error;

  Future<void> _run(Future<String?> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
      _note = null;
    });
    try {
      final note = await f();
      ref.invalidate(paperSourcesProvider);
      if (mounted) setState(() => _note = note);
    } on Object catch (e) {
      if (mounted) setState(() => _error = _err(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.source;
    final id = '${s['id']}';
    final enabled = s['enabled'] == true;
    final text = Theme.of(context).textTheme;
    final status = _statusWords['${s['lastStatus']}'];
    final robots = Map<String, dynamic>.from(
      s['robotsStatus'] as Map? ?? const {},
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DeskCard(
        title: '${s['body']}',
        subtitle:
            '$id · ${(s['hosts'] as List? ?? const []).take(2).join(', ')}',
        trailing: Switch(
          key: Key('src-switch-$id'),
          value: enabled,
          onChanged: _busy
              ? null
              : (v) => _run(() async {
                  await ref
                      .read(hmApiProvider)
                      .setDeskPaperSourceEnabled(id, v);
                  return v ? 'Switched on.' : 'Switched off.';
                }),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                DeskChip(
                  enabled ? 'On' : 'Off',
                  color: enabled ? DeskColors.success : DeskColors.muted,
                ),
                if (status != null) DeskChip(status.$1, color: status.$2),
                if (s['lastStatus'] == null)
                  const DeskChip('Not crawled yet', color: DeskColors.muted),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Last crawl: ${_when(s['lastCrawlAt'])}. '
              '${enabled ? 'Next: ${_when(s['nextCrawlAt'])}.' : ''}',
              style: text.bodyMedium,
            ),
            if (s['lastError'] != null)
              Text('Last problem: ${s['lastError']}', style: text.bodySmall),
            if (robots.isNotEmpty)
              Text(
                'robots.txt: ${robots.entries.map((e) => '${e.key} ${_robotsWords['${e.value}'] ?? e.value}').join('; ')}',
                style: text.bodySmall,
              ),
            const SizedBox(height: 6),
            Text(
              '${s['candidates']} links found · ${s['files']} files · ${s['drafts']} draft questions',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton.tonal(
                  key: Key('src-run-$id'),
                  onPressed: _busy || !enabled
                      ? null
                      : () => _run(() async {
                          final r = await ref
                              .read(hmApiProvider)
                              .runDeskPaperSource(id);
                          return r['queued'] == true
                              ? 'Crawl queued. New papers appear within a few minutes.'
                              : 'A crawl was just queued. Wait a minute before asking again.';
                        }),
                  child: Text(enabled ? 'Run now' : 'Switch on to run'),
                ),
                if (_busy)
                  const Padding(
                    padding: EdgeInsets.only(left: 12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: HmSpinner(size: 20),
                    ),
                  ),
              ],
            ),
            if (_note != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_note!, style: text.bodySmall),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
