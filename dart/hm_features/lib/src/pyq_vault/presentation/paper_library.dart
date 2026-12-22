import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../reader/reader.dart';
import '../domain/paper_taxonomy.dart';

const unavailablePaperMessage =
    'This paper is not available yet. We add papers once they are checked.';

/// Browse official papers by level, group, subject and session. A step only appears when there is a real choice,
/// so an exam with a flat list of papers goes straight to the list. Every paper opens as a PDF or downloads from
/// the official source; a missing file says so calmly instead of failing.
class PaperLibrary extends ConsumerStatefulWidget {
  const PaperLibrary({super.key, required this.papers, this.onEmptyBack});

  final List<VaultPaper> papers;

  /// Shown on the empty state as a "Back" action when the screen has somewhere to go back to.
  final VoidCallback? onEmptyBack;

  @override
  ConsumerState<PaperLibrary> createState() => _PaperLibraryState();
}

class _PaperLibraryState extends ConsumerState<PaperLibrary> {
  /// Chosen steps in order, with the value picked ('' stands for "no value in the title").
  final List<(VaultStep, String)> _picks = [];

  List<VaultPaper> get _filtered => [
    for (final p in widget.papers)
      if (_picks.every((x) => (valueFor(p, x.$1) ?? '') == x.$2)) p,
  ];

  @override
  void didUpdateWidget(PaperLibrary old) {
    super.didUpdateWidget(old);
    if (old.papers != widget.papers) _picks.clear();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.papers.isEmpty) {
      return HmEmptyView(
        key: const Key('papers-unavailable'),
        title: 'No papers here yet',
        message: unavailablePaperMessage,
        actionLabel: widget.onEmptyBack == null ? null : 'Back',
        onAction: widget.onEmptyBack,
      );
    }
    final list = _filtered;
    final step = nextStep(list, {for (final x in _picks) x.$1});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_picks.isNotEmpty)
          _Crumbs(picks: _picks, onBack: _back, onJump: _jump),
        if (step != null)
          _Choices(
            key: ValueKey('choices-${step.name}-${_picks.length}'),
            step: step,
            papers: list,
            onPick: (v) => setState(() => _picks.add((step, v))),
          )
        else
          _PaperList(papers: list, onBack: _picks.isEmpty ? null : _back),
      ],
    );
  }

  void _back() => setState(_picks.removeLast);

  void _jump(int count) =>
      setState(() => _picks.removeRange(count, _picks.length));
}

class _Crumbs extends StatelessWidget {
  const _Crumbs({
    required this.picks,
    required this.onBack,
    required this.onJump,
  });

