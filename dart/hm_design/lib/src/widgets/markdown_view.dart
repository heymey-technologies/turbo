import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../markdown/markdown.dart';
import '../tokens.dart';
import 'callout.dart';
import 'zoom_image.dart';

/// Renders lesson markdown ([parseMarkdown]) with the theme's text styles: headings, paragraphs,
/// bullets, numbered steps, tables that scroll sideways, pictures and callouts.
///
/// Long lessons (4 or more `##` headings) get a short "In this lesson" list before the first
/// `##`; tapping an entry scrolls the enclosing scroll view to that heading. Reading stays calm:
/// the only motion is that scroll, and it jumps instead under Calm Mode, Lite Mode or the OS
/// reduce-motion setting.
///
/// Used by the lesson reader in the app and by the lesson previews in Desk, so staff see what
/// learners will see.
class HmMarkdown extends StatefulWidget {
  const HmMarkdown({super.key, required this.blocks, this.showContents = true});

  final List<MdBlock> blocks;

  /// Show "In this lesson" when the text has 4 or more `##` headings.
  final bool showContents;

  /// How many `##` headings make a lesson long enough for a contents list.
  static const contentsThreshold = 4;

  @override
  State<HmMarkdown> createState() => _HmMarkdownState();
}

class _HmMarkdownState extends State<HmMarkdown> {
  final _keys = <int, GlobalKey>{};

  GlobalKey _keyFor(int i) => _keys.putIfAbsent(i, GlobalKey.new);

  @override
  void didUpdateWidget(HmMarkdown old) {
    super.didUpdateWidget(old);
    if (!identical(old.blocks, widget.blocks)) _keys.clear();
  }

