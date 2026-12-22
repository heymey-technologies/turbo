import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

class _MemoryStore implements ReaderStore {
  final saved = <String, ReaderState>{};
  @override
  Future<ReaderState> load(String docId) async =>
      saved[docId] ?? const ReaderState();
  @override
  Future<void> save(String docId, ReaderState state) async =>
      saved[docId] = state;
}

class _FakeHandle implements ReaderSurfaceHandle {
  _FakeHandle(this.toc);
  final List<ReaderTocEntry> toc;
  final visited = <int>[];
  @override
  int get pageCount => 12;
  @override
  Future<List<ReaderTocEntry>> outline() async => toc;
  @override
  Future<void> goToPage(int page) async => visited.add(page);
  @override
  Future<void> zoomIn() async {}
  @override
  Future<void> zoomOut() async {}
  @override
  Future<void> clearSelection() async {}
  @override
  Widget thumbnail(int page) => ColoredBox(
    color: Colors.white,
    child: Center(child: Text('$page')),
  );
}

/// A stand-in page view that records the config and lets the test drive callbacks.
class _FakeSurface {
  _FakeSurface({this.toc = const [], this.fail});
  final List<ReaderTocEntry> toc;
  final Object? fail;
  ReaderSurfaceConfig? last;
  late final handle = _FakeHandle(toc);

  Widget build(BuildContext context, ReaderSurfaceConfig c) {
    last = c;
    if (fail != null) return c.error(fail!);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_readied) return;
      _readied = true;
      c.onReady(handle);
    });
    return const ColoredBox(color: Color(0xFFEDEAE4));
  }

  bool _readied = false;
}

_FakeSurface? _lastSurface;

const _doc = ReaderDoc(
  id: 'https://tnpsc.gov.in/a.pdf',
  title: 'Group 4, 2024, Question paper',
  url: 'https://tnpsc.gov.in/a.pdf',
);

