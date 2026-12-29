import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';

/// The lesson markdown parser (docs/content/FOCUS_EXAMS.md, "Markdown the reader supports").
void main() {
  group('headings, paragraphs, bullets', () {
    test('keeps the Phase 1 behaviour', () {
      final blocks = parseMarkdown(
        '## Title\nLine one\nline two with **bold**.\n\n* item one\n- item two',
      );
      expect(blocks, hasLength(4));
      expect(blocks[0], isA<MdHeading>().having((h) => h.level, 'level', 2));
      expect(blocks[1].text, 'Line one line two with bold.');
      expect(blocks[1].spans[1], const MdSpan('bold', bold: true));
      expect(blocks[2], isA<MdBullet>());
      expect(blocks[3], isA<MdBullet>());
      expect(blocks[3].text, 'item two');
    });

    test('closing hashes on a heading are dropped', () {
      final h = parseMarkdown('### Rivers ###').single as MdHeading;
      expect(h.level, 3);
      expect(h.text, 'Rivers');
    });

    test('a thematic break is not shown as text', () {
      final blocks = parseMarkdown('One\n\n---\n\nTwo');
      expect(blocks.map((b) => b.text), ['One', 'Two']);
    });

    test(
      'an indented line after a bullet continues it; an indented bullet nests',
      () {
        final blocks = parseMarkdown(
          '- First part\n  and the rest\n  - Inner point',
        );
        expect(blocks, hasLength(2));
        expect(blocks[0].text, 'First part and the rest');
        expect((blocks[0] as MdBullet).depth, 0);
        expect((blocks[1] as MdBullet).depth, 1);
      },
    );

    test('two trailing spaces keep a line break inside a paragraph', () {
      final p = parseMarkdown('Statement 1  \nStatement 2').single;
      expect(p.text, 'Statement 1\nStatement 2');
    });
  });

  group('numbered steps', () {
    test('`1.` and `1)` keep their numbers', () {
      final blocks = parseMarkdown(
        '1. Read the notice\n2) Check the age limit\n7. Apply',
      );
      expect(blocks, hasLength(3));
      expect(blocks.every((b) => b is MdNumbered), isTrue);
      expect(blocks.map((b) => (b as MdNumbered).number), [1, 2, 7]);
      expect(blocks[1].text, 'Check the age limit');
    });

    test('a year at the start of a sentence is not a step', () {
      final blocks = parseMarkdown('1947. India became independent.');
      // "1947." has four digits: a sentence, not step 1947.
      expect(blocks.single, isA<MdParagraph>());
    });
  });

  group('inline', () {
    test('italic with * and _', () {
      expect(parseInline('a *b* c _d_'), const [
        MdSpan('a '),
        MdSpan('b', italic: true),
        MdSpan(' c '),
        MdSpan('d', italic: true),
      ]);
    });

    test('bold and italic mixed and nested', () {
      expect(
        parseInline('**Article 21** is *about **life** and liberty*'),
        const [
          MdSpan('Article 21', bold: true),
          MdSpan(' is '),
          MdSpan('about ', italic: true),
          MdSpan('life', bold: true, italic: true),
          MdSpan(' and liberty', italic: true),
        ],
      );
      expect(parseInline('***both***'), const [
        MdSpan('both', bold: true, italic: true),
      ]);
    });

    test('snake_case, maths and lone stars stay as written', () {
      expect(parseInline('file_name_here').single.text, 'file_name_here');
      expect(parseInline('2 * 3 * 4 = 24').single.text, '2 * 3 * 4 = 24');
      expect(parseInline('a ** b').single.text, 'a ** b');
      expect(parseInline(r'\*not italic\*').single.text, '*not italic*');
    });

    test('code ticks are dropped', () {
      expect(parseInline('use `x`').single.text, 'use x');
    });
  });

  group('tables', () {
    const table = '''
| Article | Subject |
|---|:---:|
| 14 | Equality before law |
| 21 | Life and **personal liberty** |
''';

    test('header, alignment and body rows', () {
      final t = parseMarkdown(table).single as MdTable;
      expect(t.header.map(cellText), ['Article', 'Subject']);
      expect(t.alignments, [MdAlign.left, MdAlign.center]);
      expect(t.rows, hasLength(2));
      expect(t.rows[1].map(cellText), ['21', 'Life and personal liberty']);
      expect(t.rows[1][1].last, const MdSpan('personal liberty', bold: true));
    });

    test('rows without outer pipes, short and long rows', () {
      final t =
          parseMarkdown('a | b | c\n--|--|--:\n1 | 2\n1 | 2 | 3 | 4').single
              as MdTable;
      expect(t.alignments.last, MdAlign.right);
      expect(t.rows[0].map(cellText), ['1', '2', '']);
      expect(t.rows[1].map(cellText), ['1', '2', '3']);
    });

    test(r'an escaped pipe stays inside its cell', () {
      final t = parseMarkdown('| x |\n|---|\n| a \\| b |').single as MdTable;
      expect(cellText(t.rows.single.single), 'a | b');
    });

    test('a table ends at a blank line or a non-table line', () {
      final blocks = parseMarkdown(
        '| a | b |\n|---|---|\n| 1 | 2 |\nAfter it.',
      );
      expect(blocks, hasLength(2));
      expect(blocks[1], isA<MdParagraph>());
    });

    test('malformed tables fall back to paragraphs', () {
      // No separator row.
      expect(parseMarkdown('| a | b |\n| 1 | 2 |').single, isA<MdParagraph>());
      // Separator with a different number of columns.
      expect(
        parseMarkdown('| a | b |\n|---|\n| 1 | 2 |').single,
        isA<MdParagraph>(),
      );
      // A lone pipe in a sentence.
      expect(parseMarkdown('Either A | B.').single, isA<MdParagraph>());
    });

    test('the plain text reads each row with its headers', () {
      expect(
        plainText(parseMarkdown(table)),
        contains('Article: 14, Subject: Equality before law.'),
      );
    });
  });

  group('images', () {
    test('an image on its own line', () {
      final img =
          parseMarkdown(
                '![Map of the Western Ghats](https://cdn.heymey.app/l/ghats.png)',
              ).single
              as MdImage;
      expect(img.alt, 'Map of the Western Ghats');
      expect(img.url, 'https://cdn.heymey.app/l/ghats.png');
      expect(img.text, 'Map of the Western Ghats');
    });

    test('a title after the url is ignored', () {
      final img =
          parseMarkdown('![A](https://x.org/a.png "Title")').single as MdImage;
      expect(img.url, 'https://x.org/a.png');
    });

    test('a non-web link never becomes an image', () {
      final b = parseMarkdown('![Alt](javascript:alert(1))').single;
      expect(b, isA<MdParagraph>());
    });
  });

  group('callouts', () {
    test('the three labelled kinds', () {
      final blocks = parseMarkdown(
        '> **Exam tip:** Read every statement.\n\n'
        '> **Trap:** "Only" is often wrong.\n\n'
        '> **Remember**: Article 21 covers life.',
      );
      expect(blocks.map((b) => (b as MdCallout).kind), [
        MdCalloutKind.examTip,
        MdCalloutKind.trap,
        MdCalloutKind.remember,
      ]);
      final tip = blocks.first as MdCallout;
      expect(tip.label, 'Exam tip');
      expect(tip.children.single.text, 'Read every statement.');
      expect(blocks.last.text, 'Remember: Article 21 covers life.');
    });

    test('a callout can hold several lines, bullets and a second paragraph', () {
      final c =
          parseMarkdown(
                '> **Trap:** Two look alike:\n> - Article 32\n> - Article 226\n>\n> Only one is a fundamental right.',
              ).single
              as MdCallout;
      expect(c.children, hasLength(4));
      expect(c.children[1], isA<MdBullet>());
      expect(c.children.last.text, 'Only one is a fundamental right.');
    });

    test('a plain blockquote is a neutral quote', () {
      final q = parseMarkdown('> We the people of India').single as MdCallout;
      expect(q.kind, MdCalloutKind.quote);
      expect(q.label, isNull);
      expect(q.text, 'We the people of India');
    });

    test('another bold label is a neutral note that keeps its label', () {
      final n =
          parseMarkdown('> **Did you know:** Kerala has 44 rivers.').single
              as MdCallout;
      expect(n.kind, MdCalloutKind.note);
      expect(n.label, 'Did you know');
    });

    test('a bold phrase inside the quote is not a label', () {
      final q =
          parseMarkdown('> The **Preamble** begins here.').single as MdCallout;
      expect(q.kind, MdCalloutKind.quote);
    });
  });

  group('line endings', () {
    test('Windows and old Mac line endings parse like Unix ones', () {
      const unix =
          '## A\nOne\n\n| a | b |\n|---|---|\n| 1 | 2 |\n\n> **Trap:** x\n\n1. Step';
      final crlf = parseMarkdown(unix.replaceAll('\n', '\r\n'));
      final cr = parseMarkdown(unix.replaceAll('\n', '\r'));
      final lf = parseMarkdown(unix);
      for (final other in [crlf, cr]) {
        expect(other.map((b) => b.runtimeType), lf.map((b) => b.runtimeType));
        expect(other.map((b) => b.text), lf.map((b) => b.text));
      }
      expect(crlf.any((b) => b.text.contains('\r')), isFalse);
    });
  });

  group('contents', () {
    test('lists the ## headings only', () {
      final blocks = parseMarkdown('# T\n## A\n### a1\n## B\ntext\n## C');
      expect(contentsOf(blocks).map((h) => h.text), ['A', 'B', 'C']);
    });
  });

  test('plain text for Listen covers every block', () {
    final text = plainText(
      parseMarkdown(
        '## Rivers\n1. Kaveri\n![The Kaveri delta](https://x.org/k.png)\n\n> **Exam tip:** Learn the tributaries.',
      ),
    );
    expect(
      text,
      'Rivers.\n1. Kaveri\nPicture: The Kaveri delta.\nExam tip: Learn the tributaries.',
    );
  });
}

String cellText(List<MdSpan> cell) => cell.map((s) => s.text).join();
