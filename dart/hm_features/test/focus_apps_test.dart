// Focus blocking with app categories (CLAUDE.md 10a, item 10): sorting, defaults, essential apps, the apps screen.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

InstalledApp app(
  String package,
  String label, {
  String category = 'other',
  bool essential = false,
}) => (
  package: package,
  label: label,
  androidCategory: category,
  essential: essential,
);

final phoneApps = [
  app('com.instagram.android', 'Instagram'),
  app('com.whatsapp', 'WhatsApp'),
  app('com.example.puzzle', 'Puzzle Quest', category: 'games'),
  app('com.flipkart.android', 'Flipkart'),
  app('com.example.notes', 'Notes'),
  app('com.google.android.dialer', 'Phone'),
  app('com.example.sms', 'Messages', essential: true),
];

final known = parseDistracting([
  {
    'packageName': 'com.instagram.android',
    'name': 'Instagram',
    'category': 'social',
    'defaultBlocked': true,
  },
  {
    'packageName': 'com.whatsapp',
    'name': 'WhatsApp',
    'category': 'chat',
    'defaultBlocked': false,
  },
  {
    'packageName': 'com.flipkart.android',
    'name': 'Flipkart',
    'category': 'shopping',
    'defaultBlocked': false,
  },
  {'packageName': 'com.bad', 'name': 'Bad', 'category': 'news'},
]);

class FakeBlocker implements FocusBlocker {
  FakeBlocker(this.apps, {this.supported = true, this.fail = false});
  final List<InstalledApp> apps;
  final bool supported;
  final bool fail;
  final icons = <String>[];

  @override
  bool get isSupported => supported;
  @override
  Stream<String> get blocked => const Stream.empty();
  @override
  Future<bool> canDrawOverlays() async => true;
  @override
  Future<bool> hasUsageAccess() async => true;
  @override
  Future<List<InstalledApp>> installedApps() async =>
      fail ? throw StateError('no') : apps;
  @override
  Future<Uint8List?> appIcon(String package) async {
    icons.add(package);
    return null;
  }

  @override
  Future<void> openOverlaySettings() async {}
  @override
  Future<void> openUsageAccess() async {}
  @override
  Future<bool> start({
    required List<String> blocked,
    required DateTime endsAt,
    required String subject,
  }) async => true;
  @override
  Future<void> stop() async {}
}

class _Prefs extends FocusPrefsNotifier {
  _Prefs(this.initial);
  final FocusPrefs initial;
  FocusPrefs? saved;
  @override
  Future<FocusPrefs> build() async => initial;
  @override
  Future<void> save(FocusPrefs p) async {
    saved = p;
    state = AsyncData(p);
  }
}

