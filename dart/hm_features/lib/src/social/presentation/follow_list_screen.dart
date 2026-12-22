import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/ports.dart' show messageOf;

import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../feed/domain/feed_models.dart' show trackName;
import '../../feed/presentation/feed_screens.dart' show PublicProfileScreen;
import '../application/follow_list_controller.dart';
import '../domain/social_models.dart';

/// Followers or following of one person, newest first, 20 at a time (r22). Each row: avatar, display name, exam and
/// a Follow button. Tapping the row opens that person's profile.
class FollowListScreen extends ConsumerWidget {
  const FollowListScreen({
    super.key,
    required this.userId,
    required this.kind,
    this.ownerName,
  });

  final String userId;
  final FollowKind kind;

  /// Shown in the empty message when this is someone else's list ("Kavi has no followers yet").
  final String? ownerName;

  String get _title => kind == FollowKind.followers ? 'Followers' : 'Following';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = FollowListKey(userId, kind);
    final list = ref.watch(followListProvider(key));
    return HmScreen(
      title: _title,
      body: list.when(
        loading: () => HmSkeletonList(label: 'Loading ${_title.toLowerCase()}'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(followListProvider(key)),
        ),
        data: (s) => FollowListBody(
          kind: kind,
          ownerName: ownerName,
          state: s,
          onLoadMore: () =>
              ref.read(followListProvider(key).notifier).loadMore(),
          onToggle: (row) async {
            final toast = HmToast.of(context);
            try {
              await ref
                  .read(followListProvider(key).notifier)
                  .setFollowing(row.person.id, !row.followedByMe);
            } on Object catch (e) {
              toast.failure(e);
            }
          },
          onOpen: (row) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PublicProfileScreen(userId: row.person.id),
            ),
          ),
        ),
      ),
    );
  }
}

/// Layout only, for tests and goldens.
class FollowListBody extends StatelessWidget {
  const FollowListBody({
    super.key,
    required this.kind,
    required this.state,
    required this.onToggle,
    required this.onOpen,
    this.onLoadMore,
    this.ownerName,
  });

  final FollowKind kind;
  final FollowListState state;
  final String? ownerName;
  final void Function(FollowRowView row) onToggle;
  final void Function(FollowRowView row) onOpen;
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.items.isEmpty) {
      final mine = ownerName == null;
      return HmEmptyView(
        title: kind == FollowKind.followers
            ? 'No followers yet'
            : 'Not following anyone yet',
        message: kind == FollowKind.followers
            ? (mine
                  ? 'When someone follows you, they appear here. Share a useful post to get started.'
                  : '$ownerName has no followers yet.')
            : (mine
                  ? 'Follow learners from the feed or search to see their posts under Mates.'
                  : '$ownerName is not following anyone yet.'),
      );
    }
    final p = context.hm;
    return ListView.separated(
      key: const Key('follow-list'),
      padding: const EdgeInsets.fromLTRB(
        HmSpace.md,
        HmSpace.sm,
        HmSpace.md,
        HmSpace.xl,
      ),
      itemCount: state.items.length + (state.hasMore ? 1 : 0),
      separatorBuilder: (_, _) => Divider(height: 1, color: p.outline),
      itemBuilder: (context, i) {
        if (i == state.items.length) {
          return _MoreRow(
            loading: state.loadingMore,
            failed: state.moreFailed,
            onLoad: onLoadMore,
          );
        }
        final row = state.items[i];
        return _PersonRow(
          row: row,
          onToggle: () => onToggle(row),
          onOpen: () => onOpen(row),
        );
      },
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.row,
    required this.onToggle,
    required this.onOpen,
  });

  final FollowRowView row;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final exam = trackName(row.trackCode);
    // At large text the button goes under the name, so the name is never cut to a few letters.
    final stacked = MediaQuery.textScalerOf(context).scale(16) / 16 > 1.4;
    final avatar = HmAvatar(
      avatarKey: row.person.avatarKey,
      name: row.person.name,
      size: 48,
    );
    final names = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          row.person.name,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (exam.isNotEmpty)
          Text(
            exam,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
      ],
    );
    final button = row.isMe
        ? null
        : HmChunkyButton(
            key: Key('follow-toggle-${row.person.id}'),
            label: row.followedByMe ? 'Following' : 'Follow',
            expand: false,
            tone: row.followedByMe
                ? HmButtonTone.secondary
                : HmButtonTone.primary,
            onPressed: onToggle,
          );
    return Semantics(
      container: true,
      label: '${row.person.name}${exam.isEmpty ? '' : ', preparing for $exam'}',
      child: InkWell(
        key: Key('follow-row-${row.person.id}'),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        avatar,
                        const SizedBox(width: HmSpace.md),
                        Expanded(child: names),
                      ],
                    ),
                    if (button != null) ...[
                      const SizedBox(height: HmSpace.sm),
                      button,
                    ],
                  ],
                )
              : Row(
                  children: [
                    avatar,
                    const SizedBox(width: HmSpace.md),
                    Expanded(child: names),
                    if (button != null) ...[
                      const SizedBox(width: HmSpace.sm),
                      button,
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.loading,
    required this.failed,
    required this.onLoad,
  });

  final bool loading;
  final bool failed;
  final VoidCallback? onLoad;

  @override
  Widget build(BuildContext context) {
    if (!loading && !failed) {
      // Reaching the end of the loaded rows asks for the next page.
      WidgetsBinding.instance.addPostFrameCallback((_) => onLoad?.call());
    }
    return Padding(
      padding: const EdgeInsets.all(HmSpace.md),
      child: Center(
        child: failed
            ? HmSecondaryButton(
                key: const Key('follow-list-retry'),
                label: 'Could not load more. Try again',
                onPressed: onLoad,
              )
            : const SizedBox(width: 24, height: 24, child: HmSpinner()),
      ),
    );
  }
}
