import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../alerts/application/push_registration.dart';
import '../application/analytics.dart';
import '../application/device_notifications.dart';
import '../application/engage_providers.dart';
import '../domain/engage_rules.dart';
import 'next_step_panel.dart';

/// Asks for notifications at a moment that makes sense (release 2.3, engagement step 6): after the learner's
/// first finished activity, never at launch. One honest sheet says exactly what we send, then the phone's own
/// prompt. "Not now" is final for this phone; Settings can turn reminders on later.
abstract final class NotifyExplainer {
  /// Shows the sheet once, when the phone can still ask. Returns true when reminders were turned on.
  static Future<bool> maybeShow(BuildContext context, WidgetRef ref) async {
    final memory = await ref.read(engageMemoryProvider.future);
    if (memory.notifyAsked) return false;
    final device = ref.read(deviceNotificationsProvider);
    final status = await device.permission();
    if (status != NotifyPermission.prompt) return false;
    if (!context.mounted) return false;
    await ref.read(engageMemoryProvider.notifier).markNotifyAsked();
    track(ref, Ev.notifyPrompt, {'result': 'shown'});
    if (!context.mounted) return false;
    final yes = await showHmSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const NotifyExplainerView(),
    );
    if (yes != true) {
      track(ref, Ev.notifyPrompt, {'result': 'not_now'});
      return false;
    }
    final after = await device.request();
    track(ref, Ev.notifyPrompt, {'result': after.name});
    if (after != NotifyPermission.granted) return false;
    unawaited(ref.read(pushRegistrarProvider).registerIfAvailable());
    final minute = memory.reminderMinute;
    final ok = await device.scheduleDaily(
      minuteOfDay: minute,
      title: reminderTitle,
      body: reminderBody,
      route: '/today',
    );
    await ref
        .read(engageMemoryProvider.notifier)
        .setReminder(on: ok, minute: minute);
    if (context.mounted && ok) {
      HmToast.show(
        context,
        'Reminder set for ${formatReminderTime(minute)} each day. Change it in Settings.',
        kind: HmToastKind.success,
      );
    }
    return ok;
  }
}

/// The explainer's content. Layout only, for tests and goldens.
class NotifyExplainerView extends StatelessWidget {
  const NotifyExplainerView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    Widget line(IconData icon, String words) => Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: p.primary),
          const SizedBox(width: HmSpace.md),
          Expanded(child: Text(words, style: text.bodyLarge)),
        ],
      ),
    );
    return SingleChildScrollView(
      key: const Key('notify-explainer'),
      padding: const EdgeInsets.fromLTRB(HmSpace.xl, 0, HmSpace.xl, HmSpace.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: HmMey(HmPic.meyCalendar, size: 96)),
            const SizedBox(height: HmSpace.md),
            Semantics(
              header: true,
              child: Text(
                'Want a nudge at your study time?',
                style: text.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: HmSpace.lg),
            line(
              Icons.alarm_rounded,
              'One reminder a day, at a time you pick (7:00 pm to start).',
            ),
            line(
              Icons.campaign_outlined,
              'Exam alerts from official notices: new dates, results, admit cards.',
            ),
            line(
              Icons.bedtime_outlined,
              'Nothing during your quiet hours, and no ads.',
            ),
            line(Icons.tune_rounded, 'Turn any of it off later in Settings.'),
            const SizedBox(height: HmSpace.sm),
            HmPrimaryButton(
              key: const Key('notify-yes'),
              label: 'Turn on reminders',
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: HmSpace.sm),
            Center(
              child: TextButton(
                key: const Key('notify-not-now'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Not now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Everything that follows a finished activity, in order: remember it, celebrate real milestones, then (once)
/// offer reminders. Never throws; a failure here must not spoil the result screen.
Future<void> afterWin(
  BuildContext context,
  WidgetRef ref,
  ActivityDone done, {
  bool firstLampLit = false,
}) async {
  try {
    track(ref, Ev.activityDone, {
      'kind': done.kind.name,
      if (done.total != null) 'count': done.total!,
    });
    final reached = await recordFinished(ref, done, firstLampLit: firstLampLit);
    for (final m in reached) {
      track(ref, Ev.milestone, {'kind': m.name});
    }
    if (!context.mounted) return;
    await celebrateMilestones(context, reached);
    if (!context.mounted) return;
    await _serverRewards(context, ref);
    if (!context.mounted) return;
    await NotifyExplainer.maybeShow(context, ref);
  } on Object {
    // Engagement extras are optional.
  }
}

/// Asks the server which milestones this activity reached and whether today's surprise bonus came up, then says
/// so in one toast. Points only. Quiet when nothing was earned or the server is unreachable.
Future<void> _serverRewards(BuildContext context, WidgetRef ref) async {
  final toast = HmToast.of(context);
  final Map<String, dynamic> r;
  try {
    r = await ref.read(hmApiProvider).checkMilestones();
  } on Object {
    return;
  }
  final msg = serverRewardMessage(r);
  if (msg != null) toast.show(msg, kind: HmToastKind.success);
}

/// The toast text for a `MilestoneCheck` reply, or null when nothing was earned.
String? serverRewardMessage(Map<String, dynamic> r) {
  var milestonePoints = 0;
  final earned = r['earned'];
  if (earned is List) {
    for (final e in earned) {
      if (e is Map && e['points'] is int) milestonePoints += e['points'] as int;
    }
  }
  final surprise = r['surprisePoints'] is int ? r['surprisePoints'] as int : 0;
  if (surprise > 0 && milestonePoints > 0) {
    return 'Surprise bonus: $surprise Points, plus $milestonePoints Points for a milestone.';
  }
  if (surprise > 0) {
    return 'Surprise bonus: $surprise Points for studying today.';
  }
  if (milestonePoints > 0) {
    return 'Milestone reached: $milestonePoints Points added.';
  }
  return null;
}
