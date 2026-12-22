// r21 bolt D: Desk review of questions read from official papers.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_desk/hm_desk.dart';

class _Api implements HmApi {
  final calls = <String>[];
  @override
  Future<Map<String, dynamic>> updateDeskPaperQuestion(
    String id,
    Map<String, Object?> patch,
  ) async {
    calls.add('patch:${patch['correctOptionId']}');
    return {};
  }

  @override
  Future<Map<String, dynamic>> decideDeskPaperQuestion(
    String id,
    Map<String, Object?> body,
  ) async {
    calls.add('decide:${body['decision']}');
    return {};
  }

  @override
  Future<Map<String, dynamic>> deskPaperQuestions({
    String status = 'pending',
    String? examCode,
    String sort = 'default',
    double? maxConfidence,
    bool duplicatesOnly = false,
    String? cursor,
    String? reviewState,
  }) async => <String, dynamic>{
    'items': <Object?>[],
    'counts': <String, Object?>{},
  };

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

const _q = {
  'id': '0199f5a0-0001-7000-8000-000000000001',
  'status': 'pending',
  'sourceTitle': 'Group 4 paper',
  'year': 2025,
  'questionNo': 2,
  'stem': 'How many sides does the shape in the figure have?',
  'options': [
    {'id': 'A', 'text': 'Three'},
    {'id': 'B', 'text': 'Four'},
  ],
  'correctOptionId': 'B',
  'answerKeySource': 'https://www.tnpsc.gov.in/key.pdf',
  'sourceUrl': 'https://www.tnpsc.gov.in/paper.pdf',
  'imageUrls': ['https://res.cloudinary.com/demo/image/upload/fig.webp'],
};

void main() {
  testWidgets(
    'shows the figure, the key answer and its source; approve sends the decision',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = _Api();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [hmApiProvider.overrideWithValue(api)],
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: PaperQuestionCard(question: _q),
              ),
            ),
          ),
        ),
      );
      expect(
        find.byKey(
          const Key(
            'pq-image-https://res.cloudinary.com/demo/image/upload/fig.webp',
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('Answer B, from the official key.'), findsOneWidget);
      expect(find.textContaining('tnpsc.gov.in/paper.pdf'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('pq-approve')));
      await tester.tap(find.byKey(const Key('pq-approve')));
      await tester.pump();
      expect(api.calls, ['patch:B', 'decide:approve']);
    },
  );
}
