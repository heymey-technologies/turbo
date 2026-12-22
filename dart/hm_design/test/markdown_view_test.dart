import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// The lesson renderer (HmMarkdown): tables, pictures, callouts, numbered steps and the
/// "In this lesson" list, at 100% and 200% text on a 360 dp phone.
void main() {
  Future<void> pump(
    WidgetTester tester,
    String source, {
    double scale = 1,
    ThemeData? theme,
    bool calm = false,
    Size size = const Size(360, 740),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? HmTheme.light(),
        home: HmModes(
          calm: calm,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                body: ListView(
                  key: const Key('reader'),
                  padding: const EdgeInsets.all(HmSpace.lg),
                  children: [HmMarkdown(blocks: parseMarkdown(source))],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a wide table scrolls sideways at 200% text on a 360 dp phone', (
    tester,
  ) async {
    await pump(tester, sampleLesson, scale: 2);
    expect(tester.takeException(), isNull);
    final sideways = find.descendant(
      of: find.byType(Table).first,
      matching: find.text('Article'),
      skipOffstage: false,
    );
    expect(sideways, findsWidgets);
    final scroll = tester.widget<SingleChildScrollView>(
      find
          .ancestor(
            of: find.byType(Table).first,
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    final position = scroll.controller!.position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.ensureVisible(find.byType(Table).first);
    await tester.pumpAndSettle();
    await tester.dragFrom(
      tester.getTopLeft(find.byType(Table).first) + const Offset(60, 30),
      const Offset(-200, 0),
    );
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
  });

  testWidgets('a short table fills the width and does not scroll', (
    tester,
  ) async {
    await pump(tester, '| A | B |\n|---|---|\n| 1 | 2 |');
    final table = tester.getSize(find.byType(Table));
    expect(table.width, greaterThan(300));
    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scroll.controller!.position.maxScrollExtent, 0);
  });

  testWidgets('numbered steps keep their numbers; callouts show their label', (
    tester,
  ) async {
    await pump(
      tester,
      '3. Read the notice\n4. Check the age limit\n\n> **Trap:** Two Articles look alike.\n\n> A plain quote.',
    );
    expect(find.text('3.'), findsOneWidget);
    expect(find.text('4.'), findsOneWidget);
    expect(find.text('Trap'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.byType(HmCallout), findsNWidgets(2));
    expect(find.text('A plain quote.', findRichText: true), findsOneWidget);
  });

  testWidgets('a picture that cannot load shows its description', (
    tester,
  ) async {
    await pump(tester, '![Map of the Western Ghats](https://img.example/x.png)');
    expect(find.text('Map of the Western Ghats'), findsOneWidget);
    expect(find.text('Load picture again'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(HmZoomImage)).label,
      contains('Map of the Western Ghats'),
    );
  });

  testWidgets('In this lesson appears with 4 headings and jumps to one', (
    tester,
  ) async {
    await pump(tester, sampleLesson);
    expect(find.byKey(const Key('md-contents')), findsOneWidget);
    final last = find.text('How to answer in the exam', findRichText: true);
    // The row in the list and the heading itself.
    expect(last, findsNWidgets(2));
    final rows = find.descendant(
      of: find.byKey(const Key('md-contents')),
      matching: find.byType(InkWell),
    );
    expect(rows, findsNWidgets(4));
    for (final r in rows.evaluate()) {
      expect(r.size!.height, greaterThanOrEqualTo(48));
    }
    await tester.tap(rows.last);
    await tester.pumpAndSettle();
    // The last section sits near the end, so the list scrolls as far as it can; the heading
    // is on screen.
    final heading = tester.getTopLeft(last.last);
    expect(heading.dy, inInclusiveRange(0, 740 - 60));
    final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(list.position.pixels, greaterThan(0));
  });

  testWidgets('under Calm Mode the jump happens without animation', (
    tester,
  ) async {
    await pump(tester, sampleLesson, calm: true);
    final rows = find.descendant(
      of: find.byKey(const Key('md-contents')),
      matching: find.byType(InkWell),
    );
    await tester.tap(rows.at(2));
    await tester.pump();
    // One frame later the list is already where it ends up: no scroll animation.
    final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
    final afterOneFrame = list.position.pixels;
    await tester.pumpAndSettle();
    expect(list.position.pixels, afterOneFrame);
    final heading = find
        .text('Where to go when a right is denied', findRichText: true)
        .last;
    expect(tester.getTopLeft(heading).dy, inInclusiveRange(0, 60));
  });

  testWidgets('a short lesson has no contents list', (tester) async {
    await pump(tester, '## One\ntext\n## Two\ntext\n## Three\ntext');
    expect(find.byKey(const Key('md-contents')), findsNothing);
  });

  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, '100'), (2.0, '200')]) {
      testWidgets(
        'long lesson golden ($name, $suffix%)',
        tags: ['golden'],
        (tester) async {
          // First pass on a very tall surface to measure the lesson, then fit the surface to it.
          await pump(
            tester,
            sampleLesson,
            scale: scale,
            theme: theme,
            size: const Size(360, 12000),
          );
          final h = tester.getSize(find.byType(HmMarkdown).first).height;
          await pump(
            tester,
            sampleLesson,
            scale: scale,
            theme: theme,
            size: Size(360, h + 2 * HmSpace.lg),
          );
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/lesson_markdown_${name}_$suffix.png'),
          );
        },
      );
    }
  }
}

/// A sample long lesson in the shape FOCUS_EXAMS.md asks for. Every fact is from the
/// Constitution of India text.
const sampleLesson = '''
Fundamental Rights are in **Part III** of the Constitution, *Articles 12 to 35*. They limit what the State can do.

## What the State cannot do

The State must treat people equally. Three Articles carry most questions:

| Article | Subject | Who can claim it |
|---|---|---|
| 14 | Equality before law and equal protection of the laws | Every person, citizen or not |
| 19 | Six freedoms, including speech and movement | Citizens only |
| 21 | Protection of life and personal liberty | Every person, citizen or not |

> **Remember:** Article 21A, added by the 86th Amendment in 2002, gives free and compulsory education to children aged 6 to 14.

## Rights that were changed

The right to property was a Fundamental Right until the 44th Amendment in 1978. It is now a legal right under Article 300A.

![Part III of the Constitution, Articles 12 to 35](https://img.example/lessons/part-iii.png)

## Where to go when a right is denied

- Article 32 lets a person go straight to the **Supreme Court**.
- Article 226 lets a person go to a *High Court*.
  - A High Court can also issue writs for other legal rights.

> **Trap:** Article 226 is not a Fundamental Right. Article 32 is.

## How to answer in the exam

1. Find the Article number in each statement.
2. Check whether the right is for *every person* or for **citizens only**.
3. Cross out options that mix up Article 32 and Article 226.

> **Exam tip:** Statement questions often swap "every person" and "citizens". Read each one slowly.

> The State shall not deny to any person equality before the law or the equal protection of the laws within the territory of India.
''';
