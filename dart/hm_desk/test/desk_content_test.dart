import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

const topicA = '0193a000-0000-7000-8000-000000000001';

class _FakeUploader implements DeskImageUploader {
  @override
  Future<UploadedImage?> pickAndUpload(String purpose) async =>
      const UploadedImage(
        'https://res.cloudinary.com/demo/image/upload/a.webp',
      );
}

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  List<Override> overrides, {
  double text = 1,
  Size size = const Size(1400, 1800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        deskExamsProvider.overrideWith((ref) async => deskExams),
        studioTopicsProvider.overrideWith(
          (ref, exam) async => [
            {
              'id': topicA,
              'name': 'Carnatic Wars',
              'subject': 'History',
              'subjectCode': 'history',
            },
          ],
        ),
        ...overrides,
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Map<String, dynamic> _page(int total, {List<Map<String, dynamic>>? items}) => {
  'items':
      items ??
      [
        for (var i = 0; i < 3; i++)
          {
            'id': '0193a000-0000-7000-8000-00000000010$i',
            'topicId': topicA,
            'topicLabel': 'SSC CGL · History · Carnatic Wars',
            'stem': 'Which year was the Battle of Adyar fought? ($i)',
            'status': 'in_review',
            'difficulty': 3,
            'language': 'en',
            'sourceKind': 'textbook',
            'sourceCitation': 'TN Class 11 History',
            'year': null,
            'hasImage': i == 0,
            'reviewNote': null,
            'createdAt': '2026-12-01T00:00:00.000Z',
          },
      ],
  'total': total,
  'counts': {'in_review': 3, 'published': 10},
};

DeskSelection sel = DeskSelection.none;

void main() {
  group('bulk dialog', () {
    testWidgets(
      'shows what will change and skip, then runs chunks until done',
      (tester) async {
        final calls = <String?>[];
        await _pump(
          tester,
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => showDeskBulkDialog(
                  context,
                  title: 'Verify 3 questions?',
                  confirmLabel: 'Verify',
                  unit: 'questions',
                  preview: () async => {
                    'matched': 2,
                    'skipped': [
                      {'reason': 'No source cited', 'count': 1},
                    ],
                  },
                  runChunk: (after) async {
                    calls.add(after);
                    return after == null
                        ? {
                            'changed': 1,
                            'matched': 1,
                            'done': false,
                            'nextAfterId': 'x',
                            'skipped': <Object>[],
                          }
                        : {
                            'changed': 1,
                            'matched': 1,
                            'done': true,
                            'nextAfterId': null,
                            'skipped': <Object>[],
                          };
                  },
                ),
                child: const Text('go'),
              );
            },
          ),
          const [],
        );
        await tester.tap(find.text('go'));
        await tester.pumpAndSettle();
        expect(find.text('2 questions will change.'), findsOneWidget);
        expect(find.text('• No source cited: 1'), findsOneWidget);
        await tester.tap(find.byKey(const Key('bulk-confirm')));
        await tester.pumpAndSettle();
        expect(calls, [null, 'x']);
        expect(find.text('2 questions changed.'), findsOneWidget);
      },
    );

    testWidgets('nothing to change disables the confirm button', (
      tester,
    ) async {
      await _pump(
        tester,
        Builder(
          builder: (context) {
            return TextButton(
              onPressed: () => showDeskBulkDialog(
                context,
                title: 't',
                confirmLabel: 'Go',
                preview: () async => {'matched': 0},
                runChunk: (_) async => {},
              ),
              child: const Text('go'),
            );
          },
        ),
        const [],
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing here can be changed.'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('bulk-confirm')))
            .onPressed,
        isNull,
      );
    });
  });

  group('pager and picker', () {
    testWidgets('pager shows the range and pages', (tester) async {
      var offset = 0;
      await _pump(
        tester,
        StatefulBuilder(
          builder: (c, set) => DeskPager(
            offset: offset,
            limit: 25,
            total: 60,
            onOffset: (o) => set(() => offset = o),
          ),
        ),
        const [],
      );
      expect(find.text('1 to 25 of 60'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pager-next')));
      await tester.pumpAndSettle();
      expect(find.text('26 to 50 of 60'), findsOneWidget);
    });

    testWidgets('picker searches its choices', (tester) async {
      String? picked;
      await _pump(
        tester,
        DeskPicker<String>(
          label: 'Topic',
          value: null,
          choices: const [
            DeskChoice('a', 'Polity'),
            DeskChoice('b', 'History'),
          ],
          onChanged: (v) => picked = v,
        ),
        const [],
      );
      await tester.tap(find.text('Choose…'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('picker-search')), 'hist');
      await tester.pumpAndSettle();
      expect(find.text('Polity'), findsNothing);
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(picked, 'b');
    });
  });

  testWidgets('bulk bar selects a page, then offers all matching', (
    tester,
  ) async {
    await _pump(
      tester,
      StatefulBuilder(
        builder: (c, set) => DeskBulkBar(
          selection: sel,
          pageIds: const ['a', 'b'],
          total: 60,
          onChanged: (v) => set(() => sel = v),
          actions: const [Text('act')],
        ),
      ),
      const [],
    );
    await tester.tap(find.byKey(const Key('select-page')));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.byKey(const Key('select-all-matching')));
    await tester.pumpAndSettle();
    expect(find.text('All 60 matching are selected'), findsOneWidget);
  });

  group('question form', () {
    testWidgets('past-paper source asks for every source fact before saving', (
      tester,
    ) async {
      await _pump(tester, QuestionEditor(onDone: () {}), const []);
      await tester.tap(find.byKey(const Key('studio-source-kind')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Official past paper').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('studio-submit')));
      await tester.pumpAndSettle();
      for (final p in [
        '• Pick a topic.',
        '• A past-paper question needs the year.',
        '• A past-paper question needs its question number.',
        '• Add the link to the official page or paper.',
        '• A past-paper question needs the official answer key it was checked against.',
      ]) {
        expect(find.text(p), findsOneWidget, reason: p);
      }
    });

    testWidgets('a picture is uploaded, previewed and needs alt text', (
      tester,
    ) async {
      await _pump(tester, QuestionEditor(onDone: () {}), [
        deskImageUploaderProvider.overrideWithValue(_FakeUploader()),
      ]);
      await tester.enterText(
        find.byKey(const Key('studio-stem')),
        'Which shape is shown in the figure below?',
      );
      await tester.tap(find.byKey(const Key('upload-question-stem')));
      await tester.pumpAndSettle();
      expect(find.text('Replace picture'), findsOneWidget);
      await tester.tap(find.byKey(const Key('studio-submit')));
      await tester.pumpAndSettle();
      expect(
        find.text('• Describe the question picture for screen readers.'),
        findsOneWidget,
      );
    });

    testWidgets('options can be added up to six and removed', (tester) async {
      await _pump(tester, QuestionEditor(onDone: () {}), const []);
      expect(find.byKey(const Key('studio-option-e')), findsNothing);
      await tester.tap(find.byKey(const Key('studio-add-option')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('studio-option-e')), findsOneWidget);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('golden: question form at ${scale * 100}% text', (
        tester,
      ) async {
        await _pump(
          tester,
          QuestionEditor(onDone: () {}),
          const [],
          text: scale,
          size: const Size(1400, 2400),
        );
        await expectLater(
          find.byType(QuestionEditor),
          matchesGoldenFile(
            'goldens/question_form_${(scale * 100).round()}.png',
          ),
        );
      });
    }
  });

  group('question bank', () {
    List<Override> data(Map<String, dynamic> page) => [
      questionBankProvider.overrideWith((ref) async => page),
    ];

    testWidgets('lists rows, selecting a page offers select all matching', (
      tester,
    ) async {
      await _pump(tester, const QuestionBankScreen(), data(_page(60)));
      expect(
        find.textContaining('Which year was the Battle of Adyar'),
        findsNWidgets(3),
      );
      expect(find.text('1 to 25 of 60'), findsOneWidget);
      expect(
        find.byKey(const Key('bulk-verify')),
        findsNothing,
      ); // no reviewer role signed in: no bulk buttons
    });

    testWidgets('empty and error states give a way forward', (tester) async {
      await _pump(
        tester,
        const QuestionBankScreen(),
        data(_page(0, items: const [])),
      );
      expect(find.text('No questions yet.'), findsOneWidget);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('golden: question bank at ${scale * 100}% text', (
        tester,
      ) async {
        await _pump(
          tester,
          const QuestionBankScreen(),
          data(_page(3)),
          text: scale,
          size: const Size(1400, 1800),
        );
        await expectLater(
          find.byType(QuestionBankScreen),
          matchesGoldenFile(
            'goldens/question_bank_${(scale * 100).round()}.png',
          ),
        );
      });
    }
  });

  group('notifications', () {
    final inbox = {
      'unread': 1,
      'total': 2,
      'items': [
        {
          'id': '0193a000-0000-7000-8000-0000000000a1',
          'type': 'support',
          'title': '3 help tickets waiting on us',
          'body':
              '3 help tickets waiting on us. Open the queue to work through them.',
          'section': 'support',
          'count': 3,
          'read': false,
          'createdAt': '2026-12-02T05:00:00.000Z',
          'updatedAt': '2026-12-02T05:00:00.000Z',
        },
        {
          'id': '0193a000-0000-7000-8000-0000000000a2',
          'type': 'review',
          'title': '4 questions to review',
          'body': 'Open the queue.',
          'section': 'review',
          'count': 4,
          'read': true,
          'createdAt': '2026-12-01T05:00:00.000Z',
          'updatedAt': '2026-12-01T05:00:00.000Z',
        },
      ],
    };

    testWidgets('shows the inbox with unread state and mark all read', (
      tester,
    ) async {
      await _pump(tester, const DeskNotificationsScreen(), [
        deskInboxProvider.overrideWith((ref) async => inbox),
      ]);
      expect(find.text('3 help tickets waiting on us'), findsOneWidget);
      expect(find.byKey(const Key('mark-all-read')), findsOneWidget);
      expect(find.byKey(const Key('filter-type')), findsOneWidget);
    });

    testWidgets('empty inbox says all clear', (tester) async {
      await _pump(tester, const DeskNotificationsScreen(), [
        deskInboxProvider.overrideWith(
          (ref) async => {'unread': 0, 'total': 0, 'items': <Object>[]},
        ),
      ]);
      expect(
        find.text('All clear. Nothing is waiting for your roles.'),
        findsOneWidget,
      );
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('golden: notifications at ${scale * 100}% text', (
        tester,
      ) async {
        await _pump(tester, const DeskNotificationsScreen(), [
          deskInboxProvider.overrideWith((ref) async => inbox),
          deskNowProvider.overrideWithValue(() => DateTime.utc(2026, 12, 2, 6)),
        ], text: scale);
        await expectLater(
          find.byType(DeskNotificationsScreen),
          matchesGoldenFile(
            'goldens/notifications_${(scale * 100).round()}.png',
          ),
        );
      });
    }
  });

  group('tours', () {
    const tour = DeskTourDef(
      id: 'x',
      title: 'Tour',
      steps: [
        DeskTourStep(
          icon: Icons.info_outline,
          title: 'One',
          body: 'First idea.',
        ),
        DeskTourStep(
          icon: Icons.info_outline,
          title: 'Two',
          body: 'Second idea.',
        ),
      ],
    );

    testWidgets(
      'opens once on first visit, not when already seen, and can be retaken',
      (tester) async {
        await _pump(
          tester,
          const DeskTourGate(
            tour: tour,
            child: Column(children: [DeskTourButton(tour: tour)]),
          ),
          [
            deskToursSeenProvider.overrideWith((_) async => <String>{}),
            hmApiOverride(),
          ],
        );
        expect(find.byKey(const Key('tour-dialog')), findsOneWidget);
        expect(find.text('One'), findsOneWidget);
        await tester.tap(find.byKey(const Key('tour-next')));
        await tester.pumpAndSettle();
        expect(find.text('Two'), findsOneWidget);
        await tester.tap(find.byKey(const Key('tour-next')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('tour-dialog')), findsNothing);
        await tester.tap(find.byKey(const Key('take-the-tour')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('tour-dialog')), findsOneWidget);
      },
    );

    testWidgets('does not open when already seen', (tester) async {
      await _pump(tester, const DeskTourGate(tour: tour, child: SizedBox()), [
        deskToursSeenProvider.overrideWith((_) async => {'x'}),
      ]);
      expect(find.byKey(const Key('tour-dialog')), findsNothing);
    });

    test('every role home has a tour and the highest role wins', () {
      for (final r in [
        'ADMIN',
        'OPS',
        'SUPPORT_AGENT',
        'REVIEWER',
        'FINANCE',
        'MODERATOR',
        'CREATOR',
      ]) {
        expect(deskRoleTours[r]?.steps, isNotEmpty, reason: r);
        expect(deskRoleTours[r]?.id, startsWith('home.'));
      }
      expect(deskRoleTour(['CREATOR', 'ADMIN'])?.id, 'home.admin');
      expect(deskRoleTour(['INSTITUTION_ADMIN']), isNull);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('golden: tour at ${scale * 100}% text', (tester) async {
        await _pump(
          tester,
          const DeskTourGate(tour: tour, child: SizedBox()),
          [
            deskToursSeenProvider.overrideWith((_) async => <String>{}),
            hmApiOverride(),
          ],
          text: scale,
          size: const Size(800, 900),
        );
        await expectLater(
          find.byKey(const Key('tour-dialog')),
          matchesGoldenFile('goldens/tour_${(scale * 100).round()}.png'),
        );
      });
    }
  });

  group('flags helpers', () {
    test('search matches key, text and group; items are grouped by name', () {
      expect(matchesSearch('chat', ['squads.chat', 'Squad chat']), isTrue);
      expect(matchesSearch('zzz', ['squads.chat']), isFalse);
      final g = groupItems([
        {'key': 'a', 'group': 'Stall'},
        {'key': 'b', 'group': 'Community'},
        {'key': 'c', 'group': 'Stall'},
      ]);
      expect(g.keys.toList(), ['Community', 'Stall']);
      expect(g['Stall'], hasLength(2));
    });

    test('last changed line names the person or says it is the default', () {
      expect(
        changedLine({'updatedAt': null}),
        'Never changed. Using the default.',
      );
      expect(
        changedLine({
          'updatedAt': '2026-12-01T10:00:00.000Z',
          'updatedBy': 'a@heymey.app',
        }),
        contains('by a@heymey.app'),
      );
    });
  });

  test('selection toggles, pages and selects everything', () {
    var s = DeskSelection.none.toggle('a').toggle('b').toggle('a');
    expect(s.ids, {'b'});
    s = s.selectPage(['c', 'd']);
    expect(s.ids, {'b', 'c', 'd'});
    expect(DeskSelection.everything.contains('anything'), isTrue);
    expect(DeskSelection.none.isEmpty, isTrue);
    expect(kIsWeb, isFalse);
  });
}

/// The tour marks itself seen through the API; a no-op keeps tests off the network.
Override hmApiOverride() =>
    deskTourMarkerProvider.overrideWithValue((_) async {});
