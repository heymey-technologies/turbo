import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

void main() {
  Future<List<Map<String, Object?>>> pumpEditor(
    WidgetTester tester, {
    HmApiException? error,
  }) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sent = <Map<String, Object?>>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expoQuestionSaverProvider.overrideWithValue((body) async {
            sent.add(body);
            if (error != null) throw error;
            return {'id': 'q-1'};
          }),
        ],
        child: MaterialApp(
          theme: HmTheme.light(),
          home: const ExpoQuestionEditor(),
        ),
      ),
    );
    return sent;
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('expo-q-set')),
      'expo-challenge-ssc-cgl',
    );
    await tester.enterText(
      find.byKey(const Key('expo-q-stem')),
      'What comes next: 2, 4, 8, 16?',
    );
    await tester.enterText(find.byKey(const Key('expo-q-opt-0')), '24');
    await tester.enterText(find.byKey(const Key('expo-q-opt-1')), '32');
    await tester.tap(find.text('B'));
    await tester.enterText(
      find.byKey(const Key('expo-q-explanation')),
      'Each number doubles.',
    );
    await tester.pump();
  }

  testWidgets('saves the set, the filled options and the right answer', (
    tester,
  ) async {
    final sent = await pumpEditor(tester);
    await fill(tester);
    await tester.tap(find.byKey(const Key('expo-q-save')));
    await tester.pumpAndSettle();
    final body = sent.single;
    expect(body['setName'], 'expo-challenge-ssc-cgl');
    expect(body['correctOptionId'], 'B');
    expect(body['active'], isTrue);
    expect(body['options'], [
      {'id': 'A', 'text': '24'},
      {'id': 'B', 'text': '32'},
    ]);
    expect(body.containsKey('imageUrl'), isFalse);
  });

  testWidgets('shows the server reason when a save is refused', (tester) async {
    await pumpEditor(
      tester,
      error: const HmApiException(
        'VALIDATION_FAILED',
        'Describe the picture for screen readers.',
        statusCode: 400,
      ),
    );
    await fill(tester);
    await tester.tap(find.byKey(const Key('expo-q-save')));
    await tester.pumpAndSettle();
    expect(
      find.text('Describe the picture for screen readers.'),
      findsOneWidget,
    );
  });
}
