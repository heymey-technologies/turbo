// r24: Library (glossary), Wellbeing, Current affairs and Staff tools. Real API data or an honest empty state.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements HmApi {
  _Api({this.terms = const [], this.fail});
  final List<Map<String, dynamic>> terms;
  final Object? fail;
  final asked = <String?>[];

  @override
  Future<List<Map<String, dynamic>>> searchGlossary(String? q) async {
    asked.add(q);
    if (fail != null) throw fail!;
    return [
      for (final t in terms)
        if (q == null || '${t['term']}'.toLowerCase().contains(q.toLowerCase()))
          t,
    ];
  }

  @override
  Future<Map<String, dynamic>> listCurrentAffairs({
    String? category,
    String? cursor,
  }) async => {'items': <Object>[], 'nextCursor': null};

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

const _terms = [
  {'term': 'Writ', 'meaning': 'A written order from a court.'},
  {'term': 'Repo rate', 'meaning': 'The rate at which RBI lends to banks.'},
];

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  HmApi? api,
  ThemeData? theme,
  double scale = 1,
}) async {
  tester.view.physicalSize = scale > 1
      ? const Size(360, 2400)
      : const Size(412, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        hmApiProvider.overrideWithValue(api ?? _Api(terms: _terms)),
        meProvider.overrideWith(_NoMe.new),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? HmTheme.light(),
        home: Builder(
          builder: (c) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: home,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Signed-out stand-in: Calm Mode switch stays disabled.
class _NoMe extends MeController {
  @override
  Future<MeInfo> build() => Completer<MeInfo>().future;
}

void main() {
  testWidgets('library glossary searches the API', (tester) async {
    final api = _Api(terms: _terms);
    await _pump(
      tester,
      LibraryScreen(onOpenPapers: () {}, onOpenWritten: () {}),
      api: api,
    );
    expect(find.text('Writ'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'repo');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(api.asked.last, 'repo');
    expect(find.text('Writ'), findsNothing);
    expect(find.text('Repo rate'), findsOneWidget);
  });

  testWidgets('library glossary empty and offline', (tester) async {
    await _pump(tester, const LibraryScreen(), api: _Api());
    expect(find.text('No terms published yet'), findsOneWidget);
    await _pump(
      tester,
      const LibraryScreen(),
      api: _Api(fail: HmApiException.network()),
    );
    expect(find.text('No connection'), findsOneWidget);
  });

  testWidgets('wellbeing always shows Tele-MANAS', (tester) async {
    await _pump(tester, const WellbeingScreen());
    expect(find.text('Call 14416'), findsOneWidget);
    expect(find.text('Call 1-800-891-4416'), findsOneWidget);
  });

  testWidgets('current affairs is an honest empty state', (tester) async {
    var opened = false;
    await _pump(
      tester,
      CurrentAffairsScreen(onOpenAlerts: () => opened = true),
    );
    await tester.tap(find.text('Open Exam Alerts'));
    expect(opened, isTrue);
  });

  final screens = <(String, Widget Function())>[
    ('library', () => LibraryScreen(onOpenPapers: () {}, onOpenWritten: () {})),
    ('wellbeing', () => const WellbeingScreen()),
    ('current_affairs', () => CurrentAffairsScreen(onOpenAlerts: () {})),
  ];
  for (final (name, build) in screens) {
    for (final (t, data) in [
      ('light', HmTheme.light()),
      ('dark', HmTheme.dark()),
    ]) {
      for (final scale in [1.0, 2.0]) {
        final tag = scale > 1 ? '_200' : '';
        testWidgets('$name golden ($t$tag)', (tester) async {
          await _pump(tester, build(), theme: data, scale: scale);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/r24_${name}_$t$tag.png'),
          );
        });
      }
    }
  }
}
