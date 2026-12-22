// Calendar entries for exam dates and planned study blocks (Phase 5).
import 'package:material_ui/material_ui.dart';

import '../tracks/application/tracks_provider.dart';
import 'ics.dart';

/// An all-day entry for an exam date from focus stats or My Plan (`examCode`, `examDate` "2026-12-20").
CalendarEvent examCalendarEvent(Map<dynamic, dynamic> e) {
  final date = DateTime.parse('${e['examDate']}');
  final name = examName(e['examCode']);
  return CalendarEvent(
    uid: 'exam-${e['examCode']}-${e['examDate']}',
    title: '$name exam',
    start: DateTime(date.year, date.month, date.day),
    allDay: true,
    description:
        'Check the official notification on tnpsc.gov.in for the exam time and centre. Added from HeyMey.',
  );
}

/// Minutes used for a planned task that has no time set.
const defaultBlockMinutes = 45;

/// Planner tasks laid out one after another from [startAt], skipping finished ones. A 10 minute gap between blocks.
List<CalendarEvent> studyBlockEvents(
  List<Map<String, dynamic>> tasks, {
  required DateTime startAt,
}) {
  final out = <CalendarEvent>[];
  var at = startAt;
  for (final t in tasks) {
    if (t['done'] == true) continue;
    final minutes = t['plannedMinutes'] is int
        ? t['plannedMinutes'] as int
        : defaultBlockMinutes;
    final end = at.add(Duration(minutes: minutes));
    final subject = t['subject'] == null ? null : '${t['subject']}';
    out.add(
      CalendarEvent(
        uid: 'task-${t['id']}',
        title: subject == null
            ? 'Study: ${t['title']}'
            : 'Study $subject: ${t['title']}',
        start: at,
        end: end,
        description: 'Planned in the HeyMey planner.',
      ),
    );
    at = end.add(const Duration(minutes: 10));
  }
  return out;
}

/// Combines a planner day ("2026-12-01") and a picked time into a local DateTime.
DateTime atTime(String day, TimeOfDay t) {
  final d = DateTime.parse(day);
  return DateTime(d.year, d.month, d.day, t.hour, t.minute);
}
