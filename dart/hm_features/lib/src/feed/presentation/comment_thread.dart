import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart' show messageOf;
import '../application/comment_thread_controller.dart';
import '../application/feed_controller.dart';
import '../domain/feed_models.dart';
import 'post_card.dart' show pickReportReason;

/// The comments of one post as a thread: compact rows, replies one level deep opened inline ("View 3 replies"),
/// Reply under every comment, a heart on every comment and reply. Loading, empty, error and retry states included.
class CommentsSection extends ConsumerWidget {
  const CommentsSection({
    super.key,
    required this.postId,
    required this.isDoubt,
    required this.onReply,
    this.keyFor,
    this.highlightId,
  });

  final String postId;
  final bool isDoubt;
  final void Function(CommentView target) onReply;

  /// Lets the screen scroll to a comment (opened from an activity row).
  final GlobalKey Function(String commentId)? keyFor;
  final String? highlightId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thread = ref.watch(commentThreadProvider(postId));
    return thread.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(vertical: HmSpace.lg),
        child: Semantics(
          label: 'Loading comments',
          child: const LinearProgressIndicator(),
        ),
      ),
      error: (e, _) => HmErrorView(
        key: const Key('comments-error'),
        message: messageOf(e),
        onRetry: () => ref.invalidate(commentThreadProvider(postId)),
      ),
      data: (s) {
        if (s.items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(HmSpace.lg),
            child: Column(
              key: const Key('comments-empty'),
              children: [
                const HmMey(HmPic.meyThink, size: 90),
                const SizedBox(height: HmSpace.sm),
                Text(
                  isDoubt
                      ? 'No answers yet. Know it? Help a mate.'
                      : 'No comments yet. Start the conversation.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final c in s.items) ...[
              CommentTile(
                key: keyFor?.call(c.id) ?? ValueKey(c.id),
                comment: c,
                postId: postId,
                onReply: onReply,
                highlighted: highlightId == c.id,
              ),
              _RepliesBlock(
                top: c,
                block: s.blocks[c.id] ?? const ReplyBlock(),
                postId: postId,
                onReply: onReply,
                keyFor: keyFor,
                highlightId: highlightId,
              ),
            ],
            if (s.loadingMore)
              const Padding(
                padding: EdgeInsets.all(HmSpace.md),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (s.moreFailed)
              _MoreRow(
                buttonKey: const Key('comments-more-retry'),
                label: 'Could not load more. Try again',
                onTap: () =>
                    ref.read(commentThreadProvider(postId).notifier).loadMore(),
              )
            else if (s.hasMore)
              _MoreRow(
                buttonKey: const Key('comments-more'),
                label: 'View more comments',
                onTap: () =>
                    ref.read(commentThreadProvider(postId).notifier).loadMore(),
              ),
          ],
        );
      },
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({this.buttonKey, required this.label, required this.onTap});

  final Key? buttonKey;

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton(
      key: buttonKey,
      onPressed: onTap,
      style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
      child: Text(label),
    ),
  );
}

class _RepliesBlock extends ConsumerWidget {
  const _RepliesBlock({
    required this.top,
    required this.block,
    required this.postId,
    required this.onReply,
    required this.keyFor,
    required this.highlightId,
  });

  final CommentView top;
  final ReplyBlock block;
  final String postId;
  final void Function(CommentView) onReply;
  final GlobalKey Function(String)? keyFor;
  final String? highlightId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (top.replyCount == 0 && block.items.isEmpty) {
      return const SizedBox.shrink();
    }
    final ctl = ref.read(commentThreadProvider(postId).notifier);
    final shown = block.items.length;
    final left = top.replyCount - shown;
    final n = top.replyCount;
    return Padding(
      padding: const EdgeInsets.only(left: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (block.expanded)
            for (final r in block.items)
              CommentTile(
                key: keyFor?.call(r.id) ?? ValueKey(r.id),
                comment: r,
                postId: postId,
                onReply: onReply,
                highlighted: highlightId == r.id,
              ),
          if (block.expanded && block.loading)
            const Padding(
              padding: EdgeInsets.all(HmSpace.sm),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (block.expanded && block.failed)
            _MoreRow(
              buttonKey: Key('replies-retry-${top.id}'),
              label: 'Could not load replies. Try again',
              onTap: () => ctl.loadMoreReplies(top.id),
            )
          else if (block.expanded && block.hasMore)
            _MoreRow(
              buttonKey: Key('replies-more-${top.id}'),
              label: left > 0
                  ? 'View $left more ${left == 1 ? 'reply' : 'replies'}'
                  : 'View more replies',
              onTap: () => ctl.loadMoreReplies(top.id),
            ),
          if (!block.expanded)
            _MoreRow(
              buttonKey: Key('replies-view-${top.id}'),
              label: 'View $n ${n == 1 ? 'reply' : 'replies'}',
              onTap: () => ctl.toggleReplies(top.id),
            )
          else if (!block.loading && !block.failed)
            _MoreRow(
              buttonKey: Key('replies-hide-${top.id}'),
              label: 'Hide replies',
              onTap: () => ctl.toggleReplies(top.id),
            ),
        ],
      ),
    );
  }
}

