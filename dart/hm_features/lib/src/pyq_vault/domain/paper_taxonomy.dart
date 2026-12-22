/// Reads the browse path of an official paper (level, group, subject, session) from the fields the API already
/// returns: `title`, `year` and `kind`. Nothing is invented. A part that cannot be read is null, and the browser
/// skips any step where every paper shares the same (or no) value, so a flat catalogue still works.
library;

/// One published paper as the vault shows it.
class VaultPaper {
  const VaultPaper({
    required this.id,
    required this.title,
    required this.kind,
    required this.examCode,
    this.year,
    this.language,
    this.fileUrl,
    this.sourceUrl,
    this.level,
    this.group,
    this.subject,
    this.session,
  });

  factory VaultPaper.fromJson(Map<String, dynamic> j) {
    final title = '${j['title'] ?? ''}'.trim();
    final year = j['year'] is num ? (j['year'] as num).toInt() : null;
    final parts = parsePaperTitle(title, year: year);
    String? url(Object? v) {
      final s = '${v ?? ''}'.trim();
      return s.startsWith('http') ? s : null;
    }

    return VaultPaper(
      id: '${j['id']}',
      title: title,
      kind: '${j['kind'] ?? 'question_paper'}',
      examCode: '${j['examCode'] ?? ''}',
      year: year,
      language: j['language'] as String?,
      fileUrl: url(j['fileUrl']),
      sourceUrl: url(j['sourceUrl']),
      level: parts.level,
      group: parts.group,
      subject: parts.subject,
      session: parts.session,
    );
  }

  final String id;
  final String title;
  final String kind;
  final String examCode;
  final int? year;
  final String? language;
  final String? fileUrl;
  final String? sourceUrl;
  final String? level;
  final String? group;
  final String? subject;
  final String? session;

  bool get isKey => kind.endsWith('key');

  /// The address the learner can open: the stored file first, then the official page.
  String? get openUrl => fileUrl ?? sourceUrl;

  /// Same paper with the answer-key words removed, so a key finds its question paper.
  String get pairKey => _norm(
    title.replaceAll(
      RegExp(
        r'(final\s+)?(official\s+)?(suggested\s+answers?|answer\s*keys?|keys?)',
        caseSensitive: false,
      ),
      '',
    ),
  );
}

String _norm(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

class ParsedTitle {
  const ParsedTitle({this.level, this.group, this.subject, this.session});
  final String? level;
  final String? group;
  final String? subject;
  final String? session;
}

const _months =
    'jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?';

final _session = RegExp(
  '\\b($_months)\\.?\\s*\'?(\\d{4})\\b',
  caseSensitive: false,
);
final _group = RegExp(
  r'\bgroup\s*[-:]?\s*(\d+|[ivx]+)\b',
  caseSensitive: false,
);
final _level = RegExp(
  r'\b(foundation|intermediate|inter|final|executive|professional|prelims?|mains?|tier\s*-?\s*(?:\d|i{1,3}))\b',
  caseSensitive: false,
);
final _noise = RegExp(
  r'\b(question\s*papers?|paper\s*\d+|previous\s*year|past\s*papers?|pyq|official|answer\s*keys?|suggested\s*answers?|final\s*key|keys?)\b',
  caseSensitive: false,
);

String _title(String s) => s
    .split(' ')
    .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
    .join(' ');

String _monthName(String m) {
  const idx = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final i = idx.indexWhere(
    (x) => x.toLowerCase() == m.toLowerCase().substring(0, 3),
  );
  return i < 0 ? m : idx[i];
}

/// Defensive parse of a paper title such as "CA Inter Group 1 Accounting May 2025".
ParsedTitle parsePaperTitle(String title, {int? year}) {
  var rest = title;
  String? session;
  final s = _session.firstMatch(rest);
  if (s != null) {
    session = '${_monthName(s.group(1)!)} ${s.group(2)}';
    rest = rest.replaceFirst(s.group(0)!, ' ');
  } else if (year != null) {
    session = '$year';
  }
  String? group;
  final g = _group.firstMatch(rest);
  if (g != null) {
    group = 'Group ${g.group(1)!.toUpperCase()}';
    rest = rest.replaceFirst(g.group(0)!, ' ');
  }
  String? level;
  final l = _level.firstMatch(rest);
  if (l != null) {
    final raw = l.group(1)!.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    level = switch (raw) {
      'inter' || 'intermediate' => 'Intermediate',
      'prelim' || 'prelims' => 'Prelims',
      'main' || 'mains' => 'Mains',
      _ => _title(raw),
    };
    rest = rest.replaceFirst(l.group(0)!, ' ');
  }
  rest = rest
      .replaceAll(_noise, ' ')
      .replaceAll(RegExp(r'\b(19|20)\d{2}\b'), ' ')
      .replaceAll(RegExp(r'[,:;()\-/]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return ParsedTitle(
    level: level,
    group: group,
    subject: rest.isEmpty ? null : rest,
    session: session,
  );
}

/// One browse step. The browser walks these in order and skips a step where there is nothing to choose.
enum VaultStep { level, group, subject, session }

String? valueFor(VaultPaper p, VaultStep s) => switch (s) {
  VaultStep.level => p.level,
  VaultStep.group => p.group,
  VaultStep.subject => p.subject,
  VaultStep.session => p.session,
};

String stepLabel(VaultStep s) => switch (s) {
  VaultStep.level => 'Level',
  VaultStep.group => 'Group',
  VaultStep.subject => 'Subject',
  VaultStep.session => 'Session',
};

/// The next step that still has a real choice among [papers], or null when the list is ready to read.
VaultStep? nextStep(List<VaultPaper> papers, Set<VaultStep> done) {
  for (final s in VaultStep.values) {
    if (done.contains(s)) continue;
    final values = {for (final p in papers) valueFor(p, s) ?? ''};
    if (values.length > 1) return s;
  }
  return null;
}

/// Newest session first ("May 2025" before "Nov 2024"); text-only values sort last.
int sessionOrder(String a, String b) =>
    _sessionRank(b).compareTo(_sessionRank(a));

int _sessionRank(String s) {
  final m = RegExp(r'^(?:([A-Za-z]{3}) )?(\d{4})$').firstMatch(s);
  if (m == null) return 0;
  const idx = [
    'jan',
    'feb',
    'mar',
    'apr',
    'may',
    'jun',
    'jul',
    'aug',
    'sep',
    'oct',
    'nov',
    'dec',
  ];
  final mo = m.group(1) == null
      ? 0
      : idx.indexOf(m.group(1)!.toLowerCase()) + 1;
  return int.parse(m.group(2)!) * 13 + mo;
}

/// A question paper with the answer keys found for it (empty when none is published).
class PaperEntry {
  const PaperEntry(this.paper, this.keys);
  final VaultPaper paper;
  final List<VaultPaper> keys;
}

/// Pairs each question paper with its keys. Keys with no matching paper stand on their own.
List<PaperEntry> pairPapers(List<VaultPaper> papers) {
  final keys = [
    for (final p in papers)
      if (p.isKey) p,
  ];
  final used = <String>{};
  final out = <PaperEntry>[];
  for (final p in papers.where((x) => !x.isKey)) {
    final mine = [
      for (final k in keys)
        if (k.pairKey == p.pairKey) k,
    ];
    used.addAll(mine.map((k) => k.id));
    out.add(PaperEntry(p, mine));
  }
  for (final k in keys.where((k) => !used.contains(k.id))) {
    out.add(PaperEntry(k, const []));
  }
  return out;
}