  final List<(VaultStep, String)> picks;
  final VoidCallback onBack;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: Row(
        children: [
          IconButton(
            key: const Key('papers-back'),
            tooltip: 'Back',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Wrap(
              spacing: HmSpace.xs,
              runSpacing: HmSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < picks.length; i++)
                  ActionChip(
                    key: Key('papers-crumb-$i'),
                    label: Text(
                      picks[i].$2.isEmpty ? 'Other' : picks[i].$2,
                      style: text.labelLarge,
                    ),
                    onPressed: i == picks.length - 1
                        ? null
                        : () => onJump(i + 1),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({
    super.key,
    required this.step,
    required this.papers,
    required this.onPick,
  });

  final VaultStep step;
  final List<VaultPaper> papers;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final counts = <String, int>{};
    for (final x in papers) {
      if (x.isKey) continue;
      final v = valueFor(x, step) ?? '';
      counts[v] = (counts[v] ?? 0) + 1;
    }
    // Keys only: still list their values so a lone key stays reachable.
    for (final x in papers) {
      counts.putIfAbsent(valueFor(x, step) ?? '', () => 0);
    }
    final values = counts.keys.toList()
      ..sort(
        step == VaultStep.session
            ? (a, b) => sessionOrder(a, b)
            : (a, b) => a == ''
                  ? 1
                  : b == ''
                  ? -1
                  : a.compareTo(b),
      );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Choose a ${stepLabel(step).toLowerCase()}',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: HmSpace.sm),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 640 ? 2 : 1;
            final w = (c.maxWidth - (cols - 1) * HmSpace.sm) / cols;
            return Wrap(
              spacing: HmSpace.sm,
              runSpacing: HmSpace.sm,
              children: [
                for (final v in values)
                  SizedBox(
                    width: w,
                    child: HmCard(
                      key: Key('papers-choice-${v.isEmpty ? 'other' : v}'),
                      onTap: () => onPick(v),
                      semanticLabel:
                          '${v.isEmpty ? 'Other' : v}, ${counts[v]} papers. Opens the list.',
                      child: Row(
                        children: [
                          Icon(switch (step) {
                            VaultStep.session => Icons.event_note_rounded,
                            VaultStep.subject => Icons.menu_book_rounded,
                            VaultStep.group => Icons.folder_open_rounded,
                            VaultStep.level => Icons.stacked_bar_chart_rounded,
                          }, color: p.primaryText),
                          const SizedBox(width: HmSpace.md),
                          Expanded(
                            child: Text(
                              v.isEmpty ? 'Other' : v,
                              style: text.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '${counts[v]}',
                            style: text.labelLarge?.copyWith(
                              color: p.textMuted,
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PaperList extends StatelessWidget {
  const _PaperList({required this.papers, this.onBack});

  final List<VaultPaper> papers;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final entries = pairPapers(papers);
    final byYear = <String, List<PaperEntry>>{};
    for (final e in entries) {
      (byYear['${e.paper.session ?? e.paper.year ?? 'Other'}'] ??= []).add(e);
    }
    final keys = byYear.keys.toList()..sort(sessionOrder);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final k in keys) ...[
          if (keys.length > 1) HmSectionTitle(k),
          for (final e in byYear[k]!) PaperCard(entry: e, onBack: onBack),
        ],
      ],
    );
  }
}

/// One paper: View PDF, Download, and its answer key when one is published.
class PaperCard extends ConsumerWidget {
  const PaperCard({super.key, required this.entry, this.onBack});

  final PaperEntry entry;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final paper = entry.paper;
    final available = paper.openUrl != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: HmCard(
        key: Key('paper-${paper.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  paper.isKey
                      ? Icons.fact_check_outlined
                      : Icons.description_outlined,
                  color: p.primaryText,
                  size: 28,
                ),
                const SizedBox(width: HmSpace.md),
                Expanded(
                  child: Text(
                    paper.title,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: HmSpace.xs),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (paper.session != null)
                  HmTag(label: paper.session!, dense: true),
                if (paper.language == 'ta')
                  const HmTag(label: 'Tamil', dense: true),
                if (paper.language == 'both')
                  const HmTag(label: 'Tamil and English', dense: true),
                if (paper.isKey) const HmTag(label: 'Answer key', dense: true),
              ],
            ),
            const SizedBox(height: HmSpace.sm),
            if (available)
              _Actions(paper: paper, idKey: 'paper-${paper.id}')
            else
              _Unavailable(onBack: onBack),
            for (final k in entry.keys) ...[
              const Divider(height: HmSpace.xl),
              Text(
                'Official answer key',
                style: text.labelLarge?.copyWith(color: p.textMuted),
              ),
              const SizedBox(height: HmSpace.xs),
              if (k.openUrl != null)
                _Actions(paper: k, idKey: 'key-${k.id}', viewLabel: 'View key')
              else
                const Text(
                  'The answer key is not available yet. We add keys once they are checked.',
                ),
            ],
            if (paper.sourceUrl != null && paper.fileUrl != null) ...[
              const SizedBox(height: HmSpace.xs),
              TextButton.icon(
                key: Key('paper-source-${paper.id}'),
                onPressed: () =>
                    ref.read(linkOpenerProvider).open(paper.sourceUrl!),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('Open official source'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({this.onBack});
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.hourglass_empty_rounded, size: 20, color: p.textMuted),
            const SizedBox(width: HmSpace.sm),
            const Expanded(
              child: Text(
                unavailablePaperMessage,
                key: Key('paper-unavailable'),
              ),
            ),
          ],
        ),
        if (onBack != null)
          TextButton.icon(
            key: const Key('paper-unavailable-back'),
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Back'),
          ),
      ],
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({
    required this.paper,
    required this.idKey,
    this.viewLabel = 'View PDF',
  });

  final VaultPaper paper;
  final String idKey;
  final String viewLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFile = paper.fileUrl != null;
    return Wrap(
      spacing: HmSpace.sm,
      runSpacing: HmSpace.xs,
      children: [
        FilledButton.icon(
          key: Key('$idKey-view'),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => _view(context, ref),
          icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
          label: Text(viewLabel),
        ),
        OutlinedButton.icon(
          key: Key('$idKey-download'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => _download(context, ref),
          icon: Icon(
            isFile ? Icons.download_rounded : Icons.open_in_new_rounded,
            size: 18,
          ),
          label: Text(isFile ? 'Download' : 'Open official page'),
        ),
      ],
    );
  }

  Future<void> _view(BuildContext context, WidgetRef ref) async {
    final file = paper.fileUrl;
    if (file == null) return _download(context, ref);
    await openPdfReader(
      context,
      ReaderDoc(id: file, title: paper.title, url: file),
    );
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final url = paper.openUrl;
    final toast = HmToast.of(context);
    if (url == null || !await ref.read(linkOpenerProvider).open(url)) {
      toast.show(
        'We could not open this file. Check your connection and try again.',
        kind: HmToastKind.error,
      );
    }
  }
}