/// One comment or reply: small photo, name with an Author badge, the words, then time, Reply and a heart with its count.
class CommentTile extends ConsumerWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.postId,
    required this.onReply,
    this.highlighted = false,
  });

  final CommentView comment;
  final String postId;
  final void Function(CommentView) onReply;
  final bool highlighted;

  Future<void> _more(BuildContext context, WidgetRef ref, String choice) async {
    final toast = HmToast.of(context);
    if (choice == 'delete') {
      try {
        await ref.read(commentThreadProvider(postId).notifier).remove(comment);
        ref.invalidate(postProvider(postId));
        toast.show('Comment deleted.');
      } on Object catch (e) {
        toast.failure(e);
      }
      return;
    }
    final reason = await pickReportReason(context);
    if (reason == null) return;
    final msg = await ref
        .read(postActionsProvider)
        .report('post_comment', comment.id, reason);
    if (msg != null) toast.show(msg);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final c = comment;
    final avatar = c.isReply ? 24.0 : 30.0;
    final reduce = HmModes.reduceMotion(context);
    final toName = c.replyTo?.name;
    final startsWithMention = c.body.trimLeft().startsWith('@');
    final liked = c.likedByMe;
    final likeLabel = liked ? 'Unlike' : 'Like';
    return AnimatedContainer(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(vertical: HmSpace.xs),
      decoration: BoxDecoration(
        color: highlighted ? p.primary.withValues(alpha: 0.12) : null,
        borderRadius: BorderRadius.circular(HmRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: HmAvatar(
              avatarKey: c.author.avatarKey,
              name: c.author.name,
              size: avatar,
              ring: false,
            ),
          ),
          const SizedBox(width: HmSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: HmSpace.xs,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      c.author.name,
                      style: text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (c.isPostAuthor)
                      Container(
                        key: Key('author-badge-${c.id}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: p.surface2,
                          borderRadius: BorderRadius.circular(HmRadius.sm),
                          border: Border.all(color: p.outline),
                        ),
                        child: Text('Author', style: text.labelSmall),
                      ),
                    Text(
                      ago(c.createdAt, DateTime.now()),
                      style: text.labelSmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      if (toName != null && !startsWithMention)
                        TextSpan(
                          text: '@$toName ',
                          style: TextStyle(
                            color: p.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ..._bodySpans(c.body, p.primaryText),
                    ],
                  ),
                  style: text.bodyMedium?.copyWith(color: p.text),
                ),
                Row(
                  children: [
                    TextButton(
                      key: Key('reply-${c.id}'),
                      onPressed: () => onReply(c),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.only(right: HmSpace.md),
                      ),
                      child: Text(
                        'Reply',
                        style: text.labelMedium?.copyWith(
                          color: p.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (c.canDelete || !c.isMine)
                      PopupMenuButton<String>(
                        key: Key('more-${c.id}'),
                        tooltip: 'More for this comment',
                        icon: Icon(
                          Icons.more_horiz_rounded,
                          size: 18,
                          color: p.textMuted,
                        ),
                        onSelected: (v) => _more(context, ref, v),
                        itemBuilder: (_) => [
                          if (c.canDelete)
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          if (!c.isMine)
                            const PopupMenuItem(
                              value: 'report',
                              child: Text('Report'),
                            ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: '$likeLabel comment, ${c.likeCount} likes',
            excludeSemantics: true,
            child: InkResponse(
              key: Key('like-${c.id}'),
              radius: 26,
              onTap: () async {
                final toast = HmToast.of(context);
                try {
                  await ref
                      .read(commentThreadProvider(postId).notifier)
                      .setLike(c, !liked);
                } on Object catch (e) {
                  toast.failure(e);
                }
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                      color: liked ? p.error : p.textMuted,
                    ),
                    if (c.likeCount > 0)
                      Text(
                        '${c.likeCount}',
                        style: text.labelSmall?.copyWith(color: p.textMuted),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The words with each @handle in the link colour.
List<InlineSpan> _bodySpans(String body, Color link) {
  final out = <InlineSpan>[];
  var last = 0;
  for (final m in RegExp(
    r'(?<![\w@])@[A-Za-z0-9][A-Za-z0-9_.]{1,23}',
  ).allMatches(body)) {
    if (m.start > last) out.add(TextSpan(text: body.substring(last, m.start)));
    out.add(
      TextSpan(
        text: m.group(0),
        style: TextStyle(color: link, fontWeight: FontWeight.w700),
      ),
    );
    last = m.end;
  }
  if (last < body.length) out.add(TextSpan(text: body.substring(last)));
  return out;
}

/// The sticky input: a "Replying to name" bar with cancel when answering someone, then the field and Send.
class CommentComposer extends StatelessWidget {
  const CommentComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.replyingTo,
    required this.onCancelReply,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final CommentView? replyingTo;
  final VoidCallback onCancelReply;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final to = replyingTo;
    return Material(
      color: p.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (to != null)
              Semantics(
                liveRegion: true,
                child: Container(
                  key: const Key('replying-bar'),
                  color: p.surface2,
                  padding: const EdgeInsets.only(left: HmSpace.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: HmSpace.xs,
                          ),
                          child: Text(
                            'Replying to ${to.author.name}',
                            style: text.labelMedium?.copyWith(
                              color: p.textMuted,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('replying-cancel'),
                        tooltip: 'Cancel reply',
                        onPressed: onCancelReply,
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HmSpace.md,
                HmSpace.xs,
                HmSpace.xs,
                HmSpace.xs,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('comment-input'),
                      controller: controller,
                      focusNode: focusNode,
                      maxLength: 600,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: to == null
                            ? 'Write a comment'
                            : 'Write a reply',
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('comment-send'),
                    tooltip: to == null ? 'Send comment' : 'Send reply',
                    onPressed: sending ? null : onSend,
                    icon: sending
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
