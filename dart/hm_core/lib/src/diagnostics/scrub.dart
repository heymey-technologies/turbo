/// Removes personal data from an error message before it leaves the phone. Only the first line is kept, because a
/// parse error prints the text it failed on (a name, a chat message) on the lines below it.
///
/// Kept in step with `CrashReports.kt`, which does the same for crashes on the Android side.
String scrubText(String input) {
  var s = input.trimLeft().split('\n').first.trimRight();
  if (s.length > maxScrubbedLength) s = s.substring(0, maxScrubbedLength);
  for (final (pattern, replacement) in _rules) {
    s = s.replaceAllMapped(pattern, (m) => replacement(m));
  }
  return s;
}

const maxScrubbedLength = 300;

final _rules = <(RegExp, String Function(Match))>[
  // Links keep only the host: paths and queries carry ids, tokens and addresses.
  (
    RegExp(
      r'''\b([a-z][a-z0-9+.-]*)://([^\s/?#"'<>)]*)[^\s"'<>)]*''',
      caseSensitive: false,
    ),
    (m) => '${m[1]}://${m[2]!.split('@').last}/[path]',
  ),
  (RegExp(r'''[^\s@"'<>(),;:=]+@[^\s@"'<>(),;]+'''), (_) => '[email]'),
  // Sign-in tokens.
  (RegExp(r'\bBearer\s+\S+', caseSensitive: false), (_) => '[token]'),
  (RegExp(r'\beyJ[\w-]+(?:\.[\w-]*)*'), (_) => '[token]'),
  (
    RegExp(
      r'\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b',
      caseSensitive: false,
    ),
    (_) => '[id]',
  ),
  // Queries on app or API paths: /v1/people?q=kavi.
  (RegExp(r'''(/[\w\-./\[\]]+)\?[^\s"'<>)]+'''), (m) => '${m[1]}?[query]'),
  // Phone numbers and one-time codes, also when written in groups: +91 98765 43210, 123 456.
  (RegExp(r'\+?\d(?:[ -]?\d){5,}'), (_) => '[number]'),
];
