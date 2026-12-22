// "Add to calendar" without Google sign-in (Phase 5): an iCalendar (.ics, RFC 5545) file any calendar app can open.
import 'package:flutter/foundation.dart';

/// One calendar entry. An all-day entry (exam dates) uses only the date part of [start].
@immutable
class CalendarEvent {
  const CalendarEvent({
    required this.uid,
    required this.title,
    required this.start,
    this.end,
    this.allDay = false,
    this.description,
  });

  /// Stable per entry, so importing the same file twice updates instead of duplicating.
  final String uid;
  final String title;
  final DateTime start;

  /// Timed entries only; defaults to one hour after [start].
  final DateTime? end;
  final bool allDay;
  final String? description;

  DateTime get endOrDefault => end ?? start.add(const Duration(hours: 1));
}

String _two(int n) => n.toString().padLeft(2, '0');

String _date(DateTime d) => '${d.year}${_two(d.month)}${_two(d.day)}';

String _utc(DateTime d) {
  final u = d.toUtc();
  return '${_date(u)}T${_two(u.hour)}${_two(u.minute)}${_two(u.second)}Z';
}

/// Escapes text values (RFC 5545 3.3.11).
String icsEscape(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll(';', r'\;')
    .replaceAll(',', r'\,')
    .replaceAll('\r\n', r'\n')
    .replaceAll('\n', r'\n');

/// Folds a content line at 75 characters (RFC 5545 3.1).
String icsFold(String line) {
  if (line.length <= 75) return line;
  final out = StringBuffer(line.substring(0, 75));
  for (var i = 75; i < line.length; i += 74) {
    final end = i + 74 < line.length ? i + 74 : line.length;
    out
      ..write('\r\n ')
      ..write(line.substring(i, end));
  }
  return out.toString();
}

/// The whole calendar file. [now] stamps each entry (DTSTAMP).
String buildIcs(List<CalendarEvent> events, {required DateTime now}) {
  final lines = <String>[
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//HeyMey//Study plan//EN',
    'CALSCALE:GREGORIAN',
    'METHOD:PUBLISH',
  ];
  for (final e in events) {
    lines
      ..add('BEGIN:VEVENT')
      ..add('UID:${e.uid}@heymey.app')
      ..add('DTSTAMP:${_utc(now)}');
    if (e.allDay) {
      final next = DateTime(e.start.year, e.start.month, e.start.day + 1);
      lines
        ..add('DTSTART;VALUE=DATE:${_date(e.start)}')
        ..add('DTEND;VALUE=DATE:${_date(next)}');
    } else {
      lines
        ..add('DTSTART:${_utc(e.start)}')
        ..add('DTEND:${_utc(e.endOrDefault)}');
    }
    lines.add('SUMMARY:${icsEscape(e.title)}');
    if (e.description != null && e.description!.isNotEmpty) {
      lines.add('DESCRIPTION:${icsEscape(e.description!)}');
    }
    lines.add('END:VEVENT');
  }
  lines.add('END:VCALENDAR');
  return '${lines.map(icsFold).join('\r\n')}\r\n';
}
