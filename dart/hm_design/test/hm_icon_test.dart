import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(
  Widget child, {
  ThemeData? theme,
  double scale = 1,
  bool calm = false,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme ?? HmTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 400),
      textScaler: TextScaler.linear(scale),
    ),
    child: HmModes(
      calm: calm,
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

class _Toggle extends StatefulWidget {
  const _Toggle();
  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  bool on = false;
  @override
  Widget build(BuildContext context) => HmIconButton(
    name: HmIconName.like,
    active: on,
    count: on ? 4 : 3,
    onTap: () => setState(() => on = !on),
  );
}

Widget _row() => Wrap(
  spacing: 4,
  runSpacing: 4,
  children: [
    for (final n in HmIconName.values) ...[
      HmIconButton(name: n, onTap: () {}, count: 12),
      HmIconButton(name: n, onTap: () {}, active: true, count: 12),
    ],
    for (final (i, ic) in [
      Icons.menu_book_rounded,
      Icons.rocket_launch_rounded,
    ].indexed)
      HmGroupTile(
        icon: ic,
        tint: i == 0 ? const Color(0xFF3B82F6) : const Color(0xFFE5A100),
      ),
  ],
);

void main() {
  testWidgets('tap toggles active state and shows the count', (t) async {
    await t.pumpWidget(_app(const _Toggle()));
    expect(find.bySemanticsLabel('Like, 3'), findsOneWidget);
    await t.tap(find.byType(HmIconButton));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('Like, 4'), findsOneWidget);
    await t.pump(HmIconButton.popDuration);
    final sem = t.getSemantics(find.byType(HmIconButton));
    expect(sem.flagsCollection.isSelected, isNot(0));
  });

  testWidgets('tap target is at least 48 dp', (t) async {
    await t.pumpWidget(
      _app(HmIconButton(name: HmIconName.share, onTap: () {})),
    );
    final size = t.getSize(find.byType(HmIconButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('reduce motion: no pop, no sparks, state swaps at once', (
    t,
  ) async {
    await t.pumpWidget(_app(const _Toggle(), calm: true));
    await t.tap(find.byType(HmIconButton));
    await t.pump();
    expect(
      find.descendant(
        of: find.byType(HmIconButton),
        matching: find.byType(AnimatedBuilder),
      ),
      findsNothing,
    );
    expect(find.bySemanticsLabel('Like, 4'), findsOneWidget);
  });

  testWidgets('motion on: pop runs and runs, then settles', (t) async {
    await t.pumpWidget(_app(const _Toggle()));
    await t.tap(find.byType(HmIconButton));
    await t.pump(const Duration(milliseconds: 60));
    expect(t.hasRunningAnimations, isTrue);
    await t.pump(const Duration(milliseconds: 700));
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('every icon name has distinct inactive and spoken label', (
    t,
  ) async {
    await t.pumpWidget(_app(_row()));
    for (final n in HmIconName.values) {
      expect(find.bySemanticsLabel('${n.label}, 12'), findsWidgets);
    }
  });

  for (final scale in [1.0, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets(
        'golden icons ${(scale * 100).round()} ${dark ? 'dark' : 'light'}',
        (t) async {
          t.view.physicalSize = const Size(400, 900);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          await t.pumpWidget(
            _app(
              SingleChildScrollView(child: _row()),
              theme: dark ? HmTheme.dark() : HmTheme.light(),
              scale: scale,
            ),
          );
          await t.pump();
          expect(t.takeException(), isNull);
          await expectLater(
            find.byType(Scaffold),
            matchesGoldenFile(
              'goldens/icons_${dark ? 'dark' : 'light'}_${(scale * 100).round()}.png',
            ),
          );
        },
      );
    }
  }
}
