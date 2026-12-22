import 'package:flutter/widgets.dart';

import '../domain/reader_models.dart';

/// What the reader screen can ask of the page view once a document is open.
abstract interface class ReaderSurfaceHandle {
  int get pageCount;
  Future<List<ReaderTocEntry>> outline();
  Future<void> goToPage(int page);
  Future<void> zoomIn();
  Future<void> zoomOut();
  Future<void> clearSelection();

  /// A small picture of [page], for the page list when the PDF has no table of contents.
  Widget thumbnail(int page);
}

/// Settings and callbacks the reader screen passes to the page view.
class ReaderSurfaceConfig {
  const ReaderSurfaceConfig({
    required this.uri,
    required this.initialPage,
    required this.tint,
    required this.fit,
    required this.continuous,
    required this.marks,
    required this.onReady,
    required this.onPage,
    required this.onScroll,
    required this.onTap,
    required this.onSelection,
    required this.loading,
    required this.error,
    required this.selectionEnabled,
  });

  final Uri uri;
  final int initialPage;
  final ReaderTint tint;
  final ReaderFit fit;
  final bool continuous;
  final List<ReaderMark> marks;
  final void Function(ReaderSurfaceHandle handle) onReady;
  final void Function(int page) onPage;

  /// True when the learner scrolls down the document (towards later pages).
  final void Function(bool down) onScroll;
  final VoidCallback onTap;
  final void Function(ReaderSelection? selection) onSelection;

  /// Shown while the file downloads: bytes so far and the total when the server says it.
  final Widget Function(int received, int? total) loading;

  /// Shown when the file cannot be opened.
  final Widget Function(Object error) error;

  /// Off in Exam Hall style screens; on in the reader.
  final bool selectionEnabled;
}

typedef ReaderSurfaceBuilder =
    Widget Function(BuildContext context, ReaderSurfaceConfig config);
