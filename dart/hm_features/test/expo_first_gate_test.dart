import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

/// Stall flow: the Expo Challenge welcome comes before onboarding, once per device.
void main() {
  Widget host(MemoryKeyValue kv, {Widget? child}) => ProviderScope(
    overrides: [secureKeyValueProvider.overrideWithValue(kv)],
    child: MaterialApp(
      home: ExpoFirstGate(child: child ?? const Text('onboarding-here')),
    ),
  );

  testWidgets('a new device sees the challenge welcome before onboarding', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(MemoryKeyValue()));
    await tester.pumpAndSettle();
    expect(find.text('Play the Expo Challenge'), findsOneWidget);
    expect(find.text('onboarding-here'), findsNothing);
    // Play needs the 18+ tick; nothing starts without it.
    expect(
      tester
          .widget<HmPrimaryButton>(find.byKey(const Key('expo-welcome-play')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('expo-age-confirm')));
    await tester.pump();
    expect(
      tester
          .widget<HmPrimaryButton>(find.byKey(const Key('expo-welcome-play')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('"Set up my account" leads to onboarding and is remembered', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final kv = MemoryKeyValue();
    await tester.pumpWidget(host(kv));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('expo-welcome-skip')));
    await tester.tap(find.byKey(const Key('expo-welcome-skip')));
    await tester.pumpAndSettle();
    expect(find.text('onboarding-here'), findsOneWidget);
    // Next launch goes straight to onboarding.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(kv));
    await tester.pumpAndSettle();
    expect(find.text('onboarding-here'), findsOneWidget);
    expect(find.text('Play the Expo Challenge'), findsNothing);
  });
}
