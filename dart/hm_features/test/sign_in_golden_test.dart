import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// r24 sign-in goldens: the sign-in screen (password, Google, passkey), choosing the first password, and the
/// reset screen, in light and dark at 100% and 200% text.
/// Regenerate on the CI Linux runner (update-goldens workflow) or with:
/// flutter test --update-goldens test/sign_in_golden_test.dart
void main() {
  final screens = <(String, void Function(OnboardingController))>[
    ('sign_in', (c) => c.startSignIn()),
    (
      'create_password',
      (c) {
        c.startSignIn();
        c.useEmailCode();
      },
    ),
    ('reset_password', (c) => c.startSignIn()),
  ];
  final themes = [('light', HmTheme.light()), ('dark', HmTheme.dark())];

  for (final (name, open) in screens) {
    for (final (themeName, theme) in themes) {
      for (final scale in [1.0, 2.0]) {
        final tag = scale == 1 ? themeName : '${themeName}_200';
        testWidgets('sign-in $name golden ($tag)', (tester) async {
          tester.view.physicalSize = Size(412, scale == 1 ? 1100 : 2600);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final h = Harness();
          h.onboarding.codeNeedsPassword = true;
          await tester.pumpWidget(
            h.app(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: const OnboardingFlow(),
                ),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          open(h.controller);
          await tester.pumpAndSettle();
          if (name == 'create_password') {
            await h.controller.requestCode('priya@example.com');
            await h.controller.verifyCode('123456');
          }
          if (name == 'reset_password') {
            await h.controller.forgotPassword('priya@example.com');
          }
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(OnboardingFlow),
            matchesGoldenFile('goldens/sign_in_${name}_$tag.png'),
          );
        });
      }
    }
  }
}
