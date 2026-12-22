// Group search results: a public group offers Join, a private one offers Request to join.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements HmApi {
  final calls = <String>[];

  @override
  Future<Map<String, dynamic>> search(String q, {String type = 'all'}) async =>
      {'people': <Object>[], 'posts': <Object>[]};

  @override
  Future<List<Map<String, dynamic>>> searchSquads(String q) async => [
    {
      'squad': {
        'id': 'open1',
        'name': 'Open owls',
        'iconKey': 'lamp',
        'memberCount': 4,
        'isOpen': true,
      },
      'joinState': 'none',
    },
    {
      'squad': {
        'id': 'priv1',
        'name': 'Private owls',
        'iconKey': 'lamp',
        'memberCount': 1,
        'isOpen': false,
      },
      'joinState': 'none',
    },
  ];

  @override
  Future<Map<String, dynamic>> joinSquad({
    String? squadId,
    String? inviteCode,
  }) async {
    calls.add('join:$squadId');
    return {};
  }

  @override
  Future<void> requestJoinSquad(String squadId) async =>
      calls.add('request:$squadId');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

Future<void> _search(WidgetTester t, _Api api) async {
  await t.pumpWidget(
    ProviderScope(
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: MaterialApp(
        theme: HmTheme.light(),
        builder: (c, child) => HmToaster(child: child!),
        home: const SearchScreen(initialTab: 2),
      ),
    ),
  );
  await t.enterText(find.byKey(const Key('search-input')), 'owls');
  await t.pump(const Duration(milliseconds: 500));
  await t.pumpAndSettle();
}

void main() {
  test('GroupHit reads the server shape and never needs an invite code', () {
    final g = GroupHit.fromJson({
      'squad': {'id': 'a', 'name': 'N', 'memberCount': 2, 'isOpen': false},
      'joinState': 'pending',
    });
    expect(g.requested, isTrue);
    expect(g.isOpen, isFalse);
    expect(g.iconKey, 'lamp');
  });

  testWidgets('public group joins directly, private group sends a request', (
    t,
  ) async {
    final api = _Api();
    await _search(t, api);
    expect(find.text('Join'), findsOneWidget);
    expect(find.text('Request to join'), findsOneWidget);
    await t.tap(find.byKey(const Key('search-group-join-priv1')));
    await t.pumpAndSettle();
    expect(api.calls, ['request:priv1']);
    expect(
      find.byKey(const Key('search-group-requested-priv1')),
      findsOneWidget,
    );
    await t.tap(find.byKey(const Key('search-group-join-open1')));
    await t.pumpAndSettle();
    expect(api.calls, ['request:priv1', 'join:open1']);
  });
}
