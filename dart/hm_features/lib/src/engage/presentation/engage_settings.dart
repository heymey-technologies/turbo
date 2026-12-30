import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../alerts/application/push_registration.dart';
import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../application/data_export_files.dart';
import '../application/device_notifications.dart';
import '../application/engage_providers.dart';

/// Settings > Notifications > Study reminder (release 2.3): one reminder a day at the learner's time. Turning it
/// on asks for the permission only if the phone still can; after a refusal it offers the phone's settings.
class StudyReminderTile extends ConsumerStatefulWidget {
  const StudyReminderTile({super.key});

  @override
  ConsumerState<StudyReminderTile> createState() => _StudyReminderTileState();
}

class _StudyReminderTileState extends ConsumerState<StudyReminderTile> {
  bool _busy = false;
  NotifyPermission? _permission;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final p = await ref.read(deviceNotificationsProvider).permission();
    if (mounted) setState(() => _permission = p);
  }

  Future<void> _apply({required bool on, int? minute}) async {
    final toast = HmToast.of(context);
    final device = ref.read(deviceNotificationsProvider);
    final memory = ref.read(engageMemoryProvider.notifier);
    setState(() => _busy = true);
    try {
      if (!on) {
        await device.cancelDaily();
        await memory.setReminder(on: false, minute: minute);
        return;
      }
      var p = await device.permission();
      if (p == NotifyPermission.prompt) p = await device.request();
      if (mounted) setState(() => _permission = p);
      if (p != NotifyPermission.granted) {
        toast.show(
          'Notifications are off for HeyMey on this phone. Turn them on in your phone settings to get the reminder.',
          kind: HmToastKind.permission,
          actionLabel: 'Open settings',
          onAction: () => device.openSettings(),
        );
        return;
      }
      unawaited(ref.read(pushRegistrarProvider).registerIfAvailable());
      final m =
          minute ??
          ref.read(engageMemoryProvider).value?.reminderMinute ??
          19 * 60;
      final ok = await device.scheduleDaily(
        minuteOfDay: m,
        title: reminderTitle,
        body: reminderBody,
        route: '/today',
      );
      await memory.setReminder(on: ok, minute: m);
      toast.show(
        ok
            ? 'Reminder set for ${formatReminderTime(m)} each day.'
            : 'This phone did not accept the reminder. Try again in a moment.',
        kind: ok ? HmToastKind.success : HmToastKind.error,
      );
    } on Object catch (e) {
      toast.show(failureOf(e).message, kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickTime(int minute) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      helpText: 'Study reminder time',
    );
    if (t == null || !mounted) return;
    await _apply(on: true, minute: t.hour * 60 + t.minute);
  }

  @override
  Widget build(BuildContext context) {
    final memory = ref.watch(engageMemoryProvider).value;
    final on = memory?.reminderOn ?? false;
    final minute = memory?.reminderMinute ?? 19 * 60;
    if (_permission == NotifyPermission.unsupported) {
      return const ListTile(
        key: Key('settings-reminder'),
        minTileHeight: 56,
        leading: Icon(Icons.alarm_rounded),
        title: Text(
          'Study reminder',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('Daily reminders work in the Android app.'),
      );
    }
    return Column(
      children: [
        SwitchListTile(
          key: const Key('settings-reminder'),
          secondary: const Icon(Icons.alarm_rounded),
          title: const Text(
            'Study reminder',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            _permission == NotifyPermission.denied && !on
                ? 'Notifications are off for HeyMey in your phone settings.'
                : 'One reminder a day at a time you pick.',
          ),
          value: on,
          onChanged: _busy || memory == null ? null : (v) => _apply(on: v),
        ),
        if (on)
          ListTile(
            key: const Key('settings-reminder-time'),
            minTileHeight: 56,
            leading: const SizedBox(width: 24),
            title: const Text('Reminder time'),
            subtitle: Text(formatReminderTime(minute)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: _busy ? null : () => _pickTime(minute),
          ),
      ],
    );
  }
}

/// Settings > Your data > Get a copy of my data. Downloads the learner's own data from `GET /v1/me/export` and
/// hands it to the share sheet (save to Files, email it to yourself). If this server does not offer the export
/// yet, it opens Help, where staff send it by email.
class ExportDataTile extends ConsumerStatefulWidget {
  const ExportDataTile({super.key, this.onFallback});

  final VoidCallback? onFallback;

  @override
  ConsumerState<ExportDataTile> createState() => _ExportDataTileState();
}

class _ExportDataTileState extends ConsumerState<ExportDataTile> {
  bool _busy = false;

  Future<void> _export() async {
    final toast = HmToast.of(context);
    setState(() => _busy = true);
    try {
      final data = await ref.read(hmApiProvider).exportMyData();
      await ref
          .read(shareServiceProvider)
          .shareFiles(
            dataExportFiles(data, DateTime.now()),
            subject: 'My HeyMey data',
          );
    } on HmApiException catch (e) {
      if (e.statusCode == 404 && widget.onFallback != null) {
        toast.show(
          'The download is not ready on our side yet. Ask from Help and we email it to you.',
          kind: HmToastKind.info,
        );
        widget.onFallback!();
      } else {
        toast.show(failureOf(e).message, kind: failureOf(e).kind);
      }
    } on Object catch (e) {
      toast.show(failureOf(e).message, kind: failureOf(e).kind);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListTile(
    key: const Key('settings-download-data'),
    minTileHeight: 56,
    leading: _busy
        ? const SizedBox(width: 24, height: 24, child: HmSpinner())
        : const Icon(Icons.download_rounded),
    title: const Text(
      'Get a copy of my data',
      style: TextStyle(fontWeight: FontWeight.w700),
    ),
    subtitle: Text(
      _busy
          ? 'Preparing your file'
          : 'Your profile, study history and posts, as a file you can keep.',
    ),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: _busy ? null : _export,
  );
}
