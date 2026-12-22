// Desk notifications (r22): a full page with an inbox, filters (read state, type, date), paging, "mark all read" and links
// that open the queue each notice is about. The top-bar bell shows the unread count and opens this page.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/desk_kit.dart';
import '../../sign_in/application/desk_sign_in_controller.dart';
import 'desk_home.dart';
import 'desk_ui.dart';

/// What the inbox is filtered by.
class NoticeFilter {
  const NoticeFilter({
    this.state = 'all',
    this.type,
    this.from,
    this.to,
    this.offset = 0,
  });
  final String state;
  final String? type;
  final DateTime? from;
  final DateTime? to;
  final int offset;

  static const pageSize = 25;
  bool get active =>
      state != 'all' || type != null || from != null || to != null;

  NoticeFilter copy({
    String? state,
    Object? type = _keep,
    Object? from = _keep,
    Object? to = _keep,
    int? offset,
  }) => NoticeFilter(
    state: state ?? this.state,
    type: identical(type, _keep) ? this.type : type as String?,
    from: identical(from, _keep) ? this.from : from as DateTime?,
    to: identical(to, _keep) ? this.to : to as DateTime?,
    offset: offset ?? 0,
  );
}

const Object _keep = Object();

class NoticeFilterNotifier extends Notifier<NoticeFilter> {
  @override
  NoticeFilter build() => const NoticeFilter();
  void set(NoticeFilter f) => state = f;
}

/// The clock the inbox uses for "5 min ago" labels. Tests pin it.
final deskNowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final noticeFilterProvider =
    NotifierProvider<NoticeFilterNotifier, NoticeFilter>(
      NoticeFilterNotifier.new,
    );

final deskInboxProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final f = ref.watch(noticeFilterProvider);
  String? end(DateTime? d) => d == null
      ? null
      : DateTime(d.year, d.month, d.day, 23, 59, 59).toUtc().toIso8601String();
  return ref
      .watch(hmApiProvider)
      .deskNotifications(
        state: f.state,
        type: f.type,
        from: f.from?.toUtc().toIso8601String(),
        to: end(f.to),
        offset: f.offset,
        limit: NoticeFilter.pageSize,
      );
});

/// Unread count for the bell. It is read again whenever staff move to another Desk section.
final deskUnreadProvider = FutureProvider.autoDispose<int>((ref) async {
  ref.watch(deskSectionProvider);
  try {
    return await ref.watch(hmApiProvider).deskUnread();
  } on Object {
    return 0; // The bell never blocks Desk; the inbox page shows the real error.
  }
});

const _types = {
  'support': 'Support',
  'moderation': 'Moderation',
  'review': 'Review',
  'content': 'Content',
  'ops': 'Operations',
  'system': 'System',
};

IconData _typeIcon(String t) => switch (t) {
  'support' => Icons.support_agent_rounded,
  'moderation' => Icons.shield_outlined,
  'review' => Icons.fact_check_outlined,
  'content' => Icons.description_outlined,
  'ops' => Icons.dashboard_customize_outlined,
  _ => Icons.info_outline_rounded,
};

/// "5 min ago", "yesterday" or a date.
String noticeAgo(DateTime at, DateTime now) {
  final d = now.difference(at);
  if (d.inMinutes < 1) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  if (d.inDays == 1) return 'yesterday';
  return deskDay(at.toLocal());
}

