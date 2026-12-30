// Desk: write, edit, publish and withdraw current affairs cards. The cards below are test text.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _card(String id, String status) => {
  'id': id,
  'title': 'Test card $id',
  'summary': 'Test summary for card $id.',
  'category': 'economy',
  'eventDate': '2026-12-28',
  'sourceName': 'Test office',
  'sourceUrl': 'https://test.gov.in/$id',
  'examCodes': <String>[],
  'status': status,
  'publishedAt': null,
  'updatedAt': '2026-12-28T10:00:00.000Z',
};

class _Api implements HmApi {
  _Api({this.ready = true, this.items = const []});
  final bool ready;
  final List<Map<String, dynamic>> items;
  final calls = <String>[];
  Map<String, Object?>? saved;
  Object? fail;

  void _log(String call) {
    calls.add(call);
    if (fail != null) throw fail!;
  }

  @override
  Future<Map<String, dynamic>> deskCurrentAffairs({
    String? status,
    String? cursor,
  }) async => {
    'ready': ready,
    'items': [
      for (final c in items)
        if (status == null || c['status'] == status) c,
    ],
    'nextCursor': null,
  };

  @override
  Future<Map<String, dynamic>> saveCurrentAffairs(
    Map<String, Object?> body, {
    String? id,
  }) async {
    _log('save ${id ?? 'new'}');
    saved = body;
    return _card(id ?? 'new', 'draft');
  }

  @override
  Future<void> publishCurrentAffairs(String id, String updatedAt) async =>
      _log('publish $id $updatedAt');

  @override
  Future<void> withdrawCurrentAffairs(String id) async => _log('withdraw $id');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(
  WidgetTester tester,
  _Api api, {
  bool canPublish = true,
  double scale = 1,
}) async {
  tester.view.physicalSize = const Size(1400, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: MaterialApp(
        theme: HmTheme.dark(),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(body: DeskCurrentAffairsScreen(canPublish: canPublish)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('before the SQL is run it names the file and offers no form', (
    tester,
  ) async {
    await _pump(tester, _Api(ready: false));
    expect(find.textContaining('01_current_affairs.sql'), findsOneWidget);
    expect(find.byKey(const Key('ca-new')), findsNothing);
  });

  testWidgets('a reviewer reads the whole card, then publishes that version', (
    tester,
  ) async {
    final api = _Api(items: [_card('a', 'draft')]);
    await _pump(tester, api);
    expect(find.text('Test summary for card a.'), findsOneWidget);
    expect(find.text('Test office: https://test.gov.in/a'), findsOneWidget);
    expect(find.textContaining('Every exam'), findsOneWidget);
    await _tap(tester, 'ca-publish-a');
    expect(api.calls, isEmpty);
    await _tap(tester, 'ca-confirm');
    expect(api.calls, ['publish a 2026-12-28T10:00:00.000Z']);
  });

  testWidgets('a card changed by someone else is explained', (tester) async {
    final api = _Api(items: [_card('a', 'draft')])
      ..fail = const HmApiException('ALREADY_REVIEWED', 'x', statusCode: 409);
    await _pump(tester, api);
    await _tap(tester, 'ca-publish-a');
    await tester.tap(find.byKey(const Key('ca-confirm')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Read it again, then decide'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('a live card can be withdrawn but not edited', (tester) async {
    final api = _Api(items: [_card('a', 'published')]);
    await _pump(tester, api);
    expect(find.byKey(const Key('ca-edit-a')), findsNothing);
    await _tap(tester, 'ca-withdraw-a');
    await _tap(tester, 'ca-confirm');
    expect(api.calls, ['withdraw a']);
  });

  testWidgets('a content editor writes and edits but never publishes', (
    tester,
  ) async {
    await _pump(
      tester,
      _Api(items: [_card('a', 'draft'), _card('b', 'published')]),
      canPublish: false,
    );
    expect(find.byKey(const Key('ca-new')), findsOneWidget);
    expect(find.byKey(const Key('ca-edit-a')), findsOneWidget);
    expect(find.byKey(const Key('ca-publish-a')), findsNothing);
    expect(find.byKey(const Key('ca-withdraw-b')), findsNothing);
  });

  testWidgets('the form says what is missing and sends the card once', (
    tester,
  ) async {
    final api = _Api(items: [_card('a', 'withdrawn')]);
    await _pump(tester, api);
    await _tap(tester, 'ca-edit-a');
    await tester.enterText(
      find.byKey(const Key('ca-source-url')),
      'http://test.gov.in',
    );
    await _tap(tester, 'ca-save');
    expect(find.text('Link the official page (https://).'), findsOneWidget);
    expect(api.calls, isEmpty);
    await tester.enterText(
      find.byKey(const Key('ca-source-url')),
      ' https://test.gov.in/new ',
    );
    await _tap(tester, 'ca-exam-tnpsc-group-4');
    await _tap(tester, 'ca-save');
    expect(api.calls, ['save a']);
    expect(api.saved, {
      'title': 'Test card a',
      'summary': 'Test summary for card a.',
      'category': 'economy',
      'eventDate': '2026-12-28',
      'sourceName': 'Test office',
      'sourceUrl': 'https://test.gov.in/new',
      'examCodes': ['tnpsc-group-4'],
    });
    expect(find.byKey(const Key('ca-save')), findsNothing);
  });

  testWidgets('a refused save keeps the form and what was typed', (
    tester,
  ) async {
    final api = _Api(items: [_card('a', 'draft')])
      ..fail = const HmApiException(
        'ALERT_SOURCE_NOT_OFFICIAL',
        'x',
        statusCode: 422,
      );
    await _pump(tester, api);
    await _tap(tester, 'ca-edit-a');
    await tester.enterText(find.byKey(const Key('ca-title')), 'My new title');
    await _tap(tester, 'ca-save');
    expect(find.textContaining('Link an official page'), findsOneWidget);
    expect(find.text('My new title'), findsOneWidget);
  });

  testWidgets('the status filter lists only that status', (tester) async {
    await _pump(
      tester,
      _Api(items: [_card('a', 'draft'), _card('b', 'published')]),
    );
    await tester.tap(find.text('Drafts'));
    await tester.pumpAndSettle();
    expect(find.text('Test card a'), findsOneWidget);
    expect(find.text('Test card b'), findsNothing);
  });

  testWidgets('200% text does not overflow', (tester) async {
    await _pump(tester, _Api(items: [_card('a', 'draft')]), scale: 2);
    await _tap(tester, 'ca-edit-a');
    expect(tester.takeException(), isNull);
  });
}
