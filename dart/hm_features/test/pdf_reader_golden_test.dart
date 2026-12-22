import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

/// In-app PDF reader at 100% and 200% text, light and dark. Canonical on Linux. Regenerate with:
/// flutter test --update-goldens test/pdf_reader_golden_test.dart
void main() {
  final marks = [
    ReaderMark(
      id: 'a',
      page: 3,
      createdAt: DateTime.utc(2026, 12, 2, 9),
      text:
          'The Governor shall appoint the Chairman and other members of the Commission.',
      colour: HighlightColour.yellow,
      boxes: const [PageBox(10, 50, 200, 40)],
    ),
    ReaderMark(
      id: 'b',
      page: 3,
      createdAt: DateTime.utc(2026, 12, 2, 10),
      text: 'Article 316',
      note: 'Term of office: six years or age 62, whichever is earlier.',
      colour: HighlightColour.green,
      boxes: const [PageBox(10, 30, 80, 20)],
    ),
    ReaderMark(
      id: 'c',
      page: 7,
      createdAt: DateTime.utc(2026, 12, 2, 11),
      note: 'Revise the answer key for questions 41 to 50.',
    ),
  ];

  final screens = <(String, Widget Function())>[
    (
      'toolbar',
      () => Align(
        alignment: Alignment.bottomCenter,
        child: ReaderToolbar(
          page: 12,
          pageCount: 48,
          noteCount: 3,
          ready: true,
          onScrub: (_) {},
          onContents: () {},
          onDisplay: () {},
          onLayout: () {},
          onNotebook: () {},
        ),
      ),
    ),
    (
      'selection',
      () => Align(
        alignment: Alignment.bottomCenter,
        child: SelectionBar(
          canLookUp: true,
          canHighlight: true,
          onHighlight: (_) {},
          onNote: () {},
          onLookUp: () {},
          onCopy: () {},
          onClose: () {},
        ),
      ),
    ),
    (
      'display',
      () => DisplaySheet(
        state: const ReaderState(tint: ReaderTint.sepia, brightness: 0.7),
        onChanged: (_) {},
      ),
    ),
    (
      'layout',
      () => LayoutSheet(state: const ReaderState(), onChanged: (_) {}),
    ),
    (
      'notebook',
      () => SingleChildScrollView(
        child: NotebookSheet(
          title: 'Group 4, 2024, Question paper',
          marks: marks,
          currentPage: 7,
          onChanged: (_) {},
          onShare: (_) {},
          scrollable: false,
        ),
      ),
    ),
    (
      'notebook_empty',
      () => NotebookSheet(
        title: 'Group 4, 2024, Question paper',
        marks: const [],
        currentPage: 1,
        onChanged: (_) {},
        onShare: (_) {},
        scrollable: false,
      ),
    ),
    (
      'download',
      () => const ReaderDownloadView(received: 1572864, total: 4194304),
    ),
    (
      'error_offline',
      () => ReaderErrorView(
        error: Exception('SocketException'),
        onRetry: () {},
        onOpenOutside: () {},
      ),
    ),
  ];

  Future<void> pump(
    WidgetTester tester,
    Widget body,
    ThemeData theme, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = textScale > 1
        ? const Size(360, 1400)
        : const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: HmModes(calm: true, child: Scaffold(body: body)),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
  }

  for (final (screen, build) in screens) {
    for (final (theme, data) in [
      ('light', HmTheme.light()),
      ('dark', HmTheme.dark()),
    ]) {
      for (final scale in [1.0, 2.0]) {
        final tag = scale > 1 ? '_200' : '';
        testWidgets('reader $screen golden ($theme$tag)', (tester) async {
          await pump(tester, build(), data, textScale: scale);
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(Scaffold),
            matchesGoldenFile('goldens/reader_${screen}_$theme$tag.png'),
          );
        });
      }
    }
  }
}
