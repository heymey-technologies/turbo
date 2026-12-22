// "Add to calendar" (Phase 5). Android: one entry opens the phone's calendar with the details filled in
// (ACTION_INSERT, no permission). Several entries, or when no calendar app answers: share an .ics file.
// Web: download the .ics file. No Google sign-in; a calendar that stays in sync uses the private subscription link
// (calendar_feed_screen.dart, ADR 0016).
import 'dart:convert';

import 'package:hm_design/hm_design.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'ics.dart';
import 'save_file_stub.dart'
    if (dart.library.js_interop) 'save_file_web.dart'
    as file;

/// How the entries reached a calendar, for the message shown after.
enum CalendarOutcome { opened, shared, downloaded, failed }

abstract interface class CalendarPort {
  Future<CalendarOutcome> add(
    List<CalendarEvent> events, {
    required String fileName,
  });
}

class DeviceCalendar implements CalendarPort {
  const DeviceCalendar();

  static const _channel = MethodChannel('app.heymey/calendar');

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> _insert(CalendarEvent e) async {
    try {
      return await _channel.invokeMethod<bool>('insert', {
            'title': e.title,
            'description': e.description ?? '',
            'begin': e.start.millisecondsSinceEpoch,
            'end': e.allDay
                ? DateTime(
                    e.start.year,
                    e.start.month,
                    e.start.day + 1,
                  ).millisecondsSinceEpoch
                : e.endOrDefault.millisecondsSinceEpoch,
            'allDay': e.allDay,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<CalendarOutcome> add(
    List<CalendarEvent> events, {
    required String fileName,
  }) async {
    if (events.isEmpty) return CalendarOutcome.failed;
    if (_android && events.length == 1 && await _insert(events.first)) {
      return CalendarOutcome.opened;
    }
    final ics = buildIcs(events, now: DateTime.now());
    if (kIsWeb) {
      return await file.downloadFile(fileName, 'text/calendar', ics)
          ? CalendarOutcome.downloaded
          : CalendarOutcome.failed;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              Uint8List.fromList(utf8.encode(ics)),
              mimeType: 'text/calendar',
              name: fileName,
            ),
          ],
          fileNameOverrides: [fileName],
        ),
      );
      return CalendarOutcome.shared;
    } on Object {
      return CalendarOutcome.failed;
    }
  }
}

final calendarPortProvider = Provider<CalendarPort>(
  (ref) => const DeviceCalendar(),
);

/// Adds entries and says what happened in a snack bar.
Future<void> addToCalendar(
  BuildContext context,
  WidgetRef ref,
  List<CalendarEvent> events, {
  required String fileName,
}) async {
  final messenger = HmToast.of(context);
  final r = await ref
      .read(calendarPortProvider)
      .add(events, fileName: fileName);
  final msg = switch (r) {
    CalendarOutcome.opened => null,
    CalendarOutcome.shared => 'Pick your calendar app to add it.',
    CalendarOutcome.downloaded =>
      'Calendar file saved. Open it to add it to your calendar.',
    CalendarOutcome.failed => 'Could not open a calendar. Try again later.',
  };
  if (msg != null) messenger.show(msg);
}

/// A text button that adds [events()] to the calendar.
class AddToCalendarButton extends ConsumerWidget {
  const AddToCalendarButton({
    super.key,
    required this.events,
    required this.fileName,
    this.label = 'Add to calendar',
  });

  final List<CalendarEvent> Function() events;
  final String fileName;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    icon: const Icon(Icons.event_available_rounded),
    label: Text(label),
    onPressed: () => addToCalendar(context, ref, events(), fileName: fileName),
  );
}
