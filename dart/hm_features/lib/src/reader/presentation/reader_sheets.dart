import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../domain/reader_models.dart';

// Chrome

/// Back, title. Sits over the page and slides away while reading.
class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({super.key, required this.title, required this.onBack});
  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Material(
      color: p.surface,
      elevation: 0,
      child: SafeArea(
        bottom: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.outline)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: HmSpace.xs),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: onBack,
              ),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The bottom toolbar: where you are in the paper, a scrubber, and the four tools.
class ReaderToolbar extends StatefulWidget {
  const ReaderToolbar({
    super.key,
    required this.page,
    required this.pageCount,
    required this.noteCount,
    required this.ready,
    required this.onScrub,
    required this.onContents,
    required this.onDisplay,
    required this.onLayout,
    required this.onNotebook,
  });

  final int page;
  final int? pageCount;
  final int noteCount;
  final bool ready;
  final ValueChanged<int> onScrub;
  final VoidCallback onContents, onDisplay, onLayout, onNotebook;

  @override
  State<ReaderToolbar> createState() => _ReaderToolbarState();
}

class _ReaderToolbarState extends State<ReaderToolbar> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final total = widget.pageCount;
    final shown = _drag?.round() ?? widget.page;
    final canScrub = widget.ready && total != null && total > 1;
    return Material(
      color: p.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.outline)),
          ),
          padding: const EdgeInsets.fromLTRB(
            HmSpace.lg,
            HmSpace.sm,
            HmSpace.lg,
            HmSpace.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        total == null ? 'Page $shown' : 'Page $shown of $total',
                        key: const Key('reader-page-label'),
                        style: text.labelLarge?.copyWith(color: p.text),
                      ),
                    ),
                  ),
                  if (total != null && total > 0)
                    Text(
                      '${(100 * shown / total).clamp(0, 100).round()}% read',
                      style: text.labelMedium?.copyWith(color: p.textMuted),
                    ),
                ],
              ),
              if (canScrub)
                Slider(
                  key: const Key('reader-scrubber'),
                  min: 1,
                  max: total.toDouble(),
                  divisions: total <= 30 ? total - 1 : null,
                  value: (_drag ?? widget.page.toDouble()).clamp(
                    1,
                    total.toDouble(),
                  ),
                  label: 'Page $shown',
                  semanticFormatterCallback: (v) =>
                      'Page ${v.round()} of $total',
                  onChanged: (v) => setState(() => _drag = v),
                  onChangeEnd: (v) {
                    setState(() => _drag = null);
                    widget.onScrub(v.round());
                  },
                )
              else
                const SizedBox(height: HmSpace.sm),
              Row(
                children: [
                  _Tool(
                    key: const Key('reader-tool-contents'),
                    icon: Icons.toc_rounded,
                    label: 'Contents',
                    onTap: widget.ready ? widget.onContents : null,
                  ),
                  _Tool(
                    key: const Key('reader-tool-display'),
                    icon: Icons.brightness_6_outlined,
                    label: 'Display',
                    onTap: widget.onDisplay,
                  ),
                  _Tool(
                    key: const Key('reader-tool-layout'),
                    icon: Icons.zoom_in_rounded,
                    label: 'Layout',
                    onTap: widget.onLayout,
                  ),
                  _Tool(
                    key: const Key('reader-tool-notebook'),
                    icon: Icons.edit_note_rounded,
                    label: widget.noteCount == 0
                        ? 'Notebook'
                        : 'Notebook (${widget.noteCount})',
                    onTap: widget.onNotebook,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final colour = onTap == null ? p.onDisabled : p.text;
    return Expanded(
      child: Semantics(
        button: true,
        enabled: onTap != null,
        child: InkWell(
          borderRadius: BorderRadius.circular(HmRadius.md),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: HmSizes.minTapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: HmSpace.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: colour),
                  const SizedBox(height: HmSpace.xxs),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: colour),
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

/// Shown in place of the toolbar while text is selected.
class SelectionBar extends StatelessWidget {
  const SelectionBar({
    super.key,
    required this.canLookUp,
    required this.canHighlight,
    required this.onHighlight,
    required this.onNote,
    required this.onLookUp,
    required this.onCopy,
    required this.onClose,
  });

  final bool canLookUp, canHighlight;
  final ValueChanged<HighlightColour> onHighlight;
  final VoidCallback onNote, onLookUp, onCopy, onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Material(
      color: p.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.outline)),
          ),
          padding: const EdgeInsets.fromLTRB(
            HmSpace.lg,
            HmSpace.sm,
            HmSpace.sm,
            HmSpace.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (canHighlight) ...[
                Text(
                  'Highlight',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Row(
                  children: [
                    for (final c in HighlightColour.values)
                      _Swatch(colour: c, onTap: () => onHighlight(c)),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: onClose,
                    ),
                  ],
                ),
              ],
              Wrap(
                spacing: HmSpace.sm,
                runSpacing: HmSpace.xs,
                children: [
                  ActionChip(
                    key: const Key('reader-sel-note'),
                    avatar: const Icon(Icons.sticky_note_2_outlined, size: 18),
                    label: const Text('Add note'),
                    onPressed: onNote,
                  ),
                  if (canLookUp)
                    ActionChip(
                      key: const Key('reader-sel-lookup'),
                      avatar: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('Look up'),
                      onPressed: onLookUp,
                    ),
                  ActionChip(
                    key: const Key('reader-sel-copy'),
                    avatar: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy'),
                    onPressed: onCopy,
                  ),
                  if (!canHighlight)
                    ActionChip(label: const Text('Close'), onPressed: onClose),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.colour, required this.onTap});
  final HighlightColour colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Highlight ${colour.label.toLowerCase()}',
    child: InkResponse(
      key: Key('reader-swatch-${colour.name}'),
      onTap: onTap,
      radius: 24,
      child: SizedBox.square(
        dimension: HmSizes.minTapTarget,
        child: Center(
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Color(colour.argb),
              shape: BoxShape.circle,
              border: Border.all(color: context.hm.outline, width: 2),
            ),
          ),
        ),
      ),
    ),
  );
}

