import 'package:flutter/foundation.dart';

import 'plan_models.dart';

/// One weekly goal: a target sized from the user's own plan and the real progress against it.
@immutable
class WeeklyGoal {
  const WeeklyGoal({
    required this.id,
    required this.label,
    required this.done,
    required this.target,
    required this.unit,
  });

  final String id;
  final String label;
  final int done;
  final int target;

  /// Short unit for the count, e.g. "steps", "days", "min".
  final String unit;

  bool get met => target > 0 && done >= target;
  double get fraction => target <= 0 ? 0 : (done / target).clamp(0, 1);
}

/// The Monday that starts [day]'s week (the plan uses IST dates from the server).
DateTime weekStartOf(DateTime day) {
  final d = DateTime.utc(day.year, day.month, day.day);
  return d.subtract(Duration(days: d.weekday - DateTime.monday));
}

/// Three goals for this week, sized from the plan (plan v2 section 5): the plan's steps, the days
/// that have something planned, and the planned minutes. Progress counts only steps marked done.
/// Skipped and moved steps are not counted on either side. Returns an empty list when nothing is
/// planned this week, so no goal is ever invented.
List<WeeklyGoal> weeklyGoals(List<PlanDayView> week) {
  final items = [
    for (final d in week)
      for (final i in d.items)
        if (i.status == PlanItemStatusView.pending ||
            i.status == PlanItemStatusView.done)
          i,
  ];
  if (items.isEmpty) return const [];
  final done = items.where((i) => i.status == PlanItemStatusView.done);
  final plannedDays = {
    for (final i in items) DateTime.utc(i.day.year, i.day.month, i.day.day),
  };
  final studiedDays = {
    for (final i in done) DateTime.utc(i.day.year, i.day.month, i.day.day),
  };
  final plannedMinutes = items.fold<int>(0, (s, i) => s + i.minutes);
  final doneMinutes = done.fold<int>(0, (s, i) => s + i.minutes);
  return [
    WeeklyGoal(
      id: 'steps',
      label: 'Finish your plan steps',
      done: done.length,
      target: items.length,
      unit: 'steps',
    ),
    WeeklyGoal(
      id: 'days',
      label: 'Study on your planned days',
      done: studiedDays.length,
      target: plannedDays.length,
      unit: 'days',
    ),
    WeeklyGoal(
      id: 'minutes',
      label: 'Put in your planned minutes',
      done: doneMinutes,
      target: plannedMinutes,
      unit: 'min',
    ),
  ];
}
