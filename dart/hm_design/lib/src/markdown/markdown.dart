import 'package:flutter/foundation.dart';

/// The markdown that lessons use (docs/content/FOCUS_EXAMS.md, "Markdown the reader supports"):
/// `#`-`######` headings, paragraphs, `-` bullets, `1.` numbered steps, `**bold**`, `*italic*`,
/// tables, images on their own line and callouts written as a blockquote with a bold label.
///
/// A small hand-written parser, so lesson rendering stays predictable and the app takes no extra
/// package. Anything it does not know is shown as plain text, never dropped.
sealed class MdBlock {
  const MdBlock(this.spans);

  /// Inline text of the block. Empty for blocks that hold other content (tables, images, callouts).
  final List<MdSpan> spans;

  String get text => spans.map((s) => s.text).join();
}

class MdHeading extends MdBlock {
  const MdHeading(this.level, super.spans);
  final int level;
}

class MdParagraph extends MdBlock {
  const MdParagraph(super.spans);
}

class MdBullet extends MdBlock {
  const MdBullet(super.spans, {this.depth = 0});

  /// 0 for a top-level item, 1 or 2 for an indented one.
  final int depth;
}

/// A numbered step. [number] is the number the author wrote, so "3." stays 3.
class MdNumbered extends MdBlock {
  const MdNumbered(this.number, super.spans, {this.depth = 0});
  final int number;
  final int depth;
}

enum MdAlign { left, center, right }

/// A table: one header row and any number of body rows, each row as long as the header.
class MdTable extends MdBlock {
  const MdTable({
    required this.header,
    required this.rows,
    required this.alignments,
  }) : super(const []);

  final List<List<MdSpan>> header;
  final List<List<List<MdSpan>>> rows;
  final List<MdAlign> alignments;

  /// Each row read with its headers: "Article: 14, Subject: Equality before law."
  @override
  String get text {
    String cell(List<MdSpan> c) => c.map((s) => s.text).join();
    return [
      for (final r in rows)
        '${[for (var i = 0; i < header.length; i++) '${cell(header[i])}: ${cell(r[i])}'].join(', ')}.',
    ].join('\n');
  }
}

/// A picture on its own line: `![alt](https://...)`.
class MdImage extends MdBlock {
  const MdImage({required this.alt, required this.url}) : super(const []);
  final String alt;
  final String url;

  @override
  String get text => alt;
}

enum MdCalloutKind {
  /// `> **Exam tip:** ...`
  examTip,

  /// `> **Trap:** ...`
  trap,

  /// `> **Remember:** ...`
  remember,

  /// A blockquote with another bold label, shown neutral with its label.
  note,

  /// A blockquote with no label.
  quote,
}

/// A blockquote. With a bold label first it is a callout; without one it is a plain quote.
class MdCallout extends MdBlock {
  const MdCallout({required this.kind, this.label, required this.children})
    : super(const []);

  final MdCalloutKind kind;
  final String? label;
  final List<MdBlock> children;

  @override
  String get text {
    final body = children.map((b) => b.text).join(' ');
    return label == null ? body : '$label: $body';
  }
}

@immutable
class MdSpan {
  const MdSpan(this.text, {this.bold = false, this.italic = false});
  final String text;
  final bool bold;
  final bool italic;

  @override
  bool operator ==(Object other) =>
      other is MdSpan &&
      other.text == text &&
      other.bold == bold &&
      other.italic == italic;

  @override
  int get hashCode => Object.hash(text, bold, italic);

  @override
  String toString() {
    var t = text;
    if (italic) t = '*$t*';
    if (bold) t = '**$t**';
    return t;
  }
}

/// The `##` headings, for the "In this lesson" list.
List<MdHeading> contentsOf(List<MdBlock> blocks) => [
  for (final b in blocks)
    if (b is MdHeading && b.level == 2) b,
];

