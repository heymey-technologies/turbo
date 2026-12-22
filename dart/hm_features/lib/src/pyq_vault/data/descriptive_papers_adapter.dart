// ADAPTER (r24): descriptive question papers built from the existing past-papers API.
//
// The papers-v3 branch (packages/contracts papers) may add a learner route for descriptive papers with sub-papers
// (Essay, GS 1-4, optionals, qualifying language papers) as first-class records. Until that route is on `dev`,
// this file reads `GET /v1/papers/questions?kind=descriptive` and `GET /v1/papers`, and groups questions into
// sub-papers by the official paper title each question was read from (`sourceTitle`). When the new route lands,
// replace [ApiDescriptivePapersRepository] only; the screens use the view models below and stay as they are.
import 'package:hm_core/hm_core.dart';

/// One printed sub-part of a question: "(a)", its text and the marks printed beside it.
class DescriptivePart {
  const DescriptivePart({required this.label, required this.text, this.marks});

  final String label;
  final String text;
  final num? marks;
}

/// One question as printed. Never carries an answer: the viewer is for reading the paper only.
class DescriptiveQuestion {
  const DescriptiveQuestion({
    required this.id,
    required this.number,
    required this.text,
    this.marks,
    this.wordLimit,
    this.parts = const [],
    this.imageUrls = const [],
  });

  final String id;
  final int number;
  final String text;
  final num? marks;

  /// The word limit printed with the question ("Answer in 150 words"), read from its text. Null when none is printed.
  final int? wordLimit;
  final List<DescriptivePart> parts;
  final List<String> imageUrls;

  /// Marks of the question, or the sum of its parts when only the parts carry marks.
  num? get totalMarks {
    if (marks != null) return marks;
    final withMarks = [
      for (final p in parts)
        if (p.marks != null) p.marks!,
    ];
    return withMarks.isEmpty ? null : withMarks.fold<num>(0, (a, b) => a + b);
  }
}

/// One sub-paper of one year: "General Studies Paper II", "Essay", "Paper 5: Advanced Accounting".
class DescriptivePaper {
  const DescriptivePaper({
    required this.key,
    required this.examCode,
    required this.year,
    required this.title,
    required this.sourceUrl,
    required this.questions,
    this.pdfUrl,
  });

  /// Stable within a session: exam, year and title.
  final String key;
  final String examCode;
  final int? year;
  final String title;

  /// The official page or file the questions were read from.
  final String sourceUrl;

  /// The official question paper PDF, when one is published for this paper.
  final String? pdfUrl;
  final List<DescriptiveQuestion> questions;

  num? get totalMarks {
    final m = [
      for (final q in questions)
        if (q.totalMarks != null) q.totalMarks!,
    ];
    return m.isEmpty ? null : m.fold<num>(0, (a, b) => a + b);
  }

  bool get hasImages => questions.any((q) => q.imageUrls.isNotEmpty);
}

abstract interface class DescriptivePapersRepository {
  /// Every checked descriptive paper of [examCode], newest year first.
  Future<List<DescriptivePaper>> papers(String examCode);
}

class ApiDescriptivePapersRepository implements DescriptivePapersRepository {
  ApiDescriptivePapersRepository(this._api);

  final HmApi _api;

  @override
  Future<List<DescriptivePaper>> papers(String examCode) async {
    final page = await _api.listPaperQuestions(
      examCode,
      kind: 'descriptive',
      limit: 200,
    );
    List<Map<String, dynamic>> pdfs;
    try {
      pdfs = await _api.listPapers(examCode: examCode);
    } on Object {
      // The PDF links are extra; the questions alone are enough to read the paper.
      pdfs = const [];
    }
    return groupDescriptivePapers(examCode, [
      for (final q in (page['items'] as List? ?? const []))
        if (q is Map) q.cast<String, dynamic>(),
    ], pdfs);
  }
}

final _wordLimit = RegExp(
  r'(?:in|within|about|not\s+exceeding|not\s+more\s+than|maximum(?:\s+of)?|limit(?:ed)?\s+to)\s+(?:about\s+)?(\d{2,4})\s+words',
  caseSensitive: false,
);

/// The word limit printed in [text], or null.
int? wordLimitOf(String text) {
  final m = _wordLimit.firstMatch(text);
  return m == null ? null : int.tryParse(m.group(1)!);
}

/// Groups raw `PaperQuestion` rows into sub-papers. Rows that are not descriptive are skipped.
List<DescriptivePaper> groupDescriptivePapers(
  String examCode,
  List<Map<String, dynamic>> rows,
  List<Map<String, dynamic>> pdfs,
) {
  final groups = <String, List<Map<String, dynamic>>>{};
  for (final r in rows) {
    if (r['kind'] != null && r['kind'] != 'descriptive') continue;
    final title = '${r['sourceTitle'] ?? ''}'.trim();
    final key =
        '${r['year'] ?? 'na'}|${title.isEmpty ? 'Question paper' : title}';
    (groups[key] ??= []).add(r);
  }
  final out = <DescriptivePaper>[];
  for (final e in groups.entries) {
    final first = e.value.first;
    final year = first['year'] is int ? first['year'] as int : null;
    final title = e.key.substring(e.key.indexOf('|') + 1);
    final qs = [
      for (final r in e.value)
        DescriptiveQuestion(
          id: '${r['id']}',
          number: r['questionNo'] is int ? r['questionNo'] as int : 0,
          text: '${r['stem'] ?? ''}',
          marks: r['marks'] is num ? r['marks'] as num : null,
          wordLimit: wordLimitOf('${r['stem'] ?? ''}'),
          parts: [
            for (final p in (r['parts'] as List? ?? const []))
              if (p is Map)
                DescriptivePart(
                  label: '${p['label'] ?? ''}',
                  text: '${p['text'] ?? ''}',
                  marks: p['marks'] is num ? p['marks'] as num : null,
                ),
          ],
          imageUrls: [
            for (final u in (r['imageUrls'] as List? ?? const []))
              if (u is String && u.startsWith('https://')) u,
          ],
        ),
    ]..sort((a, b) => a.number.compareTo(b.number));
    String? pdf;
    for (final p in pdfs) {
      if (p['kind'] == 'question_paper' &&
          p['year'] == year &&
          '${p['title']}'.trim().toLowerCase() == title.toLowerCase()) {
        pdf = '${p['fileUrl']}';
        break;
      }
    }
    out.add(
      DescriptivePaper(
        key: '$examCode|${e.key}',
        examCode: examCode,
        year: year,
        title: title,
        sourceUrl: '${first['sourceUrl'] ?? ''}',
        pdfUrl: pdf,
        questions: qs,
      ),
    );
  }
  out.sort((a, b) {
    final y = (b.year ?? 0).compareTo(a.year ?? 0);
    return y != 0 ? y : _paperOrder(a.title).compareTo(_paperOrder(b.title));
  });
  return out;
}

/// Essay first, then General Studies 1 to 4, then everything else by title. Keeps UPSC Mains in printed order.
String _paperOrder(String title) {
  final t = title.toLowerCase();
  if (t.contains('essay')) return '0';
  final gs = RegExp(
    r'general studies(?:\s*[-–:]?\s*(?:paper)?\s*)([ivx]+|\d)',
  ).firstMatch(t);
  if (gs != null) {
    const roman = {'i': 1, 'ii': 2, 'iii': 3, 'iv': 4};
    final n = roman[gs.group(1)] ?? int.tryParse(gs.group(1)!) ?? 9;
    return '1$n';
  }
  return '2$t';
}
