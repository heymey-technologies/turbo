// Desk: App updates card (soft and hard updates for the GitHub APK and Google Play, reworked 2026-12-03).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

class Calls {
  Calls({this.latestBuild = 482000, Map<String, Object>? values})
    : values =
          values ??
          {
            'app.android.soft_update': 1,
            'app.android.min_build': 0,
            'app.android.release_notes': 'New update screens.',
            'app.play.latest_build': 0,
            'app.play.min_build': 0,
          };

  final int latestBuild;
  final Map<String, Object> values;
  final saved = <(String, Object)>[];
  final channels = <String>[];
}

Future<Calls> pumpCard(
  WidgetTester tester, {
  Calls? calls,
  bool isAdmin = true,
}) async {
  final c = calls ?? Calls();
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        appUpdatesDeskApiProvider.overrideWithValue((
          version: (channel) async {
            c.channels.add(channel);
            return {
              'latestVersion': c.latestBuild > 0 ? '0.1.0' : '0.0.0',
              'latestBuild': c.latestBuild,
              'publishedAt': c.latestBuild > 0
                  ? '2026-12-03T10:05:00.000Z'
                  : null,
            };
          },
          settings: () async => {
            'items': [
              for (final e in c.values.entries)
                {'key': e.key, 'value': e.value},
            ],
          },
          set: (key, value) async {
            c.saved.add((key, value));
            c.values[key] = value;
          },
        )),
        settingsProvider.overrideWith((_) async => {'items': <Object>[]}),
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(child: AppUpdatesCard(isAdmin: isAdmin)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

void main() {
  test('published time reads in UTC', () {
    expect(publishedLine('2026-12-03T10:05:00.000Z'), '3 Dec 2026, 10:05 UTC');
    expect(publishedLine(null), '');
    expect(publishedLine('nope'), '');
  });

  testWidgets('shows the newest GitHub build and the policy', (tester) async {
    final c = await pumpCard(tester);
    expect(c.channels, ['sideload']);
    expect(
      find.text(
        'Newest: 0.1.0 · build 482000, published 3 Dec 2026, 10:05 UTC',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const Key('app-updates-offer')))
          .value,
      isTrue,
    );
    expect(
      find.text('Required: none. Every build can keep running.'),
      findsOneWidget,
    );
    expect(find.text('New update screens.'), findsOneWidget);
    expect(find.byKey(const Key('app-updates-release')), findsNothing);
  });

  testWidgets('requiring the newest build asks first, then saves it', (
    tester,
  ) async {
    final c = await pumpCard(tester);
    await tester.tap(find.byKey(const Key('app-updates-require')));
    await tester.pumpAndSettle();
    expect(find.text('Require build 482000?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(c.saved, isEmpty);

    await tester.tap(find.byKey(const Key('app-updates-require')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-updates-confirm')));
    await tester.pumpAndSettle();
    expect(c.saved, [('app.android.min_build', 482000)]);
    expect(
      find.text(
        'Required: build 482000. Older builds are blocked until they update.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('app-updates-require')), findsNothing);

    await tester.tap(find.byKey(const Key('app-updates-release')));
    await tester.pumpAndSettle();
    expect(c.saved.last, ('app.android.min_build', 0));
  });

  testWidgets('switching the offer off saves 0', (tester) async {
    final c = await pumpCard(tester);
    await tester.tap(find.byKey(const Key('app-updates-offer')));
    await tester.pumpAndSettle();
    expect(c.saved, [('app.android.soft_update', 0)]);
  });

  testWidgets('sets the live Play build and rejects text', (tester) async {
    final c = await pumpCard(tester);
    await tester.tap(find.byKey(const Key('app-updates-play-latest')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('app-updates-input')), 'abc');
    await tester.tap(find.byKey(const Key('app-updates-save')));
    await tester.pumpAndSettle();
    expect(c.saved, isEmpty);

    await tester.tap(find.byKey(const Key('app-updates-play-latest')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('app-updates-input')),
      '480000',
    );
    await tester.tap(find.byKey(const Key('app-updates-save')));
    await tester.pumpAndSettle();
    expect(c.saved, [('app.play.latest_build', 480000)]);
    expect(find.text('Build 480000'), findsOneWidget);
  });

  testWidgets('edits the release notes', (tester) async {
    final c = await pumpCard(tester);
    await tester.tap(find.byKey(const Key('app-updates-notes-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('app-updates-input')),
      'Faster mock tests.',
    );
    await tester.tap(find.byKey(const Key('app-updates-save')));
    await tester.pumpAndSettle();
    expect(c.saved, [('app.android.release_notes', 'Faster mock tests.')]);
    expect(find.text('Faster mock tests.'), findsOneWidget);
  });

  testWidgets('says when no release exists and offers no Require button', (
    tester,
  ) async {
    await pumpCard(tester, calls: Calls(latestBuild: 0));
    expect(find.textContaining('No release found yet'), findsOneWidget);
    expect(find.byKey(const Key('app-updates-require')), findsNothing);
  });

  testWidgets('non-Admins see the policy but cannot change it', (tester) async {
    await pumpCard(tester, isAdmin: false);
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const Key('app-updates-offer')))
          .onChanged,
      isNull,
    );
    expect(find.byKey(const Key('app-updates-require')), findsNothing);
    expect(find.byKey(const Key('app-updates-notes-edit')), findsNothing);
  });
}