final _heading = RegExp(r'^\s{0,3}(#{1,6})\s+(.*?)(?:\s+#+)?\s*$');
final _bullet = RegExp(r'^(\s*)[-*+]\s+(.*)$');
// Up to three digits, so a sentence that starts with a year ("1947. India...") stays a sentence.
final _numbered = RegExp(r'^(\s*)(\d{1,3})[.)]\s+(.*)$');
final _rule = RegExp(r'^\s{0,3}([-*_])(?:\s*\1){2,}\s*$');
final _image = RegExp(
  r'^!\[([^\]]*)\]\((https?://[^\s)]+)(?:\s+"[^"]*")?\)$',
  caseSensitive: false,
);
final _quote = RegExp(r'^\s{0,3}>\s?(.*)$');
final _separatorCell = RegExp(r'^:?-+:?$');
final _label = RegExp(r'^(?:\*\*([^*]+?)\*\*|__([^_]+?)__)(\s*:)?\s*(.*)$');

List<MdBlock> parseMarkdown(String source) {
  final lines = source
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');
  final blocks = <MdBlock>[];
  final paragraph = <String>[];

  // The list item still being read, so a following indented line can continue it.
  String? itemText;
  MdBlock Function(List<MdSpan>)? itemMake;

  void flushParagraph() {
    if (paragraph.isEmpty) return;
    final b = StringBuffer();
    for (var i = 0; i < paragraph.length; i++) {
      final l = paragraph[i];
      final hardBreak = l.endsWith('  ') || l.endsWith(r'\');
      final clean = l.endsWith(r'\')
          ? l.substring(0, l.length - 1).trim()
          : l.trim();
      b.write(clean);
      if (i < paragraph.length - 1) b.write(hardBreak ? '\n' : ' ');
    }
    blocks.add(MdParagraph(parseInline(b.toString())));
    paragraph.clear();
  }

  void flushItem() {
    if (itemText == null) return;
    blocks.add(itemMake!(parseInline(itemText!)));
    itemText = null;
    itemMake = null;
  }

  void flush() {
    flushParagraph();
    flushItem();
  }

  int depthOf(String indent) {
    final width = indent.replaceAll('\t', '    ').length;
    return width < 2 ? 0 : (width < 4 ? 1 : 2);
  }

  var i = 0;
  while (i < lines.length) {
    final line = lines[i].trimRight();
    final full = lines[i];
    if (line.trim().isEmpty || _rule.hasMatch(line)) {
      flush();
      i++;
      continue;
    }

    final h = _heading.firstMatch(line);
    if (h != null) {
      flush();
      blocks.add(MdHeading(h.group(1)!.length, parseInline(h.group(2)!)));
      i++;
      continue;
    }

    final img = _image.firstMatch(line.trim());
    if (img != null) {
      flush();
      blocks.add(MdImage(alt: img.group(1)!.trim(), url: img.group(2)!));
      i++;
      continue;
    }

    if (_quote.hasMatch(line)) {
      flush();
      final inner = <String>[];
      while (i < lines.length) {
        final q = _quote.firstMatch(lines[i].trimRight());
        if (q == null) break;
        inner.add(q.group(1)!);
        i++;
      }
      blocks.add(_callout(inner));
      continue;
    }

    if (i + 1 < lines.length) {
      final table = _tableAt(lines, i);
      if (table != null) {
        flush();
        blocks.add(table.$1);
        i = table.$2;
        continue;
      }
    }

    final b = _bullet.firstMatch(line);
    if (b != null) {
      flush();
      final depth = depthOf(b.group(1)!);
      itemText = b.group(2)!.trim();
      itemMake = (s) => MdBullet(s, depth: depth);
      i++;
      continue;
    }

    final n = _numbered.firstMatch(line);
    if (n != null) {
      flush();
      final depth = depthOf(n.group(1)!);
      final number = int.parse(n.group(2)!);
      itemText = n.group(3)!.trim();
      itemMake = (s) => MdNumbered(number, s, depth: depth);
      i++;
      continue;
    }

    if (itemText != null) {
      // A line right after a list item, with no blank line between, continues that item.
      itemText = '$itemText ${full.trim()}';
      i++;
      continue;
    }

    paragraph.add(full);
    i++;
  }
  flush();
  return blocks;
}

MdCallout _callout(List<String> inner) {
  final first = inner.indexWhere((l) => l.trim().isNotEmpty);
  final m = first < 0 ? null : _label.firstMatch(inner[first].trim());
  if (m != null) {
    var label = (m.group(1) ?? m.group(2)!).trim();
    final colon = label.endsWith(':') || m.group(3) != null;
    if (label.endsWith(':')) {
      label = label.substring(0, label.length - 1).trim();
    }
    final kind = switch (label.toLowerCase()) {
      'exam tip' || 'tip' => MdCalloutKind.examTip,
      'trap' || 'common trap' || 'watch out' => MdCalloutKind.trap,
      'remember' || 'remember this' => MdCalloutKind.remember,
      _ => MdCalloutKind.note,
    };
    // Another bold phrase is a label only with a colon: "**Preamble** begins" is emphasis.
    if (colon || kind != MdCalloutKind.note) {
      final rest = [...inner]..[first] = m.group(4)!;
      return MdCallout(
        kind: kind,
        label: label,
        children: parseMarkdown(rest.join('\n')),
      );
    }
  }
  return MdCallout(
    kind: MdCalloutKind.quote,
    children: parseMarkdown(inner.join('\n')),
  );
}

/// A table starting at [start], with the index of the first line after it; null when the lines
/// there are not a well-formed table (they are then read as a paragraph).
(MdTable, int)? _tableAt(List<String> lines, int start) {
  final head = lines[start].trim();
  final sep = lines[start + 1].trim();
  if (!head.contains('|') || !sep.contains('|') || !sep.contains('-')) {
    return null;
  }
  final headCells = _cells(head);
  final sepCells = _cells(sep);
  if (headCells.length != sepCells.length ||
      !sepCells.every((c) => _separatorCell.hasMatch(c.replaceAll(' ', '')))) {
    return null;
  }
  final alignments = [
    for (final c in sepCells)
      switch ((c.startsWith(':'), c.endsWith(':'))) {
        (true, true) => MdAlign.center,
        (false, true) => MdAlign.right,
        _ => MdAlign.left,
      },
  ];
  final width = headCells.length;
  final rows = <List<List<MdSpan>>>[];
  var i = start + 2;
  while (i < lines.length) {
    final l = lines[i].trim();
    if (l.isEmpty || !l.contains('|')) break;
    final cells = _cells(l);
    rows.add([
      for (var c = 0; c < width; c++)
        c < cells.length ? parseInline(cells[c]) : const <MdSpan>[],
    ]);
    i++;
  }
  return (
    MdTable(
      header: [for (final c in headCells) parseInline(c)],
      rows: rows,
      alignments: alignments,
    ),
    i,
  );
}

/// Splits a table row on `|`, ignoring one outer pipe at each end and `\|` inside a cell.
List<String> _cells(String row) {
  var r = row.trim();
  if (r.startsWith('|')) r = r.substring(1);
  if (r.endsWith('|') && !r.endsWith(r'\|')) r = r.substring(0, r.length - 1);
  final cells = <String>[];
  final b = StringBuffer();
  for (var i = 0; i < r.length; i++) {
    if (r[i] == r'\' && i + 1 < r.length && r[i + 1] == '|') {
      b.write('|');
      i++;
    } else if (r[i] == '|') {
      cells.add(b.toString().trim());
      b.clear();
    } else {
      b.write(r[i]);
    }
  }
  cells.add(b.toString().trim());
  return cells;
}

/// Inline emphasis: `**bold**` / `__bold__` and `*italic*` / `_italic_`, nestable. Code ticks are
/// dropped, `\*` writes a literal star, and markers that do not pair up stay as written.
List<MdSpan> parseInline(String text) {
  final out = <MdSpan>[];
  _inline(text, false, false, out);
  final merged = <MdSpan>[];
  for (final s in out) {
    if (s.text.isEmpty) continue;
    final last = merged.isEmpty ? null : merged.last;
    if (last != null && last.bold == s.bold && last.italic == s.italic) {
      merged[merged.length - 1] = MdSpan(
        last.text + s.text,
        bold: s.bold,
        italic: s.italic,
      );
    } else {
      merged.add(s);
    }
  }
  return merged;
}

const _escapable = r'\*_`[]()#>|!-+.';

bool _isSpace(String c) => c.trim().isEmpty;
bool _isWord(String c) => RegExp(r'[A-Za-z0-9]').hasMatch(c);

void _inline(String s, bool bold, bool italic, List<MdSpan> out) {
  final buf = StringBuffer();
  void emit() {
    if (buf.isEmpty) return;
    out.add(MdSpan(buf.toString(), bold: bold, italic: italic));
    buf.clear();
  }

  var i = 0;
  while (i < s.length) {
    final c = s[i];
    if (c == r'\' && i + 1 < s.length && _escapable.contains(s[i + 1])) {
      buf.write(s[i + 1]);
      i += 2;
      continue;
    }
    if (c == '`') {
      i++;
      continue;
    }
    if (c == '*' || c == '_') {
      final double = i + 1 < s.length && s[i + 1] == c;
      if (double && _canOpen(s, i, 2)) {
        final close = _findClose(s, i + 2, c, 2);
        if (close != -1) {
          emit();
          _inline(s.substring(i + 2, close), true, italic, out);
          i = close + 2;
          continue;
        }
      }
      if (_canOpen(s, i, 1)) {
        final close = _findClose(s, i + 1, c, 1);
        if (close != -1) {
          emit();
          _inline(s.substring(i + 1, close), bold, true, out);
          i = close + 1;
          continue;
        }
      }
      // Not emphasis: write the whole run of markers as text.
      var j = i;
      while (j < s.length && s[j] == c) {
        j++;
      }
      buf.write(s.substring(i, j));
      i = j;
      continue;
    }
    buf.write(c);
    i++;
  }
  emit();
}

/// A marker run of [n] at [i] opens emphasis when text follows it directly; `_` also needs a
/// non-word character before it, so snake_case stays as written.
bool _canOpen(String s, int i, int n) {
  final after = i + n;
  if (after >= s.length || _isSpace(s[after])) return false;
  if (s[i] == '_' && i > 0 && _isWord(s[i - 1])) return false;
  return true;
}

/// Where the closing marker of size [n] for [c] starts, or -1.
int _findClose(String s, int from, String c, int n) {
  var j = from;
  while (j < s.length) {
    if (s[j] == r'\') {
      j += 2;
      continue;
    }
    if (s[j] != c) {
      j++;
      continue;
    }
    var run = 0;
    while (j + run < s.length && s[j + run] == c) {
      run++;
    }
    final closeAt = j + run - n;
    final usable = n == 2 ? run >= 2 : (run == 1 || run == 3);
    if (usable && closeAt > from) {
      final before = s[closeAt - 1];
      final afterIndex = closeAt + n;
      final after = afterIndex < s.length ? s[afterIndex] : ' ';
      final leftOk = !_isSpace(before);
      final rightOk = c != '_' || !_isWord(after);
      if (leftOk && rightOk) return closeAt;
    }
    j += run;
  }
  return -1;
}

/// The blocks as plain sentences, for Listen Mode.
String plainText(List<MdBlock> blocks) => blocks
    .map(
      (b) => switch (b) {
        MdHeading() => '${b.text}.',
        MdNumbered() => '${b.number}. ${b.text}',
        MdBullet() => b.text,
        MdParagraph() => b.text,
        MdTable() => b.text,
        MdImage() => b.alt.isEmpty ? '' : 'Picture: ${b.alt}.',
        MdCallout() => b.text,
      },
    )
    .where((t) => t.isNotEmpty)
    .join('\n');
