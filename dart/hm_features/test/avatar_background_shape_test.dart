import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// A background must live inside the round avatar. These walk the screens that show your own avatar with a
/// background on and check that no rectangular decorated box sits directly behind the avatar.
const _decor = HmAvatarDecor(
  frame: [Color(0xFFB8860B), Color(0xFFFFE08A)],
  rarity: HmRarity.rare,
  background: HmAvatarBackground(
    pattern: 'aurora',
    colors: [Color(0xFF0F2A3D), Color(0xFF3DDC97), Color(0xFF4F8CFF)],
  ),
);

/// True when [d] paints a filled rectangle (not a circle).
bool _paintsRect(Widget w) {
  if (w is ColoredBox) return true;
  if (w is DecoratedBox) {
    final d = w.decoration;
    return d is BoxDecoration &&
        d.shape == BoxShape.rectangle &&
        (d.color != null || d.gradient != null) &&
        d.borderRadius == null;
  }
  return false;
}

void expectNoSquareBehind(WidgetTester tester, Finder avatar) {
  expect(avatar, findsWidgets);
  for (final e in avatar.evaluate()) {
    // The nearest widgets above the avatar up to the first layout box must not paint a square tile.
    var depth = 0;
    e.visitAncestorElements((a) {
      final w = a.widget;
      if (w is InkWell || w is Semantics || w is ExcludeSemantics) return true;
      if (w is Padding || w is Align || w is Center || w is SizedBox) {
        return ++depth < 4;
      }
      expect(
        _paintsRect(w),
        isFalse,
        reason: 'a square ${w.runtimeType} sits behind the avatar',
      );
      return false;
    });
  }
}

void main() {
  final over = [myAvatarDecorProvider.overrideWithValue(_decor)];

  testWidgets('side sheet: the avatar is a round disc with its background', (
    tester,
  ) async {
    final h = Harness(extra: over);
    await tester.pumpWidget(
      h.app(const Scaffold(body: ProfileSideSheet(links: SideSheetLinks()))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hm-avatar-disc')), findsOneWidget);
    expect(
      tester.widget(find.byKey(const Key('hm-avatar-disc'))),
      isA<ClipOval>(),
    );
    expectNoSquareBehind(tester, find.byType(HmAvatarStage));
    // The banner is a full-width soft gradient, not a tile.
    final banner = tester.widget<Container>(
      find.byKey(const Key('sheet-banner')),
    );
    expect((banner.decoration! as BoxDecoration).gradient, isNotNull);
  });

  testWidgets('profile header: round disc, no square behind it', (
    tester,
  ) async {
    final h = Harness(extra: over);
    await tester.pumpWidget(h.app(const Scaffold(body: ProfileTab())));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hm-avatar-disc')), findsWidgets);
    expectNoSquareBehind(tester, find.byType(HmAvatarStage));
  });
}
