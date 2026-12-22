import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

/// Exams Desk staff can pick: every track in the public catalogue (plan v2 §2), not only TNPSC.
/// Desk home watches [deskExamsProvider] once at start; pickers read [deskExams].
final deskExamsProvider = FutureProvider<Map<String, String>>((ref) async {
  final List<Map<String, dynamic>> items;
  try {
    items = await ref.watch(hmApiProvider).listExams();
  } on Object {
    return deskExams; // Offline or not signed in yet: keep what we have.
  }
  setDeskExams({
    for (final j in items)
      if (j['code'] is String) j['code'] as String: '${j['name'] ?? j['code']}',
  });
  return deskExams;
});

final Map<String, String> _catalogue = {};

/// Replaces the cached catalogue (also used by tests).
void setDeskExams(Map<String, String> exams) {
  _catalogue
    ..clear()
    ..addAll(exams);
}

/// Used until the catalogue loads (offline Desk, tests). Not a default exam: pickers start empty or on the record's own exam.
const _fallback = {
  'tnpsc-group-4': 'TNPSC Group 4',
  'tnpsc-group-2': 'TNPSC Group 2',
  'tnpsc-group-2a': 'TNPSC Group 2A',
  'tnpsc-group-1': 'TNPSC Group 1',
};

/// Exam code to name, catalogue first.
Map<String, String> get deskExams =>
    _catalogue.isEmpty ? _fallback : Map.unmodifiable(_catalogue);