  Future<void> _goTo(int index) async {
    final target = _keys[index]?.currentContext;
    if (target == null) return;
    final calm = HmModes.reduceMotion(context);
    await Scrollable.ensureVisible(
      target,
      alignment: 0.02,
      duration: calm ? Duration.zero : HmMotion.screenTransition,
      curve: HmMotion.standard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocks = widget.blocks;
    final h2 = <int>[
      for (var i = 0; i < blocks.length; i++)
        if (blocks[i] case MdHeading(level: 2)) i,
    ];
    final showContents =
        widget.showContents && h2.length >= HmMarkdown.contentsThreshold;
    final children = <Widget>[];
    for (var i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (showContents && i == h2.first) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.lg),
            child: _Contents(
              entries: [for (final j in h2) (j, blocks[j].spans)],
              onTap: _goTo,
            ),
          ),
        );
      }
      final last = i == blocks.length - 1;
      final next = last ? null : blocks[i + 1];
      final top = switch (b) {
        MdHeading(level: <= 2) when i > 0 => HmSpace.lg,
        MdHeading() when i > 0 => HmSpace.sm,
        _ => 0.0,
      };
      // List items sit closer together than paragraphs.
      final listRun =
          (b is MdBullet || b is MdNumbered) &&
          (next is MdBullet || next is MdNumbered);
      final bottom = last
          ? 0.0
          : b is MdHeading
          ? HmSpace.sm
          : listRun
          ? HmSpace.sm
          : HmSpace.md + HmSpace.xs;
      Widget child = _MdBlockView(block: b);
      if (b is MdHeading && b.level == 2) {
        child = KeyedSubtree(key: _keyFor(i), child: child);
      }
      children.add(
        Padding(
          padding: EdgeInsets.only(top: top, bottom: bottom),
          child: child,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// The inline spans of a block as a [TextSpan] over [style].
TextSpan _spans(List<MdSpan> spans, TextStyle? style) => TextSpan(
  style: style,
  children: [
    for (final s in spans)
      TextSpan(
        text: s.text,
        style: s.bold || s.italic
            ? TextStyle(
                fontWeight: s.bold ? FontWeight.w800 : null,
                fontStyle: s.italic ? FontStyle.italic : null,
              )
            : null,
      ),
  ],
);

class _MdBlockView extends StatelessWidget {
  const _MdBlockView({required this.block});

  final MdBlock block;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final b = block;
    final scaler = MediaQuery.textScalerOf(context);
    final dot = scaler.scale(10).clamp(10.0, 15.0);
    return switch (b) {
      MdHeading() => Semantics(
        header: true,
        child: Text.rich(
          _spans(
            b.spans,
            switch (b.level) {
              1 => text.headlineSmall,
              2 => text.titleLarge,
              _ => text.titleMedium,
            },
          ),
        ),
      ),
      MdParagraph() => Text.rich(_spans(b.spans, text.bodyLarge)),
      MdBullet() => _ListItem(
        depth: b.depth,
        marker: ExcludeSemantics(
          child: Container(
            // Sized and placed with the text, so the square stays on the first line at 200%.
            width: dot * (b.depth == 0 ? 1 : 0.8),
            height: dot * (b.depth == 0 ? 1 : 0.8),
            margin: EdgeInsets.only(top: scaler.scale(9)),
            decoration: BoxDecoration(
              // A small amber square as the bullet; hollow when nested.
              color: b.depth == 0 ? p.primary : null,
              border: Border.all(
                color: b.depth == 0 ? p.outline : p.primaryText,
                width: 1.5,
              ),
            ),
          ),
        ),
        child: Text.rich(_spans(b.spans, text.bodyLarge)),
      ),
      MdNumbered() => _ListItem(
        depth: b.depth,
        marker: Text(
          '${b.number}.',
          style: text.bodyLarge?.copyWith(
            color: p.primaryText,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        child: Text.rich(_spans(b.spans, text.bodyLarge)),
      ),
      MdTable() => _MdTableView(table: b),
      MdImage() => HmZoomImage(
        url: b.url,
        alt: b.alt,
        fallbackLabel: 'Picture in this lesson',
        maxHeight: 320,
      ),
      MdCallout() => HmCallout(
        tone: switch (b.kind) {
          MdCalloutKind.examTip => HmCalloutTone.examTip,
          MdCalloutKind.trap => HmCalloutTone.trap,
          MdCalloutKind.remember => HmCalloutTone.remember,
          MdCalloutKind.note => HmCalloutTone.note,
          MdCalloutKind.quote => HmCalloutTone.quote,
        },
        label: b.label,
        child: HmMarkdown(blocks: b.children, showContents: false),
      ),
    };
  }
}

class _ListItem extends StatelessWidget {
  const _ListItem({
    required this.depth,
    required this.marker,
    required this.child,
  });

  final int depth;
  final Widget marker;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The marker column grows with the text size, so "10." never wraps at 200%.
    final gutter = MediaQuery.textScalerOf(context).scale(26);
    return Padding(
      padding: EdgeInsets.only(left: depth * HmSpace.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: gutter),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              widthFactor: 1,
              heightFactor: 1,
              child: marker,
            ),
          ),
          const SizedBox(width: HmSpace.sm),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A real table. Columns take the width of their content up to a cap, so short tables fill the
/// width and long ones scroll sideways inside their frame instead of squeezing every cell.
class _MdTableView extends StatefulWidget {
  const _MdTableView({required this.table});

  final MdTable table;

  @override
  State<_MdTableView> createState() => _MdTableViewState();
}

class _MdTableViewState extends State<_MdTableView> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final t = widget.table;
    final scale = MediaQuery.textScalerOf(context).scale(1);

    TextAlign align(int c) => switch (t.alignments[c]) {
      MdAlign.left => TextAlign.start,
      MdAlign.center => TextAlign.center,
      MdAlign.right => TextAlign.end,
    };

    Widget cell(List<MdSpan> spans, int c, TextStyle? style) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HmSpace.md,
        vertical: HmSpace.sm + HmSpace.xxs,
      ),
      child: Text.rich(_spans(spans, style), textAlign: align(c)),
    );

    return LayoutBuilder(
      builder: (context, c) {
        final width = c.maxWidth.isFinite ? c.maxWidth : 360.0;
        // One column never gets wider than most of the screen, so each cell reads without
        // scrolling; the cap grows with the text size up to that limit.
        final cap = math.min(240 * scale, width * 0.8);
        final rule = BorderSide(color: p.outline);
        return Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          child: Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.sm + HmSpace.xs),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: p.outline, width: HmBauhaus.stroke),
                borderRadius: BorderRadius.circular(HmRadius.md),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  HmRadius.md - HmBauhaus.stroke,
                ),
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: math.max(0, width - 2 * HmBauhaus.stroke),
                    ),
                    child: Table(
                      defaultColumnWidth: MinColumnWidth(
                        const IntrinsicColumnWidth(),
                        FixedColumnWidth(cap),
                      ),
                      defaultVerticalAlignment: TableCellVerticalAlignment.top,
                      border: TableBorder(
                        horizontalInside: rule,
                        verticalInside: rule,
                      ),
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: p.surface3),
                          children: [
                            for (var i = 0; i < t.header.length; i++)
                              Semantics(
                                header: true,
                                child: cell(
                                  t.header[i],
                                  i,
                                  text.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        for (var r = 0; r < t.rows.length; r++)
                          TableRow(
                            // Zebra rows: plain surface, then the second surface.
                            decoration: BoxDecoration(
                              color: r.isOdd ? p.surface2 : p.surface,
                            ),
                            children: [
                              for (var i = 0; i < t.header.length; i++)
                                cell(t.rows[r][i], i, text.bodyMedium),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "In this lesson": the `##` headings as a short list. Each row is a 48 dp target.
class _Contents extends StatelessWidget {
  const _Contents({required this.entries, required this.onTap});

  final List<(int, List<MdSpan>)> entries;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Container(
      key: const Key('md-contents'),
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.md,
        HmSpace.sm,
        HmSpace.sm,
      ),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(HmRadius.md),
        border: p == HmPalette.highContrast
            ? Border.all(color: p.outline)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'In this lesson',
              style: text.labelLarge?.copyWith(color: p.textMuted),
            ),
          ),
          const SizedBox(height: HmSpace.xs),
          for (final (n, (index, spans)) in entries.indexed)
            Semantics(
              button: true,
              hint: 'Goes to this part of the lesson',
              child: InkWell(
                key: Key('md-contents-$index'),
                onTap: () => onTap(index),
                borderRadius: BorderRadius.circular(HmRadius.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: HmSizes.minTapTarget,
                  ),
                  child: Row(
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: MediaQuery.textScalerOf(
                            context,
                          ).scale(22),
                        ),
                        child: Text(
                          '${n + 1}',
                          style: text.bodyMedium?.copyWith(
                            color: p.primaryText,
                            fontWeight: FontWeight.w900,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: HmSpace.sm),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: HmSpace.sm,
                          ),
                          child: Text(
                            spans.map((s) => s.text).join(),
                            style: text.bodyMedium,
                          ),
                        ),
                      ),
                      ExcludeSemantics(
                        child: Icon(
                          Icons.south_rounded,
                          size: 18,
                          color: p.textMuted,
                        ),
                      ),
                      const SizedBox(width: HmSpace.sm),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
