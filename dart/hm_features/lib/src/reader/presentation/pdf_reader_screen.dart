import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../data/reader_store.dart';
import '../domain/reader_models.dart';
import 'reader_sheets.dart';
import 'reader_surface.dart';

/// The page view the reader uses. The app sets the PDF engine (pdfrx) here, so this package and
/// its tests never build native PDF code. Without one, the reader offers the source site instead.
final readerSurfaceProvider = Provider<ReaderSurfaceBuilder>(
  (ref) =>
      (context, config) => config.error(const ReaderUnavailable()),
);

/// No PDF engine is set up in this build.
class ReaderUnavailable implements Exception {
  const ReaderUnavailable();
  @override
  String toString() => 'ReaderUnavailable';
}

/// Opens [doc] in the in-app reader.
Future<void> openPdfReader(BuildContext context, ReaderDoc doc) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => PdfReaderScreen(doc: doc)));

/// Reads an official PDF: page tint and brightness, table of contents, progress that resumes,
/// zoom and layout, highlights, a notebook and word look-up. Everything it saves stays on this
/// device.
class PdfReaderScreen extends ConsumerStatefulWidget {
  const PdfReaderScreen({super.key, required this.doc});
  final ReaderDoc doc;

  @override
  ConsumerState<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends ConsumerState<PdfReaderScreen> {
  ReaderState? _state;
  ReaderSurfaceHandle? _handle;
  ReaderSelection? _selection;
  bool _chrome = true;
  int _attempt = 0;
  Timer? _saveTimer;
  late final ReaderStore _store = ref.read(readerStoreProvider);

  @override
  void initState() {
    super.initState();
    _store.load(widget.doc.id).then((s) {
      if (mounted) setState(() => _state = s);
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    final s = _state;
    if (s != null) unawaited(_store.save(widget.doc.id, s));
    super.dispose();
  }

  void _update(ReaderState next, {bool now = false}) {
    setState(() => _state = next);
    _saveTimer?.cancel();
    if (now) {
      unawaited(_store.save(widget.doc.id, next));
    } else {
      _saveTimer = Timer(
        const Duration(milliseconds: 600),
        () => _store.save(widget.doc.id, next),
      );
    }
  }

  void _showChrome(bool show) {
    if (_chrome != show) setState(() => _chrome = show);
  }

  void _onReady(ReaderSurfaceHandle h) {
    setState(() => _handle = h);
    final s = _state!;
    if (s.pageCount != h.pageCount) _update(s.copyWith(pageCount: h.pageCount));
  }

  void _onPage(int page) {
    final s = _state;
    if (s == null || s.page == page) return;
    _update(s.copyWith(page: page));
  }

  Future<void> _goTo(int page) async {
    await _handle?.goToPage(page);
    _onPage(page);
  }

  // Highlights and notes

  void _highlight(HighlightColour colour) {
    final sel = _selection;
    final s = _state;
    if (sel == null || s == null || sel.boxes.isEmpty) return;
    HapticFeedback.selectionClick();
    final mark = ReaderMark(
      id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      page: sel.page,
      createdAt: DateTime.now(),
      text: sel.text,
      colour: colour,
      boxes: sel.boxes,
    );
    _update(s.copyWith(marks: [...s.marks, mark]), now: true);
    _clearSelection();
    HmToast.of(context).show(
      'Highlighted on page ${sel.page}. Find it in your notebook.',
      kind: HmToastKind.success,
    );
  }

  Future<void> _noteOnSelection() async {
    final sel = _selection;
    if (sel == null) return;
    final note = await showReaderNoteEditor(
      context,
      quote: sel.text,
      page: sel.page,
    );
    if (note == null || !mounted) return;
    final s = _state!;
    final mark = ReaderMark(
      id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      page: sel.page,
      createdAt: DateTime.now(),
      text: sel.text,
      note: note,
      colour: sel.boxes.isEmpty ? null : HighlightColour.yellow,
      boxes: sel.boxes,
    );
    _update(s.copyWith(marks: [...s.marks, mark]), now: true);
    _clearSelection();
  }

  void _clearSelection() {
    setState(() => _selection = null);
    unawaited(_handle?.clearSelection());
  }

  Future<void> _copySelection() async {
    final sel = _selection;
    if (sel == null) return;
    await Clipboard.setData(ClipboardData(text: sel.text));
    if (!mounted) return;
    HmToast.of(context).show('Copied.', kind: HmToastKind.success);
    _clearSelection();
  }

  void _lookUp() {
    final word = _selection?.word;
    if (word == null) return;
    showHmSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => WordLookupSheet(word: word),
    );
  }

  // Sheets

  Future<void> _openContents() async {
    final h = _handle;
    if (h == null) return;
    final page = await showHmSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ContentsSheet(
        loadOutline: h.outline,
        pageCount: h.pageCount,
        currentPage: _state!.page,
        thumbnail: h.thumbnail,
      ),
    );
    if (page != null) await _goTo(page);
  }

  Future<void> _openDisplay() => showHmSheet<void>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setSheet) => DisplaySheet(
        state: _state!,
        onChanged: (next) {
          _update(next);
          setSheet(() {});
        },
      ),
    ),
  );

  Future<void> _openLayout() => showHmSheet<void>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setSheet) => LayoutSheet(
        state: _state!,
        onChanged: (next) {
          _update(next);
          setSheet(() {});
        },
        onZoomIn: _handle?.zoomIn,
        onZoomOut: _handle?.zoomOut,
      ),
    ),
  );

  Future<void> _openNotebook() async {
    final page = await showHmSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheet) => NotebookSheet(
          title: widget.doc.title,
          marks: _state!.sortedMarks,
          currentPage: _state!.page,
          onChanged: (marks) {
            _update(_state!.copyWith(marks: marks), now: true);
            setSheet(() {});
          },
          onShare: (text) => ref.read(shareServiceProvider).shareText(text),
        ),
      ),
    );
    if (page != null) await _goTo(page);
  }

  @override
  Widget build(BuildContext context) {
    final s = _state;
    final p = context.hm;
    final surface = ref.watch(readerSurfaceProvider);
    final still = HmModes.reduceMotion(context);
    final motion = still ? Duration.zero : HmMotion.fast;
    return Scaffold(
      backgroundColor: p.background,
      body: s == null
          ? const HmLoadingView(label: 'Opening the paper')
          : Stack(
              children: [
                Positioned.fill(
                  child: KeyedSubtree(
                    key: ValueKey(_attempt),
                    child: surface(
                      context,
                      ReaderSurfaceConfig(
                        uri: Uri.parse(widget.doc.url),
                        initialPage: s.page,
                        tint: s.tint,
                        fit: s.fit,
                        continuous: s.continuous,
                        marks: s.marks,
                        selectionEnabled: true,
                        onReady: _onReady,
                        onPage: _onPage,
                        onScroll: (down) => _showChrome(!down),
                        onTap: () {
                          if (_selection != null) {
                            _clearSelection();
                          } else {
                            _showChrome(!_chrome);
                          }
                        },
                        onSelection: (sel) => setState(() => _selection = sel),
                        loading: (got, total) =>
                            ReaderDownloadView(received: got, total: total),
                        error: (e) => ReaderErrorView(
                          error: e,
                          onRetry: () => setState(() => _attempt++),
                          onOpenOutside: () =>
                              ref.read(linkOpenerProvider).open(widget.doc.url),
                        ),
                      ),
                    ),
                  ),
                ),
                if (s.brightness < 1)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: Colors.black.withValues(
                          alpha: (1 - s.brightness) * 0.85,
                        ),
                      ),
                    ),
                  ),
                AnimatedPositioned(
                  duration: motion,
                  curve: HmMotion.standard,
                  top: _chrome ? 0 : -140,
                  left: 0,
                  right: 0,
                  child: ReaderTopBar(
                    title: widget.doc.title,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                ),
                AnimatedPositioned(
                  duration: motion,
                  curve: HmMotion.standard,
                  bottom: _chrome || _selection != null ? 0 : -260,
                  left: 0,
                  right: 0,
                  child: _selection != null
                      ? SelectionBar(
                          canLookUp: _selection!.word != null,
                          canHighlight: _selection!.boxes.isNotEmpty,
                          onHighlight: _highlight,
                          onNote: _noteOnSelection,
                          onLookUp: _lookUp,
                          onCopy: _copySelection,
                          onClose: _clearSelection,
                        )
                      : ReaderToolbar(
                          page: s.page,
                          pageCount: _handle?.pageCount ?? s.pageCount,
                          noteCount: s.marks.length,
                          ready: _handle != null,
                          onScrub: _goTo,
                          onContents: _openContents,
                          onDisplay: _openDisplay,
                          onLayout: _openLayout,
                          onNotebook: _openNotebook,
                        ),
                ),
              ],
            ),
    );
  }
}