class DeskNotificationsScreen extends ConsumerWidget {
  const DeskNotificationsScreen({super.key});

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final messenger = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).markDeskNoticesRead(all: true);
      ref.invalidate(deskInboxProvider);
      ref.invalidate(deskUnreadProvider);
    } on Object catch (e) {
      messenger.show(deskError(e), kind: HmToastKind.error);
    }
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> n,
  ) async {
    final messenger = HmToast.of(context);
    final held = ref.read(deskSignInProvider).me?.roles ?? const <String>[];
    final section = DeskSection.values
        .where((s) => s.name == n['section'])
        .firstOrNull;
    if (n['read'] != true) {
      try {
        await ref.read(hmApiProvider).markDeskNoticesRead(ids: ['${n['id']}']);
        ref.invalidate(deskInboxProvider);
        ref.invalidate(deskUnreadProvider);
      } on Object {
        // Reading is a convenience; opening the queue still works.
      }
    }
    if (section == null || !section.openTo(held)) {
      messenger.success('Your role cannot open that page.');
      return;
    }
    ref.read(deskSectionProvider.notifier).go(section);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(noticeFilterProvider);
    final inbox = ref.watch(deskInboxProvider);
    void set(NoticeFilter n) => ref.read(noticeFilterProvider.notifier).set(n);
    final unread = deskInt(inbox.value?['unread']);
    final total = deskInt(inbox.value?['total']);
    final rows = deskItems(inbox.value);
    final now = ref.watch(deskNowProvider)();
    return DeskPage(
      title: 'Notifications',
      subtitle:
          'What is waiting for your roles. Each notice counts a real queue and '
          'opens it. A notice turns unread again when its count changes.',
      pic: HmPic.meyReading,
      onRefresh: () async {
        ref.invalidate(deskInboxProvider);
        ref.invalidate(deskUnreadProvider);
      },
      actions: [
        DeskButton(
          key: const Key('mark-all-read'),
          label: 'Mark all read',
          icon: Icons.done_all_rounded,
          primary: false,
          onPressed: unread > 0 ? () => _markAll(context, ref) : null,
        ),
      ],
      stats: [
        DeskStat(
          label: 'Unread',
          value: inbox.hasValue ? '$unread' : '–',
          icon: Icons.mark_email_unread_outlined,
          valueColor: unread > 0 ? DeskColors.amber : null,
        ),
      ],
      children: [
        DeskCard(
          title: 'Inbox',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DeskFilterBar(
                onClear: f.active ? () => set(const NoticeFilter()) : null,
                children: [
                  DeskSelect<String>(
                    key: const Key('filter-state'),
                    label: 'Show',
                    value: f.state == 'all' ? null : f.state,
                    options: const {'unread': 'Unread', 'read': 'Read'},
                    onChanged: (v) => set(f.copy(state: v ?? 'all')),
                  ),
                  DeskSelect<String>(
                    key: const Key('filter-type'),
                    label: 'Type',
                    value: f.type,
                    options: _types,
                    onChanged: (v) => set(f.copy(type: v)),
                  ),
                  DeskDateField(
                    key: const Key('filter-from'),
                    label: 'From',
                    value: f.from,
                    onChanged: (v) => set(f.copy(from: v)),
                  ),
                  DeskDateField(
                    key: const Key('filter-to'),
                    label: 'To',
                    value: f.to,
                    onChanged: (v) => set(f.copy(to: v)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              inbox.when(
                loading: () => const DeskLoading(),
                error: (e, _) => DeskState.error(
                  message: deskError(e),
                  onAction: () => ref.invalidate(deskInboxProvider),
                ),
                data: (_) => rows.isEmpty
                    ? DeskState(
                        message: f.active
                            ? 'No notices match these filters.'
                            : 'All clear. Nothing is waiting for your roles.',
                        actionLabel: f.active ? 'Clear filters' : null,
                        onAction: f.active
                            ? () => set(const NoticeFilter())
                            : null,
                      )
                    : Column(
                        children: [
                          for (final n in rows)
                            _NoticeRow(
                              notice: n,
                              now: now,
                              onOpen: () => _open(context, ref, n),
                            ),
                          DeskPager(
                            offset: f.offset,
                            limit: NoticeFilter.pageSize,
                            total: total,
                            onOffset: (o) => set(f.copy(offset: o)),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({
    required this.notice,
    required this.now,
    required this.onOpen,
  });
  final Map<String, dynamic> notice;
  final DateTime now;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final read = notice['read'] == true;
    final at = DateTime.tryParse('${notice['updatedAt']}') ?? now;
    final type = '${notice['type']}';
    return InkWell(
      key: Key('notice-${notice['id']}'),
      onTap: onOpen,
      borderRadius: BorderRadius.circular(HmRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: DeskColors.border)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: read ? 'Read' : 'Unread',
              child: Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 8, right: 12),
                decoration: BoxDecoration(
                  color: read ? Colors.transparent : DeskColors.amber,
                  shape: BoxShape.circle,
                  border: read ? Border.all(color: DeskColors.border) : null,
                ),
              ),
            ),
            Icon(_typeIcon(type), color: DeskColors.amber),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${notice['title']}',
                    style: TextStyle(
                      color: DeskColors.text,
                      fontWeight: read ? FontWeight.w600 : FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${notice['body']}',
                    style: const TextStyle(color: DeskColors.muted),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DeskChip(_types[type] ?? type, color: DeskColors.info),
                      Text(
                        noticeAgo(at, now),
                        style: const TextStyle(
                          color: DeskColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6, left: 8),
              child: Icon(Icons.chevron_right_rounded, color: DeskColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