// Loading and errors

String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

/// Download progress while the PDF arrives. Once a file has opened, it opens from this device.
class ReaderDownloadView extends StatelessWidget {
  const ReaderDownloadView({super.key, required this.received, this.total});
  final int received;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final t = total;
    final known = t != null && t > 0;
    return ColoredBox(
      color: p.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HmSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Downloading the paper', style: text.titleLarge),
                const SizedBox(height: HmSpace.md),
                if (known)
                  HmProgressBar(
                    value: (received / t).clamp(0, 1),
                    semanticLabel: 'Download',
                    animate: false,
                  )
                else
                  const LinearProgressIndicator(),
                const SizedBox(height: HmSpace.sm),
                Text(
                  known
                      ? '${_mb(received)} MB of ${_mb(t)} MB'
                      : received > 0
                      ? '${_mb(received)} MB so far'
                      : 'Connecting',
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
                const SizedBox(height: HmSpace.lg),
                Text(
                  'After this, the paper opens on this phone without internet.',
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Why a PDF failed to open, in plain words.
@visibleForTesting
({String title, String message}) explainReaderError(Object error) {
  final s = error.toString().toLowerCase();
  if (s.contains('readerunavailable')) {
    return (
      title: 'Open this paper on the source site',
      message: 'This version of HeyMey cannot show PDFs inside the app yet.',
    );
  }
  if (s.contains('socket') ||
      s.contains('host lookup') ||
      s.contains('network') ||
      s.contains('clientexception') ||
      s.contains('timeout') ||
      s.contains('connection')) {
    return (
      title: 'You are offline',
      message:
          'This paper is not saved on this phone yet. Connect once to open it; after that it opens without internet.',
    );
  }
  if (s.contains('404') || s.contains('403') || s.contains('not found')) {
    return (
      title: 'The file has moved',
      message:
          'The exam body no longer serves this file at the saved address. Try opening it on their site, or report it from the papers list.',
    );
  }
  if (s.contains('password')) {
    return (
      title: 'This PDF is locked',
      message:
          'The file needs a password, so it cannot be shown here. Open it on the source site instead.',
    );
  }
  return (
    title: 'The paper did not open',
    message:
        'The file may be damaged or not a PDF. Try again, or open it on the source site.',
  );
}

class ReaderErrorView extends StatelessWidget {
  const ReaderErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onOpenOutside,
  });
  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onOpenOutside;

  @override
  Widget build(BuildContext context) {
    final why = explainReaderError(error);
    return ColoredBox(
      color: context.hm.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HmSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HmErrorView(
                  title: why.title,
                  message: why.message,
                  onRetry: onRetry,
                ),
                const SizedBox(height: HmSpace.sm),
                TextButton(
                  key: const Key('reader-open-outside'),
                  onPressed: onOpenOutside,
                  child: const Text('Open on the source site'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Sheets

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.title, {this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(HmSpace.xl, 0, HmSpace.lg, HmSpace.sm),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// The PDF's own bookmarks, or a page list with thumbnails when it has none.
class ContentsSheet extends StatelessWidget {
  const ContentsSheet({
    super.key,
    required this.loadOutline,
    required this.pageCount,
    required this.currentPage,
    required this.thumbnail,
  });

  final Future<List<ReaderTocEntry>> Function() loadOutline;
  final int pageCount;
  final int currentPage;
  final Widget Function(int page) thumbnail;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => FutureBuilder<List<ReaderTocEntry>>(
        future: loadOutline(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const HmLoadingView(label: 'Reading the contents');
          }
          final toc = snap.data ?? const [];
          if (toc.isEmpty) {
            return _PageGrid(
              scroll: scroll,
              pageCount: pageCount,
              currentPage: currentPage,
              thumbnail: thumbnail,
            );
          }
          return ListView(
            controller: scroll,
            children: [
              const _SheetTitle('Contents'),
              for (final e in toc)
                ListTile(
                  contentPadding: EdgeInsets.only(
                    left: HmSpace.xl + e.depth * HmSpace.lg,
                    right: HmSpace.lg,
                  ),
                  selected: e.page == currentPage,
                  title: Text(e.title),
                  trailing: Text('p. ${e.page}'),
                  onTap: () => Navigator.of(context).pop(e.page),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PageGrid extends StatelessWidget {
  const _PageGrid({
    required this.scroll,
    required this.pageCount,
    required this.currentPage,
    required this.thumbnail,
  });
  final ScrollController scroll;
  final int pageCount;
  final int currentPage;
  final Widget Function(int page) thumbnail;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return CustomScrollView(
      controller: scroll,
      slivers: [
        const SliverToBoxAdapter(child: _SheetTitle('Pages')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            HmSpace.xl,
            0,
            HmSpace.xl,
            HmSpace.xs,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              'This PDF has no table of contents. Pick a page.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(HmSpace.lg),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 120,
              childAspectRatio: 0.62,
              mainAxisSpacing: HmSpace.md,
              crossAxisSpacing: HmSpace.md,
            ),
            itemCount: pageCount,
            itemBuilder: (context, i) {
              final page = i + 1;
              final here = page == currentPage;
              return Semantics(
                button: true,
                selected: here,
                label: 'Page $page',
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(HmRadius.sm),
                  onTap: () => Navigator.of(context).pop(page),
                  child: Column(
                    children: [
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: here ? p.primary : p.outline,
                              width: here ? 3 : 1,
                            ),
                            borderRadius: BorderRadius.circular(HmRadius.sm),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(HmRadius.sm),
                            child: thumbnail(page),
                          ),
                        ),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Text('$page', style: text.labelMedium),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Page tint and an in-app brightness slider.
class DisplaySheet extends StatelessWidget {
  const DisplaySheet({super.key, required this.state, required this.onChanged});
  final ReaderState state;
  final ValueChanged<ReaderState> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: HmSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SheetTitle('Display'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HmSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Page colour', style: text.labelLarge),
                const SizedBox(height: HmSpace.sm),
                Row(
                  children: [
                    for (final t in ReaderTint.values) ...[
                      Expanded(
                        child: _TintTile(
                          tint: t,
                          selected: state.tint == t,
                          onTap: () => onChanged(state.copyWith(tint: t)),
                        ),
                      ),
                      if (t != ReaderTint.values.last)
                        const SizedBox(width: HmSpace.sm),
                    ],
                  ],
                ),
                const SizedBox(height: HmSpace.xl),
                Text('Brightness', style: text.labelLarge),
                Row(
                  children: [
                    Icon(Icons.brightness_low_rounded, color: p.textMuted),
                    Expanded(
                      child: Slider(
                        key: const Key('reader-brightness'),
                        min: 0.3,
                        max: 1,
                        value: state.brightness,
                        semanticFormatterCallback: (v) =>
                            '${(v * 100).round()} percent',
                        onChanged: (v) =>
                            onChanged(state.copyWith(brightness: v)),
                      ),
                    ),
                    Icon(Icons.brightness_high_rounded, color: p.textMuted),
                  ],
                ),
                Text(
                  'Dims the page in HeyMey only. Your phone brightness stays the same.',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TintTile extends StatelessWidget {
  const _TintTile({
    required this.tint,
    required this.selected,
    required this.onTap,
  });
  final ReaderTint tint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final (bg, fg) = switch (tint) {
      ReaderTint.light => (const Color(0xFFFFFFFF), const Color(0xFF1F1F1F)),
      ReaderTint.sepia => (const Color(0xFFF3E7CF), const Color(0xFF4A3B26)),
      ReaderTint.dark => (const Color(0xFF1C1C1C), const Color(0xFFE6E6E6)),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: '${tint.label} page',
      excludeSemantics: true,
      child: InkWell(
        key: Key('reader-tint-${tint.name}'),
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(HmSpace.sm),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(HmRadius.md),
            border: Border.all(
              color: selected ? p.primary : p.outline,
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Aa',
                style: TextStyle(
                  fontFamily: HmFonts.ui,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: fg,
                ),
              ),
              Text(
                tint.label,
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: HmFonts.ui, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zoom, fit and how pages flow.
class LayoutSheet extends StatelessWidget {
  const LayoutSheet({
    super.key,
    required this.state,
    required this.onChanged,
    this.onZoomIn,
    this.onZoomOut,
  });
  final ReaderState state;
  final ValueChanged<ReaderState> onChanged;
  final Future<void> Function()? onZoomIn, onZoomOut;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: HmSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SheetTitle('Layout'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HmSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Zoom', style: text.labelLarge),
                const SizedBox(height: HmSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: HmSecondaryButton(
                        label: 'Zoom out',
                        icon: Icons.zoom_out_rounded,
                        onPressed: onZoomOut == null
                            ? null
                            : () => onZoomOut!(),
                      ),
                    ),
                    const SizedBox(width: HmSpace.sm),
                    Expanded(
                      child: HmSecondaryButton(
                        label: 'Zoom in',
                        icon: Icons.zoom_in_rounded,
                        onPressed: onZoomIn == null ? null : () => onZoomIn!(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  'You can also pinch, or double-tap a page.',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
                const SizedBox(height: HmSpace.xl),
                Text('Page size', style: text.labelLarge),
                const SizedBox(height: HmSpace.sm),
                SegmentedButton<ReaderFit>(
                  segments: [
                    for (final f in ReaderFit.values)
                      ButtonSegment(value: f, label: Text(f.label)),
                  ],
                  selected: {state.fit},
                  onSelectionChanged: (v) =>
                      onChanged(state.copyWith(fit: v.first)),
                ),
                const SizedBox(height: HmSpace.xl),
                Text('Pages', style: text.labelLarge),
                const SizedBox(height: HmSpace.sm),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Scroll')),
                    ButtonSegment(value: false, label: Text('One at a time')),
                  ],
                  selected: {state.continuous},
                  onSelectionChanged: (v) =>
                      onChanged(state.copyWith(continuous: v.first)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Every highlight and note in this paper. Tap one to jump to its page.
class NotebookSheet extends StatelessWidget {
  const NotebookSheet({
    super.key,
    required this.title,
    required this.marks,
    required this.currentPage,
    required this.onChanged,
    required this.onShare,
    this.scrollable = true,
  });

  final String title;
  final List<ReaderMark> marks;
  final int currentPage;
  final ValueChanged<List<ReaderMark>> onChanged;
  final void Function(String text) onShare;

  /// False in goldens, where the sheet is not inside a modal.
  final bool scrollable;

  Future<void> _addPageNote(BuildContext context) async {
    final note = await showReaderNoteEditor(context, page: currentPage);
    if (note == null) return;
    onChanged([
      ...marks,
      ReaderMark(
        id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
        page: currentPage,
        createdAt: DateTime.now(),
        note: note,
      ),
    ]);
  }

  Future<void> _edit(BuildContext context, ReaderMark m) async {
    final note = await showReaderNoteEditor(
      context,
      quote: m.text,
      page: m.page,
      initial: m.note,
    );
    if (note == null) return;
    onChanged([
      for (final x in marks) x.id == m.id ? x.copyWith(note: note) : x,
    ]);
  }

  Future<void> _delete(BuildContext context, ReaderMark m) async {
    final ok = await showHmConfirm(
      context,
      title: 'Delete this ${m.isHighlight ? 'highlight' : 'note'}?',
      message: 'It is removed from this phone. This cannot be undone.',
      confirm: 'Delete',
      destructive: true,
    );
    if (ok) onChanged(marks.where((x) => x.id != m.id).toList());
  }

  Widget _body(BuildContext context, ScrollController? scroll) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return ListView(
      controller: scroll,
      shrinkWrap: scroll == null,
      physics: scroll == null ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.only(bottom: HmSpace.xl),
      children: [
        _SheetTitle(
          'Notebook',
          trailing: marks.isEmpty
              ? null
              : IconButton(
                  key: const Key('reader-notebook-share'),
                  tooltip: 'Share notes as text',
                  icon: const Icon(Icons.ios_share_rounded),
                  onPressed: () => onShare(notebookAsText(title, marks)),
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HmSpace.xl),
          child: Text(
            'Saved on this phone only. Notes are not backed up, so share them to keep a copy.',
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
        ),
        const SizedBox(height: HmSpace.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HmSpace.xl),
          child: HmSecondaryButton(
            key: const Key('reader-notebook-add'),
            label: 'Add a note on page $currentPage',
            icon: Icons.add_rounded,
            onPressed: () => _addPageNote(context),
          ),
        ),
        const SizedBox(height: HmSpace.md),
        if (marks.isEmpty)
          Padding(
            padding: const EdgeInsets.all(HmSpace.xl),
            child: Text(
              'Select words on a page to highlight them or add a note. They collect here.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
          ),
        for (final m in marks)
          _MarkTile(
            mark: m,
            onOpen: () => Navigator.of(context).maybePop(m.page),
            onEdit: () => _edit(context, m),
            onDelete: () => _delete(context, m),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => scrollable
      ? DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          maxChildSize: 0.95,
          builder: (context, scroll) => _body(context, scroll),
        )
      : _body(context, null);
}

class _MarkTile extends StatelessWidget {
  const _MarkTile({
    required this.mark,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });
  final ReaderMark mark;
  final VoidCallback onOpen, onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final c = mark.colour;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HmSpace.xl,
          HmSpace.md,
          HmSpace.sm,
          HmSpace.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 44,
              margin: const EdgeInsets.only(top: 2, right: HmSpace.md),
              decoration: BoxDecoration(
                color: c == null ? p.outline : Color(c.argb),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Page ${mark.page}',
                    style: text.labelMedium?.copyWith(color: p.textMuted),
                  ),
                  if (mark.text.isNotEmpty)
                    Text(
                      mark.text.trim(),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                  if (mark.note.isNotEmpty) ...[
                    const SizedBox(height: HmSpace.xs),
                    Text(
                      mark.note.trim(),
                      style: text.bodyMedium?.copyWith(
                        color: p.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'More for this note',
              onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(mark.note.isEmpty ? 'Add note' : 'Edit note'),
                ),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for a note. Returns null when the learner cancels or leaves it empty.
Future<String?> showReaderNoteEditor(
  BuildContext context, {
  required int page,
  String quote = '',
  String initial = '',
}) async {
  final result = await showHmSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        _NoteEditor(page: page, quote: quote, initial: initial),
  );
  final note = result?.trim();
  return note == null || note.isEmpty ? null : note;
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({
    required this.page,
    required this.quote,
    required this.initial,
  });
  final int page;
  final String quote, initial;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = widget.quote.trim();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          HmSpace.xl,
          0,
          HmSpace.xl,
          HmSpace.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Note on page ${widget.page}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (quote.isNotEmpty) ...[
              const SizedBox(height: HmSpace.sm),
              Text(
                '"$quote"',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.hm.textMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: HmSpace.md),
            TextField(
              key: const Key('reader-note-field'),
              controller: _controller,
              autofocus: true,
              minLines: 3,
              maxLines: 8,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Your note'),
            ),
            const SizedBox(height: HmSpace.md),
            HmButton(
              key: const Key('reader-note-save'),
              label: 'Save note',
              onPressed: () => Navigator.of(context).pop(_controller.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// The meaning of a word: HeyMey's own glossary first, then the device or the web, only when
/// the learner asks. Only the word itself ever leaves the phone.
class WordLookupSheet extends ConsumerWidget {
  const WordLookupSheet({super.key, required this.word});
  final String word;

  static bool get _deviceLookUp =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final future = ref.watch(_glossaryLookupProvider(word));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(HmSpace.xl, 0, HmSpace.xl, HmSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(word, style: text.headlineSmall),
          const SizedBox(height: HmSpace.md),
          future.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(HmSpace.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => Text(
              'Could not reach the HeyMey glossary. Check your connection, or try the options below.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
            data: (hits) => hits.isEmpty
                ? Text(
                    'This word is not in the HeyMey glossary yet.',
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'From the HeyMey glossary',
                        style: text.labelMedium?.copyWith(color: p.textMuted),
                      ),
                      for (final h in hits.take(3)) ...[
                        const SizedBox(height: HmSpace.sm),
                        Text(h.term, style: text.titleSmall),
                        Text(h.meaning, style: text.bodyMedium),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: HmSpace.lg),
          if (_deviceLookUp)
            HmSecondaryButton(
              label: 'Look up on this phone',
              icon: Icons.menu_book_outlined,
              onPressed: () => SystemChannels.platform.invokeMethod<void>(
                'LookUp.invoke',
                word,
              ),
            )
          else
            HmSecondaryButton(
              key: const Key('reader-lookup-web'),
              label: 'Search the meaning online',
              icon: Icons.travel_explore_rounded,
              onPressed: () => ref
                  .read(linkOpenerProvider)
                  .open(
                    'https://en.wiktionary.org/wiki/${Uri.encodeComponent(word.toLowerCase())}',
                  ),
            ),
          const SizedBox(height: HmSpace.sm),
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: word));
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Copy the word'),
          ),
        ],
      ),
    );
  }
}

final _glossaryLookupProvider = FutureProvider.autoDispose
    .family<List<({String term, String meaning})>, String>((ref, word) async {
      final rows = await ref.watch(hmApiProvider).searchGlossary(word);
      final lower = word.toLowerCase();
      final hits = [
        for (final r in rows)
          if (r['term'] is String && r['meaning'] is String)
            (term: r['term'] as String, meaning: r['meaning'] as String),
      ];
      hits.sort(
        (a, b) => (a.term.toLowerCase() == lower ? 0 : 1).compareTo(
          b.term.toLowerCase() == lower ? 0 : 1,
        ),
      );
      return hits;
    });
