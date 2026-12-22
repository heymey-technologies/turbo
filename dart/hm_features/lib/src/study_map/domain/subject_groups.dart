import 'study_map_view.dart';

/// Subjects that belong to one Group or Paper of an exam (for example "Group 1" of CA Inter), with their own
/// progress. Nothing here is locked: it only groups what is already open.
class SubjectGroup {
  const SubjectGroup({required this.label, required this.subjects});

  final String label;
  final List<SubjectView> subjects;

  int get total => subjects.fold(0, (a, s) => a + s.topics.length);
  int get lit =>
      subjects.fold(0, (a, s) => a + s.topics.where((t) => t.lamp.lit).length);
  double get fraction => total == 0 ? 0 : lit / total;
}

final _label = RegExp(
  r'\b(group|paper)\s*[-:]?\s*(\d+|[ivx]+)\b',
  caseSensitive: false,
);

/// Reads "Group N" or "Paper N" from a subject name. Null when the name carries neither.
String? groupLabelOf(String subjectName) {
  final m = _label.firstMatch(subjectName);
  if (m == null) return null;
  final kind = m.group(1)!.toLowerCase() == 'group' ? 'Group' : 'Paper';
  return '$kind ${m.group(2)!.toUpperCase()}';
}

/// Groups subjects by their Group or Paper label, in order of first appearance. Returns an empty list (flat map)
/// when fewer than two groups are found, so a syllabus without groups looks exactly as before. Subjects without a
/// label go to an "Other" group at the end, only when at least two real groups exist.
List<SubjectGroup> groupSubjects(List<SubjectView> subjects) {
  final by = <String, List<SubjectView>>{};
  final loose = <SubjectView>[];
  for (final s in subjects) {
    final l = groupLabelOf(s.name);
    if (l == null) {
      loose.add(s);
    } else {
      (by[l] ??= []).add(s);
    }
  }
  if (by.length < 2) return const [];
  return [
    for (final e in by.entries) SubjectGroup(label: e.key, subjects: e.value),
    if (loose.isNotEmpty) SubjectGroup(label: 'Other', subjects: loose),
  ];
}
