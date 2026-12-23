import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../desk_admin/presentation/staff_screen.dart';
import '../../sign_in/application/desk_sign_in_controller.dart';
import 'desk_global.dart';
import 'desk_home.dart';
import 'desk_ui.dart';
import 'desk_role_tours.dart';
import '../../common/desk_kit.dart';

/// Pending exam changes, for the dashboard (always the "pending" list, whatever tab Ops last opened).
final pendingExamChangesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final page = await ref
          .watch(hmApiProvider)
          .deskExamChanges(status: 'pending');
      return [
        for (final item in (page['items'] as List? ?? const []))
          (item as Map).cast<String, dynamic>(),
      ];
    });

String _greeting(DateTime now) {
  final h = now.toUtc().add(const Duration(hours: 5, minutes: 30)).hour;
  return h < 12
      ? 'Good morning'
      : h < 17
      ? 'Good afternoon'
      : 'Good evening';
}

String _today(DateTime now) {
  final l = now.toUtc().add(const Duration(hours: 5, minutes: 30));
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  return '${days[l.weekday - 1]}, ${months[l.month - 1]} ${l.day}, ${l.year}';
}

/// Desk home (design 06). Every number is live from the API; a section the role cannot open is left out.
class DeskDashboard extends ConsumerWidget {
  const DeskDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(deskSignInProvider).me;
    final held = me?.roles ?? const <String>[];
    final canOps = DeskSection.examChanges.openTo(held);
    final canStaff = DeskSection.staff.openTo(held);
    final changes = canOps ? ref.watch(pendingExamChangesProvider) : null;
    final staff = canStaff ? ref.watch(staffListProvider) : null;
    void go(DeskSection s) => ref.read(deskSectionProvider.notifier).go(s);
    final name = (me?.email ?? '').split('@').first;
    final now = DateTime.now();

    String count<T>(AsyncValue<T>? v, int Function(T) f) =>
        v?.whenOrNull(data: (d) => '${f(d)}') ?? '–';

    final pending = changes?.value ?? const [];
    final tour = deskRoleTour(held);
    final page = DeskPage(
      title: '${_greeting(now)}${name.isEmpty ? '' : ', $name'}',
      subtitle: '${_today(now)}\nWelcome back to your dashboard.',
      pic: HmPic.meyCheer,
      onRefresh: () async {
        ref.invalidate(pendingExamChangesProvider);
        ref.invalidate(staffListProvider);
        ref.invalidate(deskNoticesProvider);
      },
      actions: [
        if (tour != null) DeskTourButton(tour: tour),
        if (canOps)
          DeskButton(
            label: 'Open exam changes',
            primary: true,
            onPressed: () => go(DeskSection.examChanges),
          ),
      ],
      stats: [
        if (canOps)
          DeskStat(
            label: 'Exam changes to approve',
            value:
                changes?.whenOrNull(
                  data: (d) => d.isEmpty ? '0 · All clear' : '${d.length}',
                ) ??
                '–',
            valueColor: pending.isEmpty ? DeskColors.success : null,
            icon: Icons.public_rounded,
            sub: pending.isEmpty ? null : 'Action required',
            subColor: DeskColors.warning,
            onTap: () => go(DeskSection.examChanges),
          ),
        if (canStaff)
          DeskStat(
            label: 'Staff',
            value: count(staff, (s) => s.length),
            icon: Icons.group_outlined,
            sub: 'With a Desk role',
            onTap: () => go(DeskSection.staff),
          ),
      ],
      children: [
        const DeskGrid(
          flex: [3, 2],
          children: [
            DeskCard(
              title: 'Your queue',
              subtitle: 'What is waiting for you now',
              child: _Queue(),
            ),
            DeskCard(
              title: 'Tip',
              child: Text(
                'Pull down or press refresh on any page to load the latest numbers.',
                style: TextStyle(color: DeskColors.muted),
              ),
            ),
          ],
        ),
      ],
    );
    return tour == null ? page : DeskTourGate(tour: tour, child: page);
  }
}

/// Waiting work across every queue the roles can open (the same live counts as the bell).
class _Queue extends ConsumerWidget {
  const _Queue();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(deskNoticesProvider);
    return notices.when(
      loading: () => const DeskLoading(),
      error: (e, _) => DeskState.error(
        message: 'Could not load your queue.',
        onAction: () => ref.invalidate(deskNoticesProvider),
      ),
      data: (items) => items.isEmpty
          ? const DeskState(message: 'All clear. Nothing waiting.')
          : Column(
              children: [
                for (final n in items)
                  DeskRow(
                    leading: Icon(n.section.icon, color: DeskColors.amber),
                    title: '${n.count} ${n.text}',
                    chip: DeskChip(n.section.label),
                    onTap: () =>
                        ref.read(deskSectionProvider.notifier).go(n.section),
                  ),
              ],
            ),
    );
  }
}
