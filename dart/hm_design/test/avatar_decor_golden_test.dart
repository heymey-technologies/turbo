@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// Every background pattern inside a round avatar with a frame ring, light and dark, 100% and 200% text.
/// Regenerate on Linux: flutter test --update-goldens --tags golden test/avatar_decor_golden_test.dart
void main() {
  const patterns = ['gradient', 'dots', 'waves', 'aurora', 'rays', 'grid'];
  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
      testWidgets('avatar backgrounds golden ($name$suffix)', (tester) async {
        tester.view.physicalSize = const Size(412, 420);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                body: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final (i, p) in patterns.indexed)
                      HmAvatar(
                        name: 'Asha K',
                        size: 96,
                        decor: HmAvatarDecor(
                          frame: const [Color(0xFFB8860B), Color(0xFFFFE08A)],
                          rarity: HmRarity.values[i % 4],
                          background: HmAvatarBackground(
                            pattern: p,
                            colors: const [
                              Color(0xFF0F2A3D),
                              Color(0xFF3DDC97),
                              Color(0xFF4F8CFF),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/avatar_backgrounds_$name$suffix.png'),
        );
      });
    }
  }
}