void main() {
  group('categories', () {
    test('server list first, then Android category, else Other', () {
      expect(known.length, 3, reason: 'unknown category rows are skipped');
      expect(categoryOf(phoneApps[0], known), AppCategory.social);
      expect(categoryOf(phoneApps[2], known), AppCategory.games);
      expect(categoryOf(phoneApps[4], known), AppCategory.other);
      expect(
        categoryOf(app('x.y', 'Tube', category: 'video'), const {}),
        AppCategory.video,
      );
    });

    test(
      'block all distracting picks social, games, video and shopping, never chat or essential',
      () {
        expect(allDistracting(phoneApps, known), {
          'com.instagram.android',
          'com.example.puzzle',
          'com.flipkart.android',
        });
      },
    );

    test('the first-time default respects defaultBlocked from the list', () {
      expect(defaultBlocked(phoneApps, known), {
        'com.instagram.android',
        'com.example.puzzle',
      });
    });

    test('saved choices win, and drop essential and uninstalled packages', () {
      const prefs = FocusPrefs(
        blockApps: true,
        blocked: [
          'com.whatsapp',
          'com.google.android.dialer',
          'com.gone.app',
          'com.example.sms',
        ],
      );
      expect(effectiveBlocked(prefs, phoneApps, known), {'com.whatsapp'});
      expect(
        effectiveBlocked(FocusPrefs.empty, phoneApps, known),
        defaultBlocked(phoneApps, known),
      );
    });

    test('groups in a fixed order with always-open apps last', () {
      final g = groupApps(phoneApps, known);
      expect(
        [for (final x in g) x.category],
        [
          AppCategory.social,
          AppCategory.games,
          AppCategory.shopping,
          AppCategory.chat,
          AppCategory.other,
          null,
        ],
      );
      expect(g.last.apps.map((a) => a.label), ['Phone', 'Messages']);
    });

    test('prefs keep "not chosen yet" apart from an empty list', () {
      expect(FocusPrefs.fromJson(FocusPrefs.empty.toJson()).blocked, isNull);
      const none = FocusPrefs(blockApps: true, blocked: []);
      expect(FocusPrefs.fromJson(none.toJson()).blocked, isEmpty);
      expect(FocusPrefs.fromJson('{"allowed":["a.b"]}').blocked, isNull);
      expect(FocusPrefs.fromJson('not json'), same(FocusPrefs.empty));
    });

    test('plain reasons where blocking cannot work', () {
      expect(blockingUnavailableReason(supported: true), isNull);
      expect(
        blockingUnavailableReason(
          supported: false,
          web: true,
          platform: TargetPlatform.iOS,
        )!.title,
        'iPhone cannot block apps',
      );
      expect(
        blockingUnavailableReason(
          supported: false,
          web: true,
          platform: TargetPlatform.windows,
        )!.message,
        contains('browser cannot close other apps'),
      );
    });
  });

  group('apps screen', () {
    Future<_Prefs> pumpScreen(
      WidgetTester tester, {
      FocusPrefs prefs = FocusPrefs.empty,
      FakeBlocker? blocker,
      ThemeData? theme,
      Size size = const Size(1080, 4000),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final notifier = _Prefs(prefs);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            focusBlockerProvider.overrideWithValue(
              blocker ?? FakeBlocker(phoneApps),
            ),
            focusPrefsProvider.overrideWith(() => notifier),
            distractingAppsProvider.overrideWith((_) async => known),
            secureKeyValueProvider.overrideWithValue(MemoryKeyValue()),
          ],
          child: MaterialApp(
            theme: theme ?? HmTheme.light(),
            home: const AllowedAppsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return notifier;
    }

    testWidgets('groups apps, shows defaults and keeps essentials locked', (
      tester,
    ) async {
      await pumpScreen(tester);
      expect(find.text('2 apps blocked'), findsOneWidget);
      expect(find.byKey(const Key('apps-group-social')), findsOneWidget);
      expect(find.byKey(const Key('apps-group-chat')), findsOneWidget);
      expect(find.byKey(const Key('apps-group-essential')), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsNWidgets(3));
      final insta = tester.widget<SwitchListTile>(
        find.byKey(const Key('block-com.instagram.android')),
      );
      expect(insta.value, isTrue);
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('block-com.whatsapp')))
            .value,
        isFalse,
      );
      expect(find.byType(AppIconImage), findsNWidgets(phoneApps.length));
    });

    testWidgets('block all distracting adds shopping and keeps chat open', (
      tester,
    ) async {
      final prefs = await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('apps-block-all')));
      await tester.pumpAndSettle();
      expect(prefs.saved!.blocked, [
        'com.example.puzzle',
        'com.flipkart.android',
        'com.instagram.android',
      ]);
      expect(find.text('3 apps blocked'), findsOneWidget);
      expect(find.text('Distracting apps blocked'), findsOneWidget);
    });

    testWidgets('one switch changes one app; unblock all clears the list', (
      tester,
    ) async {
      final prefs = await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('block-com.whatsapp')));
      await tester.pumpAndSettle();
      expect(prefs.saved!.blocked, contains('com.whatsapp'));
      await tester.tap(find.byKey(const Key('apps-unblock-all')));
      await tester.pumpAndSettle();
      expect(prefs.saved!.blocked, isEmpty);
      expect(find.text('No apps blocked'), findsOneWidget);
    });

    testWidgets('a category toggle blocks every app in it', (tester) async {
      final prefs = await pumpScreen(
        tester,
        prefs: const FocusPrefs(blockApps: true, blocked: []),
      );
      await tester.tap(find.byKey(const Key('apps-group-toggle-chat')));
      await tester.pumpAndSettle();
      expect(prefs.saved!.blocked, ['com.whatsapp']);
    });

    testWidgets('search narrows the list and says when nothing matches', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.enterText(find.byKey(const Key('allow-search')), 'flip');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('block-com.flipkart.android')), findsOne);
      expect(find.byKey(const Key('block-com.whatsapp')), findsNothing);
      await tester.enterText(find.byKey(const Key('allow-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No apps match "zzz".'), findsOneWidget);
    });

    testWidgets('explains plainly where blocking is not possible', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        blocker: FakeBlocker(const [], supported: false),
      );
      expect(find.byKey(const Key('apps-unsupported')), findsOneWidget);
    });

    testWidgets('offers a retry when the app list cannot be read', (
      tester,
    ) async {
      await pumpScreen(tester, blocker: FakeBlocker(const [], fail: true));
      expect(find.byKey(const Key('apps-error')), findsOneWidget);
    });

    testWidgets('works at 200% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('2 apps blocked'), findsOneWidget);
    });

    for (final (name, theme) in [
      ('light', HmTheme.light()),
      ('dark', HmTheme.dark()),
    ]) {
      testWidgets('focus apps golden ($name)', (tester) async {
        await pumpScreen(tester, theme: theme, size: const Size(1080, 2400));
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/focus_apps_$name.png'),
        );
      });
      testWidgets('focus apps golden ($name, 200% text)', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpScreen(tester, theme: theme, size: const Size(1080, 2400));
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/focus_apps_${name}_large_text.png'),
        );
      });
    }
  });
}
