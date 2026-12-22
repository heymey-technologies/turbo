@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements HmApi {
  @override
  Future<Map<String, dynamic>> automationLog({
    String? kind,
    bool? undone,
    int limit = 50,
    int offset = 0,
  }) async => {
    'items': [
      {
        'id': 3,
        'kind': 'question_taken_down',
        'ref': 'd3',
        'examCode': 'tnpsc-group-4',
        'summary':
            'Taken down after 2 learner reports; back in the manual queue.',
        'payload': <String, Object?>{},
        'createdAt': '2026-12-02T21:40:00.000Z',
        'undoneAt': null,
      },
      {
        'id': 2,
        'kind': 'alert_published',
        'ref': 'a2',
        'examCode': 'ctet',
        'summary':
            'Published an Exam Alert from the official page: CTET notification',
        'payload': <String, Object?>{},
        'createdAt': '2026-12-02T21:35:00.000Z',
        'undoneAt': null,
      },
      {
        'id': 1,
        'kind': 'question_published',
        'ref': 'd1',
        'examCode': 'upsc-cse',
        'summary':
            'Published an auto-checked question from an official upsc-cse paper.',
        'payload': <String, Object?>{},
        'createdAt': '2026-12-02T21:30:00.000Z',
        'undoneAt': '2026-12-03T05:00:00.000Z',
      },
    ],
    'total': 3,
  };

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// Goldens for Desk "Automation log": light and dark, 100% and 200% text.
void main() {
  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
      testWidgets('desk automation log golden ($name$suffix)', (tester) async {
        tester.view.physicalSize = Size(
          scale > 1 ? 900 : 1200,
          scale > 1 ? 3600 : 1700,
        );
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            retry: (_, _) => null,
            overrides: [hmApiProvider.overrideWithValue(_Api())],
            child: MaterialApp(
              theme: theme,
              debugShowCheckedModeBanner: false,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: const Scaffold(body: AutomationLogScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(AutomationLogScreen),
          matchesGoldenFile('goldens/automation_log_$name$suffix.png'),
        );
      });
    }
  }
}
