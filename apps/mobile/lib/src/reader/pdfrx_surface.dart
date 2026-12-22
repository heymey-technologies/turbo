import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import 'package:hm_features/hm_features.dart';

/// The page view, drawn by pdfrx (MIT, pdfium). Works on Android, iOS and the web, renders only
/// the pages on screen and caches downloads, so it stays light on a 3 GB phone.
Widget pdfrxSurface(BuildContext context, ReaderSurfaceConfig config) =>
    _PdfrxSurface(config: config);

class _PdfrxSurface extends StatefulWidget {
  const _PdfrxSurface({required this.config});
  final ReaderSurfaceConfig config;

  @override
  State<_PdfrxSurface> createState() => _PdfrxSurfaceState();
}

class _PdfrxSurfaceState extends State<_PdfrxSurface> {
  final _controller = PdfViewerController();
  int _selectionSeq = 0;

  ReaderSurfaceConfig get c => widget.config;

  static const _sepia = ColorFilter.matrix([
    0.90, 0.05, 0.02, 0, 12, //
    0.05, 0.85, 0.02, 0, 6, //
    0.02, 0.05, 0.70, 0, -6, //
    0, 0, 0, 1, 0,
  ]);

  /// Inverts lightness but keeps hues close, so red marks in a key stay red-ish.
  static const _night = ColorFilter.matrix([
    -0.85, 0, 0, 0, 235, //
    0, -0.85, 0, 0, 235, //
    0, 0, -0.85, 0, 235, //
    0, 0, 0, 1, 0,
  ]);

  Color get _ground => switch (c.tint) {
    ReaderTint.light => const Color(0xFFE9E6E1),
    ReaderTint.sepia => const Color(0xFFE6DCC8),
    ReaderTint.dark => const Color(0xFF121212),
  };

  Future<void> _onSelection(PdfTextSelection sel) async {
    final seq = ++_selectionSeq;
    if (!sel.hasSelectedText) {
      c.onSelection(null);
      return;
    }
    final ranges = await sel.getSelectedTextRanges();
    if (seq != _selectionSeq || ranges.isEmpty) return;
    final first = ranges.first;
    final text = ranges
        .where((r) => r.pageNumber == first.pageNumber)
        .map((r) => r.text)
        .join(' ');
    final boxes = <PageBox>[];
    for (final r in ranges.where((r) => r.pageNumber == first.pageNumber)) {
      boxes.addAll(_lineBoxes(r.pageText.charRects.sublist(r.start, r.end)));
    }
    c.onSelection(
      ReaderSelection(page: first.pageNumber, text: text, boxes: boxes),
    );
  }

  /// Merges character boxes into one box per line, so a highlight reads as a band, not dots.
  static List<PageBox> _lineBoxes(List<PdfRect> chars) {
    final out = <PageBox>[];
    PdfRect? line;
    for (final r in chars) {
      if (r.width <= 0 && r.height <= 0) continue;
      if (line != null &&
          (r.bottom - line.bottom).abs() < line.height * 0.6 &&
          r.left >= line.left - 1) {
        line = PdfRect(
          line.left < r.left ? line.left : r.left,
          line.top > r.top ? line.top : r.top,
          line.right > r.right ? line.right : r.right,
          line.bottom < r.bottom ? line.bottom : r.bottom,
        );
      } else {
        if (line != null) {
          out.add(PageBox(line.left, line.top, line.right, line.bottom));
        }
        line = r;
      }
    }
    if (line != null) {
      out.add(PageBox(line.left, line.top, line.right, line.bottom));
    }
    return out;
  }

  void _paintMarks(ui.Canvas canvas, Rect pageRect, PdfPage page) {
    for (final m in c.marks) {
      if (m.page != page.pageNumber || !m.isHighlight) continue;
      final paint = Paint()
        ..color = Color(m.colour!.argb).withValues(alpha: 0.42)
        ..blendMode = BlendMode.multiply;
      for (final b in m.boxes) {
        canvas.drawRect(
          PdfRect(
            b.left,
            b.top,
            b.right,
            b.bottom,
          ).toRectInDocument(page: page, pageRect: pageRect),
          paint,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PdfViewer.uri(
      c.uri,
      controller: _controller,
      initialPageNumber: c.initialPage,
      params: PdfViewerParams(
        backgroundColor: _ground,
        pageImageColorFilter: switch (c.tint) {
          ReaderTint.light => null,
          ReaderTint.sepia => _sepia,
          ReaderTint.dark => _night,
        },
        layoutStrategy: SequentialPagesLayout(
          fitMode: c.fit == ReaderFit.page ? PdfFitMode.fit : PdfFitMode.fill,
        ),
        paging: c.continuous ? null : const PdfPaging(),
        // Keeps memory low on budget phones: only nearby pages stay in memory.
        limitRenderingCache: true,
        textSelectionParams: PdfTextSelectionParams(
          enabled: c.selectionEnabled,
          showContextMenuAutomatically: false,
          onTextSelectionChange: _onSelection,
        ),
        pagePaintCallbacks: [_paintMarks],
        onViewerReady: (document, controller) =>
            c.onReady(_PdfrxHandle(document, controller)),
        onPageChanged: (page) {
          if (page != null) c.onPage(page);
        },
        onInteractionUpdate: (d) {
          final dy = d.focalPointDelta.dy;
          if (dy.abs() > 4) c.onScroll(dy < 0);
        },
        onGeneralTap: (context, controller, details) {
          if (details.type == PdfViewerGeneralTapType.tap) c.onTap();
          return false;
        },
        loadingBannerBuilder: (context, received, total) =>
            c.loading(received, total),
        errorBannerBuilder: (context, error, stack, ref) => c.error(error),
      ),
    );
  }
}

class _PdfrxHandle implements ReaderSurfaceHandle {
  _PdfrxHandle(this._doc, this._controller);
  final PdfDocument _doc;
  final PdfViewerController _controller;

  @override
  int get pageCount => _doc.pages.length;

  @override
  Future<List<ReaderTocEntry>> outline() async {
    final out = <ReaderTocEntry>[];
    void walk(List<PdfOutlineNode> nodes, int depth) {
      for (final n in nodes) {
        final page = n.dest?.pageNumber;
        if (page != null && n.title.trim().isNotEmpty) {
          out.add(
            ReaderTocEntry(title: n.title.trim(), page: page, depth: depth),
          );
        }
        walk(n.children, depth + 1);
      }
    }

    walk(await _doc.loadOutline(), 0);
    return out;
  }

  @override
  Future<void> goToPage(int page) => _controller.goToPage(pageNumber: page);

  @override
  Future<void> zoomIn() => _controller.zoomUp();

  @override
  Future<void> zoomOut() => _controller.zoomDown();

  @override
  Future<void> clearSelection() =>
      _controller.textSelectionDelegate.clearTextSelection();

  @override
  Widget thumbnail(int page) => PdfPageView(
    document: _doc,
    pageNumber: page,
    maximumDpi: 48,
    backgroundColor: Colors.white,
  );
}