Future<void> _pump(
  WidgetTester tester,
  _FakeSurface surface,
  _MemoryStore store, {
  List<Override> more = const [],
}) async {
  tester.view.physicalSize = const Size(412, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        readerSurfaceProvider.overrideWithValue(surface.build),
        readerStoreProvider.overrideWithValue(store),
        ...more,
      ],
      child: MaterialApp(
        theme: HmTheme.light(),
        home: const HmToaster(child: PdfReaderScreen(doc: _doc)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('ReaderState', () {
    test('round-trips settings, progress and marks', () {
      final s = ReaderState(
        page: 7,
        pageCount: 40,
        tint: ReaderTint.sepia,
        brightness: 0.6,
        fit: ReaderFit.page,
        continuous: false,
        marks: [
          ReaderMark(
            id: 'a',
            page: 3,
            createdAt: DateTime.utc(2026, 12, 2),
            text: 'Article 21',
            note: 'Right to life',
            colour: HighlightColour.green,
            boxes: const [PageBox(1, 20, 30, 10)],
          ),
        ],
      );
      final back = ReaderState.decode(s.encode());
      expect(back.page, 7);
      expect(back.pageCount, 40);
      expect(back.tint, ReaderTint.sepia);
      expect(back.brightness, 0.6);
      expect(back.fit, ReaderFit.page);
      expect(back.continuous, isFalse);
      expect(back.marks.single.colour, HighlightColour.green);
      expect(back.marks.single.boxes.single.top, 20);
      expect(back.marks.single.isHighlight, isTrue);
    });

    test('bad or missing data falls back to defaults', () {
      expect(ReaderState.decode(null).page, 1);
      expect(ReaderState.decode('not json').tint, ReaderTint.light);
      final s = ReaderState.decode(
        '{"page":-3,"brightness":9,"marks":[{"id":1},{"id":"x","page":2}]}',
      );
      expect(s.page, 1);
      expect(s.brightness, 1);
      expect(s.marks.single.id, 'x');
      expect(s.marks.single.isHighlight, isFalse);
    });

    test('notebook export lists pages, quotes and notes', () {
      final text = notebookAsText('Paper', [
        ReaderMark(
          id: 'a',
          page: 2,
          createdAt: DateTime.utc(2026),
          text: ' quoted ',
          note: 'mine',
        ),
      ]);
      expect(text, contains('Page 2'));
      expect(text, contains('"quoted"'));
      expect(text, contains('Note: mine'));
      expect(notebookAsText('P', const []), contains('No highlights'));
    });

    test('selection offers look-up only for a single word', () {
      const one = ReaderSelection(page: 1, text: ' (Preamble), ', boxes: []);
      const two = ReaderSelection(page: 1, text: 'two words', boxes: []);
      expect(one.word, 'Preamble');
      expect(two.word, isNull);
    });
  });

  test('store keys are stable and saved through the key-value port', () async {
    final kv = MemoryKeyValue();
    final store = KeyValueReaderStore(kv);
    await store.save('doc', const ReaderState(page: 5));
    expect((await store.load('doc')).page, 5);
    expect(
      KeyValueReaderStore.keyFor('doc'),
      KeyValueReaderStore.keyFor('doc'),
    );
    expect(
      KeyValueReaderStore.keyFor('a'),
      isNot(KeyValueReaderStore.keyFor('b')),
    );
  });

  test('errors are explained in plain words', () {
    expect(
      explainReaderError(
        Exception('SocketException: Failed host lookup'),
      ).title,
      'You are offline',
    );
    expect(explainReaderError('HTTP 404').title, 'The file has moved');
    expect(
      explainReaderError('PdfPasswordException').title,
      'This PDF is locked',
    );
    expect(explainReaderError('bad xref').title, 'The paper did not open');
  });

  testWidgets('resumes on the saved page and shows progress', (tester) async {
    final store = _MemoryStore()
      ..saved[_doc.id] = const ReaderState(page: 4, pageCount: 12);
    final surface = _FakeSurface();
    await _pump(tester, surface, store);
    expect(surface.last!.initialPage, 4);
    expect(find.text('Page 4 of 12'), findsOneWidget);
    expect(find.text('33% read'), findsOneWidget);

    surface.last!.onPage(6);
    await tester.pump();
    expect(find.text('Page 6 of 12'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(store.saved[_doc.id]!.page, 6);
  });

  testWidgets('toolbar hides on scroll down and returns on scroll up or tap', (
    tester,
  ) async {
    final surface = _FakeSurface();
    await _pump(tester, surface, _MemoryStore());
    double barTop() =>
        tester.getTopLeft(find.byKey(const Key('reader-page-label'))).dy;
    final shown = barTop();

    surface.last!.onScroll(true);
    await tester.pumpAndSettle();
    expect(barTop(), greaterThan(shown));

    surface.last!.onScroll(false);
    await tester.pumpAndSettle();
    expect(barTop(), shown);

    surface.last!.onTap();
    await tester.pumpAndSettle();
    expect(barTop(), greaterThan(shown));
    surface.last!.onTap();
    await tester.pumpAndSettle();
    expect(barTop(), shown);
  });

  testWidgets('display sheet changes tint and brightness and saves them', (
    tester,
  ) async {
    final store = _MemoryStore();
    final surface = _FakeSurface();
    await _pump(tester, surface, store);
    await tester.tap(find.byKey(const Key('reader-tool-display')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reader-tint-sepia')));
    await tester.pumpAndSettle();
    expect(surface.last!.tint, ReaderTint.sepia);
    await tester.drag(
      find.byKey(const Key('reader-brightness')),
      const Offset(-200, 0),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(store.saved[_doc.id]!.tint, ReaderTint.sepia);
    expect(store.saved[_doc.id]!.brightness, lessThan(1));
  });

  testWidgets('layout sheet switches fit and paging', (tester) async {
    final surface = _FakeSurface();
    await _pump(tester, surface, _MemoryStore());
    await tester.tap(find.byKey(const Key('reader-tool-layout')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Whole page'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('One at a time'));
    await tester.pumpAndSettle();
    expect(surface.last!.fit, ReaderFit.page);
    expect(surface.last!.continuous, isFalse);
  });

  testWidgets('contents uses the outline and jumps to a page', (tester) async {
    final surface = _FakeSurface(
      toc: const [
        ReaderTocEntry(title: 'General Tamil', page: 2),
        ReaderTocEntry(title: 'General Studies', page: 9),
      ],
    );
    await _pump(tester, surface, _MemoryStore());
    await tester.tap(find.byKey(const Key('reader-tool-contents')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('General Studies'));
    await tester.pumpAndSettle();
    expect(surface.handle.visited, [9]);
    expect(find.text('Page 9 of 12'), findsOneWidget);
  });

  testWidgets('contents falls back to page thumbnails', (tester) async {
    final surface = _FakeSurface();
    await _pump(tester, surface, _MemoryStore());
    await tester.tap(find.byKey(const Key('reader-tool-contents')));
    await tester.pumpAndSettle();
    expect(
      find.text('This PDF has no table of contents. Pick a page.'),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel('Page 3'));
    await tester.pumpAndSettle();
    expect(surface.handle.visited, [3]);
  });

  testWidgets('selecting text highlights it into the notebook', (tester) async {
    final store = _MemoryStore();
    final surface = _FakeSurface();
    await _pump(tester, surface, store);
    surface.last!.onSelection(
      const ReaderSelection(
        page: 2,
        text: 'Fundamental duties',
        boxes: [PageBox(10, 50, 200, 40)],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reader-sel-lookup')), findsNothing);
    await tester.tap(find.byKey(const Key('reader-swatch-green')));
    await tester.pumpAndSettle();
    final mark = store.saved[_doc.id]!.marks.single;
    expect(mark.colour, HighlightColour.green);
    expect(mark.page, 2);
    expect(surface.last!.marks, hasLength(1));
    expect(find.text('Notebook (1)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reader-tool-notebook')));
    await tester.pumpAndSettle();
    expect(find.text('Fundamental duties'), findsOneWidget);
    await tester.tap(find.text('Fundamental duties'));
    await tester.pumpAndSettle();
    expect(surface.handle.visited, [2]);
  });

  testWidgets('a page note can be added and shared as text', (tester) async {
    final store = _MemoryStore();
    final share = _FakeShare();
    await _pump(
      tester,
      _FakeSurface(),
      store,
      more: [shareServiceProvider.overrideWithValue(share)],
    );
    await tester.tap(find.byKey(const Key('reader-tool-notebook')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reader-notebook-add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reader-note-field')),
      'Revise',
    );
    await tester.tap(find.byKey(const Key('reader-note-save')));
    await tester.pumpAndSettle();
    expect(store.saved[_doc.id]!.marks.single.note, 'Revise');
    await tester.tap(find.byKey(const Key('reader-notebook-share')));
    expect(share.sent.single, contains('Note: Revise'));
  });

  testWidgets('look-up shows the glossary meaning first', (tester) async {
    _lastSurface = _FakeSurface();
    await _pump(
      tester,
      _lastSurface!,
      _MemoryStore(),
      more: [hmApiProvider.overrideWithValue(_GlossaryApi())],
    );
    final surface = _lastSurface!;
    surface.last!.onSelection(
      const ReaderSelection(page: 1, text: 'Preamble,', boxes: []),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reader-swatch-yellow')), findsNothing);
    await tester.tap(find.byKey(const Key('reader-sel-lookup')));
    await tester.pumpAndSettle();
    expect(find.text('From the HeyMey glossary'), findsOneWidget);
    expect(
      find.text('The opening statement of the Constitution.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('reader-lookup-web')), findsOneWidget);
  });

  testWidgets('a failed download explains why and offers retry', (
    tester,
  ) async {
    final surface = _FakeSurface(fail: Exception('SocketException'));
    await _pump(tester, surface, _MemoryStore());
    expect(find.text('You are offline'), findsOneWidget);
    expect(find.byKey(const Key('reader-open-outside')), findsOneWidget);
  });
}

class _FakeShare implements ShareService {
  final sent = <String>[];
  @override
  Future<void> shareText(String text) async => sent.add(text);

  @override
  Future<void> shareFiles(List<ShareFile> files, {String? subject}) async {}
}

class _GlossaryApi extends Fake implements HmApi {
  @override
  Future<List<Map<String, dynamic>>> searchGlossary(String? q) async => [
    {
      'term': 'Preamble',
      'meaning': 'The opening statement of the Constitution.',
    },
  ];
}
