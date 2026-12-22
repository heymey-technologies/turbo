import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

/// Error and loading states of the main learning screens at 200% text (360 dp wide): no overflow, and a way
/// to retry. Image goldens for these need CI Linux; these tests only check layout.
class _AlertsStub extends ExamAlertsController {
  _AlertsStub({required this.fail});
  final bool fail;
  @override
  Future<ExamAlertsState> build() => fail
      ? Future.error(Exception('offline'))
      : Completer<ExamAlertsState>().future;
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    List<Override> extra,
    Widget home,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = Harness(extra: extra);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: h.container,
        child: MaterialApp(
          theme: HmTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<T> failing<T>() => Future<T>.error(Exception('offline'));
  Future<T> waiting<T>() => Completer<T>().future;

  final screens = <String, (List<Override> Function(bool), Widget)>{
    'readiness': (
      (fail) => [
        readinessProvider.overrideWith((ref) => fail ? failing() : waiting()),
      ],
      const ReadinessScreen(),
    ),
    'lesson reader': (
      (fail) => [
        lessonProvider.overrideWith((ref, id) => fail ? failing() : waiting()),
      ],
      const LessonScreen(topicId: 't-1'),
    ),
    'study map': (
      (fail) => [
        studyMapProvider.overrideWith(
          (ref, code) => fail ? failing() : waiting(),
        ),
      ],
      Scaffold(body: StudyMapTab(onOpenTopic: (_) {})),
    ),
    'PYQ vault': (
      (fail) => [
        pyqFacetsProvider.overrideWith(
          (ref, code) => fail ? failing() : waiting(),
        ),
      ],
      PyqVaultScreen(examCode: 'tnpsc-group-4', onPractise: (_) {}),
    ),
    'Exam Hall': (
      (fail) => [
        mockListProvider.overrideWith(
          (ref, code) => fail ? failing() : waiting(),
        ),
      ],
      const ExamHallScreen(),
    ),
    'Alerts': (
      (fail) => [
        examAlertsProvider.overrideWith(() => _AlertsStub(fail: fail)),
      ],
      const ExamAlertsScreen(),
    ),
    'Store': (
      (fail) => [
        catalogueProvider.overrideWith((ref) => fail ? failing() : waiting()),
      ],
      const StoreScreen(),
    ),
    'Play': (
      (fail) => [
        dailySpinProvider.overrideWith((ref) => fail ? failing() : waiting()),
        gameRulesProvider.overrideWith((ref) => fail ? failing() : waiting()),
        myProgressProvider.overrideWith((ref) => fail ? failing() : waiting()),
      ],
      const Scaffold(body: PlayTab()),
    ),
  };

  for (final e in screens.entries) {
    for (final fail in [true, false]) {
      testWidgets('${e.key} ${fail ? 'error' : 'loading'} at 200% text', (
        tester,
      ) async {
        await pump(tester, e.value.$1(fail), e.value.$2);
        expect(tester.takeException(), isNull);
        if (fail && e.key != 'Play') {
          expect(find.text('Try again'), findsWidgets);
        }
      });
    }
  }
}
