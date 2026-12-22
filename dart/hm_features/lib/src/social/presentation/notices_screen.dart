import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/ports.dart' show messageOf;

import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/notices_controller.dart';
import '../domain/social_models.dart';
import 'follow_requests_strip.dart';
import 'notice_tile.dart';

/// The in-app inbox (r22): who followed you. Opening it marks everything read; unread rows keep a dot for this
/// visit. Tapping a row opens that person's profile.
class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  var _marked = false;

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(noticesProvider);
    // Mark read once the list has loaded, so the dots show for this visit and the badge clears.
    if (!_marked && inbox.hasValue && (inbox.value?.unread ?? 0) > 0) {
      _marked = true;
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) ref.read(noticesProvider.notifier).markAllRead();
      });
    }
    return HmScreen(
      title: 'Activity',
      onRefresh: () async => ref.refresh(noticesProvider.future),
      body: inbox.when(
        loading: () => const HmSkeletonList(label: 'Loading activity'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(noticesProvider),
        ),
        data: (s) => NoticesBody(
          items: s.items,
          hasMore: s.hasMore,
          loadingMore: s.loadingMore,
          onLoadMore: () => ref.read(noticesProvider.notifier).loadMore(),
          onOpen: (n) => openNoticeTarget(context, n),
          header: const FollowRequestsStrip(),
        ),
      ),
    );
  }
}

/// Layout only, for tests and goldens.
class NoticesBody extends StatelessWidget {
  const NoticesBody({
    super.key,
    required this.items,
    required this.onOpen,
    this.hasMore = false,
    this.loadingMore = false,
    this.onLoadMore,
    this.now,
    this.header,
  });

  final List<NoticeView> items;
  final void Function(NoticeView notice) onOpen;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;
  final DateTime? now;

  /// Shown above the groups (follow requests). Null in layout tests.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      final empty = const HmEmptyView(
        title: 'Nothing new',
        message:
            'Follows, requests, reactions, comments and reposts show up here. Posts that help other learners are the best way to be found.',
      );
      return header == null
          ? empty
          : Column(
              children: [
                header!,
                Expanded(child: empty),
              ],
            );
    }
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final clock = now ?? DateTime.now();
    final groups = groupNotices(items, clock);
    return ListView(
      key: const Key('notices-list'),
      padding: const EdgeInsets.only(bottom: HmSpace.xl),
      children: [
        ?header,
        for (final MapEntry(key: group, value: rows) in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HmSpace.lg,
              HmSpace.lg,
              HmSpace.lg,
              HmSpace.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                group.label,
                key: Key('notices-group-${group.name}'),
                style: text.titleMedium,
              ),
            ),
          ),
          for (final n in rows)
            NoticeTile(key: ValueKey(n.id), notice: n, now: clock),
        ],
        if (hasMore)
          Padding(
            padding: const EdgeInsets.all(HmSpace.md),
            child: Center(
              child: HmSecondaryButton(
                key: const Key('notices-more'),
                label: loadingMore ? 'Loading…' : 'Show older',
                onPressed: loadingMore ? null : onLoadMore,
              ),
            ),
          ),
        if (items.isNotEmpty && !hasMore)
          Padding(
            padding: const EdgeInsets.all(HmSpace.lg),
            child: Text(
              'That is everything.',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
      ],
    );
  }
}
