import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// Avatar tiers, Pro backgrounds and the snapping carousel.
void main() {
  Widget app(
    Widget child, {
    bool reduceMotion = false,
    bool lite = false,
    double textScale = 1,
    bool dark = false,
  }) => MaterialApp(
    theme: dark ? HmTheme.dark() : HmTheme.light(),
    home: HmModes(
      lite: lite,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    ),
  );

  const bg = HmAvatarBackground(
    pattern: 'aurora',
    colors: [Color(0xFF0F2A3D), Color(0xFF3DDC97), Color(0xFF4F8CFF)],
    rarity: HmRarity.epic,
  );

  group('HmRarity', () {
    test('parses names and falls back to common', () {
      expect(HmRarity.parse('legendary'), HmRarity.legendary);
      expect(HmRarity.parse('mystery'), HmRarity.common);
      expect(HmRarity.parse(null), HmRarity.common);
    });

    test('only epic and legendary move', () {
      expect(HmRarity.values.where((r) => r.animated), [
        HmRarity.epic,
        HmRarity.legendary,
      ]);
    });
  });

  group('HmAvatar with a decor', () {
    testWidgets('every tier and every pattern draws without errors', (
      tester,
    ) async {
      for (final r in HmRarity.values) {
        for (final pattern in const [
          'gradient',
          'dots',
          'waves',
          'aurora',
          'rays',
          'grid',
          'unknown_future_pattern',
        ]) {
          await tester.pumpWidget(
            app(
              HmAvatar(
                name: 'Asha K',
                size: 96,
                decor: HmAvatarDecor(
                  frame: const [Color(0xFFB8860B), Color(0xFFFFE08A)],
                  rarity: r,
                  background: HmAvatarBackground(
                    pattern: pattern,
                    colors: const [Color(0xFFFFE2B0), Color(0xFFF59E0B)],
                  ),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 700));
          expect(tester.takeException(), isNull, reason: '$r $pattern');
        }
      }
    });

    testWidgets('a plain decor keeps the old ring', (tester) async {
      await tester.pumpWidget(
        app(const HmAvatar(name: 'Asha', decor: HmAvatarDecor())),
      );
      expect(find.byType(HmAvatarStage), findsNothing);
    });

    testWidgets('a background shows with any picture, even initials only', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const HmAvatar(
            name: 'Meena',
            avatarKey: 'not_a_real_key',
            decor: HmAvatarDecor(background: bg),
          ),
        ),
      );
      expect(find.byType(HmAvatarStage), findsOneWidget);
      expect(find.text('M'), findsOneWidget);
    });

    testWidgets('the background is clipped to a circle, never a square', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const HmAvatar(
            name: 'Meena',
            size: 120,
            decor: HmAvatarDecor(background: bg),
          ),
        ),
      );
      final disc = find.byKey(const Key('hm-avatar-disc'));
      expect(tester.widget(disc), isA<ClipOval>());
      // The background paints inside the disc, and the disc is square-boxed only by layout: its clip is an oval.
      expect(
        find.descendant(
          of: disc,
          matching: find.byKey(const Key('hm-avatar-background')),
        ),
        findsOneWidget,
      );
      final size = tester.getSize(disc);
      expect(size.width, size.height);
      expect(size.width, lessThan(120));
    });

    testWidgets('epic frames animate, and stop under reduce-motion', (
      tester,
    ) async {
      const decor = HmAvatarDecor(rarity: HmRarity.epic, background: bg);
      await tester.pumpWidget(app(const HmAvatar(name: 'A', decor: decor)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        app(const HmAvatar(name: 'A', decor: decor), reduceMotion: true),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('Lite Mode stops the shimmer too', (tester) async {
      await tester.pumpWidget(
        app(
          const HmAvatar(
            name: 'A',
            decor: HmAvatarDecor(rarity: HmRarity.legendary),
          ),
          lite: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('rare frames and still backgrounds never run a ticker', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const HmAvatar(
            name: 'A',
            decor: HmAvatarDecor(
              rarity: HmRarity.rare,
              background: HmAvatarBackground(
                pattern: 'dots',
                colors: [Color(0xFFFFF4E0), Color(0xFFB5472B)],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('HmSnapCarousel', () {
    Widget carousel({
      int page = 0,
      ValueChanged<int>? onChanged,
      bool reduceMotion = false,
      double textScale = 1,
    }) => app(
      SizedBox(
        width: 360,
        child: HmSnapCarousel(
          label: 'Plan',
          height: 200,
          page: page,
          onPageChanged: onChanged,
          itemCount: 3,
          itemBuilder: (_, i) => Card(
            key: Key('card-$i'),
            child: Center(child: Text('Card $i')),
          ),
        ),
      ),
      reduceMotion: reduceMotion,
      textScale: textScale,
    );

    testWidgets('neighbours peek in and the middle card is full size', (
      tester,
    ) async {
      await tester.pumpWidget(carousel());
      await tester.pumpAndSettle();
      // Global corners are transformed, so their gap is the painted width.
      double painted(String key) =>
          tester.getBottomRight(find.byKey(Key(key))).dx -
          tester.getTopLeft(find.byKey(Key(key))).dx;
      final full = painted('card-0');
      double scaleOf(String k) => painted(k) / full;
      expect(scaleOf('card-0'), closeTo(1.0, 0.001));
      expect(scaleOf('card-1'), closeTo(0.94, 0.005));
      // The next card starts inside the 360 dp view, so a bit of it shows.
      expect(
        tester.getTopLeft(find.byKey(const Key('card-1'))).dx,
        lessThan(tester.getRect(find.byType(HmSnapCarousel)).right),
      );
    });

    testWidgets('a swipe snaps to the next card and ticks the haptics once', (
      tester,
    ) async {
      final ticks = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            ticks.add('${call.arguments}');
          }
          return null;
        },
      );
      final seen = <int>[];
      await tester.pumpWidget(carousel(onChanged: seen.add));
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(seen, [1]);
      expect(ticks, hasLength(1));
      // At rest the landed card is centred: equal space either side.
      final rect = tester.getRect(find.byKey(const Key('card-1')));
      expect(
        (rect.center.dx - tester.getCenter(find.byType(HmSnapCarousel)).dx)
            .abs(),
        lessThan(2),
      );
    });

    testWidgets('there is no bounce past the last card', (tester) async {
      await tester.pumpWidget(carousel(page: 2));
      await tester.pumpAndSettle();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      final end = position.maxScrollExtent;
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pump();
      expect(position.pixels, lessThanOrEqualTo(end));
      await tester.pumpAndSettle();
      expect(position.pixels, end);
    });

    testWidgets('a dot is a labelled 48 dp target that moves the carousel', (
      tester,
    ) async {
      final seen = <int>[];
      await tester.pumpWidget(carousel(onChanged: seen.add));
      expect(find.bySemanticsLabel('Plan 2 of 3'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('carousel-dot-1'))).shortestSide,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.byKey(const Key('carousel-dot-2')));
      await tester.pumpAndSettle();
      expect(seen, [2]);
      expect(
        tester.getRect(find.byKey(const Key('card-2'))).center.dx,
        closeTo(tester.getCenter(find.byType(HmSnapCarousel)).dx, 2),
      );
    });

    testWidgets('reduce-motion jumps and keeps every card the same size', (
      tester,
    ) async {
      await tester.pumpWidget(carousel(reduceMotion: true));
      final scales = tester
          .widgetList<Transform>(
            find.ancestor(
              of: find.byKey(const Key('card-1')),
              matching: find.byType(Transform),
            ),
          )
          .map((t) => t.transform.entry(0, 0));
      expect(scales.every((x) => (x - 1).abs() < 0.001), isTrue);
      await tester.pumpWidget(carousel(page: 2, reduceMotion: true));
      await tester.pump();
      expect(
        tester.getRect(find.byKey(const Key('card-2'))).center.dx,
        closeTo(tester.getCenter(find.byType(HmSnapCarousel)).dx, 2),
      );
    });

    testWidgets('200% text does not overflow', (tester) async {
      await tester.pumpWidget(carousel(textScale: 2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
