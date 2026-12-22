import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

const _notice = {
  'version': 'v1',
  'summary':
      'If you join, the people who run this batch can see the items below.',
  'shared': [
    {'key': 'display_name', 'label': 'Your display name'},
    {'key': 'study_hours', 'label': 'Hours you study each week'},
    {
      'key': 'lamps_lit',
      'label': 'How many lamps you have lit on your Study Map',
    },
    {'key': 'mock_scores', 'label': 'Your mock test scores'},
  ],
  'notShared': ['Your chats, squad messages and posts'],
};

/// Only the institute calls are real; anything else a screen might call fails the test loudly.
class _FakeApi implements HmApi {
  Map<String, dynamic>? joined;
  final calls = <String>[];
  bool left = false;
  Object? previewError;

  @override
  Future<Map<String, dynamic>> previewInstituteCode(String code) async {
    calls.add('preview:$code');
    if (previewError != null) throw previewError!;
    return {
      'institutionName': 'Anna College',
      'institutionType': 'college',
      'batchName': 'Group 4 morning',
      'examCode': 'tnpsc-group-4',
      'notice': _notice,
    };
  }

  @override
  Future<Map<String, dynamic>> joinInstitute({
    required String code,
    required bool consent,
    required String noticeVersion,
  }) async {
    calls.add('join:$code:$consent:$noticeVersion');
    joined = {
      'institute': {
        'institutionName': 'Anna College',
        'institutionType': 'college',
        'batchName': 'Group 4 morning',
        'examCode': 'tnpsc-group-4',
        'joinedAt': '2026-11-30T06:00:00.000Z',
        'consentAt': '2026-11-30T06:00:00.000Z',
        'seatEndsAt': '2027-02-28T06:00:00.000Z',
        'notice': _notice,
      },
    };
    return joined!;
  }

  @override
  Future<Map<String, dynamic>> myInstitute() async =>
      left ? {'institute': null} : (joined ?? {'institute': null});

  @override
  Future<Map<String, dynamic>> leaveInstitute() async {
    calls.add('leave');
    left = true;
    return {'left': true};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(WidgetTester tester, _FakeApi api) async {
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: MaterialApp(theme: HmTheme.light(), home: const InstituteScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('codes are trimmed and upper-cased; short or odd ones are refused', () {
    expect(normaliseInstituteCode(' ab12 cd34 '), 'AB12CD34');
    expect(normaliseInstituteCode('abc'), isNull);
    expect(normaliseInstituteCode('AB-12-CD'), isNull);
    expect(normaliseInstituteCode(null), isNull);
  });

  testWidgets(
    'join: nothing is sent until the learner reads the notice and agrees',
    (tester) async {
      final api = _FakeApi();
      await _pump(tester, api);
      expect(find.byKey(const Key('institute-code-field')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('institute-code-field')),
        'ab12cd34',
      );
      await tester.tap(find.byKey(const Key('institute-check')));
      await tester.pumpAndSettle();
      expect(api.calls, ['preview:AB12CD34']);
      expect(find.text('Anna College'), findsOneWidget);
      expect(find.text('• Hours you study each week'), findsOneWidget);
      expect(
        find.text('• Your chats, squad messages and posts'),
        findsOneWidget,
      );
      // The Join button is off until the box is ticked; the box starts unticked.
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const Key('institute-agree')))
            .value,
        isFalse,
      );
      await tester.tap(
        find.byKey(const Key('institute-join')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(api.calls.where((c) => c.startsWith('join')), isEmpty);
      await tester.tap(find.byKey(const Key('institute-agree')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('institute-join')));
      await tester.pumpAndSettle();
      expect(api.calls.last, 'join:AB12CD34:true:v1');
      expect(find.byKey(const Key('my-institute')), findsOneWidget);
      expect(find.text('What your institute sees'), findsOneWidget);
    },
  );

  testWidgets('a wrong code shows the server message and joins nothing', (
    tester,
  ) async {
    final api = _FakeApi()
      ..previewError = const HmApiException(
        'INSTITUTE_CODE_INVALID',
        'That institute code is not right, or it has expired. Please check it with your institute.',
        statusCode: 404,
      );
    await _pump(tester, api);
    await tester.enterText(
      find.byKey(const Key('institute-code-field')),
      'ZZZZZZ',
    );
    await tester.tap(find.byKey(const Key('institute-check')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('institute-error')), findsOneWidget);
    expect(find.byKey(const Key('institute-consent')), findsNothing);
  });

  testWidgets(
    'leave asks first, then stops sharing and returns to the join form',
    (tester) async {
      final api = _FakeApi();
      await api.joinInstitute(
        code: 'AB12CD34',
        consent: true,
        noticeVersion: 'v1',
      );
      await _pump(tester, api);
      expect(find.byKey(const Key('my-institute')), findsOneWidget);
      expect(find.byKey(const Key('institute-ends')), findsOneWidget);
      await tester.tap(find.byKey(const Key('institute-leave')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('institute-leave-cancel')));
      await tester.pumpAndSettle();
      expect(api.calls.contains('leave'), isFalse);
      await tester.tap(find.byKey(const Key('institute-leave')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('institute-leave-confirm')));
      await tester.pumpAndSettle();
      expect(api.calls.last, 'leave');
      expect(find.byKey(const Key('institute-code-field')), findsOneWidget);
    },
  );

  testWidgets('at 200% text the consent card still builds without overflow', (
    tester,
  ) async {
    final api = _FakeApi();
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [hmApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: HmTheme.dark(),
          builder: (c, w) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: w!,
          ),
          home: const InstituteScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('institute-code-field')),
      'ab12cd34',
    );
    await tester.tap(find.byKey(const Key('institute-check')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('institute-consent')), findsOneWidget);
  });
}
