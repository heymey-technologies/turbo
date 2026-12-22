import 'dart:convert';

/// A PDF the reader can open: an official paper, a written paper or a lesson attachment.
class ReaderDoc {
  const ReaderDoc({required this.id, required this.title, required this.url});

  /// Stable key for progress, highlights and notes on this device. Usually the file URL.
  final String id;
  final String title;
  final String url;
}

/// Page tint. Dark inverts the page so white paper does not glare at night.
enum ReaderTint {
  light('Light'),
  sepia('Sepia'),
  dark('Dark');

  const ReaderTint(this.label);
  final String label;
}

/// How a page is sized on screen.
enum ReaderFit {
  width('Fit width'),
  page('Whole page');

  const ReaderFit(this.label);
  final String label;
}

/// Highlight colours. The label is what a screen reader says.
enum HighlightColour {
  yellow('Yellow', 0xFFFFE066),
  green('Green', 0xFF9BE39B),
  blue('Blue', 0xFF8EC9FF),
  pink('Pink', 0xFFFFA8C8);

  const HighlightColour(this.label, this.argb);
  final String label;
  final int argb;

  static HighlightColour parse(Object? v) => HighlightColour.values.firstWhere(
    (c) => c.name == v,
    orElse: () => HighlightColour.yellow,
  );
}

/// A rectangle on a page in PDF units (origin bottom-left, as pdfium reports it).
class PageBox {
  const PageBox(this.left, this.top, this.right, this.bottom);
  final double left, top, right, bottom;

  List<double> toJson() => [left, top, right, bottom];
  static PageBox fromJson(List<dynamic> v) => PageBox(
    (v[0] as num).toDouble(),
    (v[1] as num).toDouble(),
    (v[2] as num).toDouble(),
    (v[3] as num).toDouble(),
  );
}

/// A highlighted passage, a note on a page, or both.
class ReaderMark {
  const ReaderMark({
    required this.id,
    required this.page,
    required this.createdAt,
    this.text = '',
    this.note = '',
    this.colour,
    this.boxes = const [],
  });

  final String id;
  final int page;
  final DateTime createdAt;

  /// The highlighted words; empty for a page note.
  final String text;
  final String note;

  /// Null for a page note with no highlight.
  final HighlightColour? colour;
  final List<PageBox> boxes;

  bool get isHighlight => colour != null && boxes.isNotEmpty;

  ReaderMark copyWith({String? note, HighlightColour? colour}) => ReaderMark(
    id: id,
    page: page,
    createdAt: createdAt,
    text: text,
    note: note ?? this.note,
    colour: colour ?? this.colour,
    boxes: boxes,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'page': page,
    'at': createdAt.toUtc().toIso8601String(),
    if (text.isNotEmpty) 'text': text,
    if (note.isNotEmpty) 'note': note,
    if (colour != null) 'colour': colour!.name,
    if (boxes.isNotEmpty) 'boxes': [for (final b in boxes) b.toJson()],
  };

  static ReaderMark? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final page = raw['page'];
    if (id is! String || page is! int) return null;
    return ReaderMark(
      id: id,
      page: page,
      createdAt:
          DateTime.tryParse('${raw['at']}') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      text: raw['text'] is String ? raw['text'] as String : '',
      note: raw['note'] is String ? raw['note'] as String : '',
      colour: raw['colour'] == null
          ? null
          : HighlightColour.parse(raw['colour']),
      boxes: [
        if (raw['boxes'] is List)
          for (final b in raw['boxes'] as List)
            if (b is List && b.length == 4) PageBox.fromJson(b),
      ],
    );
  }
}

/// Everything the reader remembers about one document on this device.
class ReaderState {
  const ReaderState({
    this.page = 1,
    this.pageCount,
    this.tint = ReaderTint.light,
    this.brightness = 1,
    this.fit = ReaderFit.width,
    this.continuous = true,
    this.marks = const [],
  });

  final int page;
  final int? pageCount;
  final ReaderTint tint;

  /// 0.3 to 1. Dims the page inside the app only; the phone's own brightness is untouched.
  final double brightness;
  final ReaderFit fit;
  final bool continuous;
  final List<ReaderMark> marks;

  ReaderState copyWith({
    int? page,
    int? pageCount,
    ReaderTint? tint,
    double? brightness,
    ReaderFit? fit,
    bool? continuous,
    List<ReaderMark>? marks,
  }) => ReaderState(
    page: page ?? this.page,
    pageCount: pageCount ?? this.pageCount,
    tint: tint ?? this.tint,
    brightness: brightness ?? this.brightness,
    fit: fit ?? this.fit,
    continuous: continuous ?? this.continuous,
    marks: marks ?? this.marks,
  );

  /// Marks sorted by page, then by when they were made.
  List<ReaderMark> get sortedMarks => [...marks]
    ..sort(
      (a, b) => a.page != b.page
          ? a.page.compareTo(b.page)
          : a.createdAt.compareTo(b.createdAt),
    );

  String encode() => jsonEncode({
    'v': 1,
    'page': page,
    'pages': ?pageCount,
    'tint': tint.name,
    'brightness': brightness,
    'fit': fit.name,
    'continuous': continuous,
    'marks': [for (final m in marks) m.toJson()],
  });

  static ReaderState decode(String? raw) {
    if (raw == null || raw.isEmpty) return const ReaderState();
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return const ReaderState();
      final page = j['page'];
      return ReaderState(
        page: page is int && page > 0 ? page : 1,
        pageCount: j['pages'] is int ? j['pages'] as int : null,
        tint: ReaderTint.values.firstWhere(
          (t) => t.name == j['tint'],
          orElse: () => ReaderTint.light,
        ),
        brightness: j['brightness'] is num
            ? (j['brightness'] as num).toDouble().clamp(0.3, 1.0)
            : 1,
        fit: ReaderFit.values.firstWhere(
          (f) => f.name == j['fit'],
          orElse: () => ReaderFit.width,
        ),
        continuous: j['continuous'] != false,
        marks: [
          if (j['marks'] is List)
            for (final m in j['marks'] as List) ?ReaderMark.fromJson(m),
        ],
      );
    } on FormatException {
      return const ReaderState();
    }
  }
}

/// The notebook as plain text, for sharing or pasting into other notes.
String notebookAsText(String title, List<ReaderMark> marks) {
  final b = StringBuffer('Notes on $title\n');
  for (final m in marks) {
    b.write('\nPage ${m.page}\n');
    if (m.text.isNotEmpty) b.write('"${m.text.trim()}"\n');
    if (m.note.isNotEmpty) b.write('Note: ${m.note.trim()}\n');
  }
  if (marks.isEmpty) b.write('\nNo highlights or notes yet.\n');
  return b.toString();
}

/// One entry in the table of contents.
class ReaderTocEntry {
  const ReaderTocEntry({
    required this.title,
    required this.page,
    this.depth = 0,
  });
  final String title;
  final int page;
  final int depth;
}

/// What the learner selected on a page.
class ReaderSelection {
  const ReaderSelection({
    required this.page,
    required this.text,
    required this.boxes,
  });
  final int page;
  final String text;
  final List<PageBox> boxes;

  /// A single word ready for a dictionary lookup, or null when the selection is a phrase.
  String? get word {
    final w = text.trim().replaceAll(RegExp(r'^\W+|\W+$'), '');
    if (w.isEmpty || w.contains(RegExp(r'\s'))) return null;
    return w;
  }
}
