import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/feed_controller.dart';
import '../domain/feed_models.dart';
import 'feed_screens.dart';
import 'post_media.dart';
import '../application/share_to_chat.dart';
import 'share_sheet.dart';
import 'reaction_picker.dart';

const _kindLabel = {
  'doubt': ('Doubt', Icons.help_outline_rounded),
  'question': ('Question to solve', Icons.quiz_outlined),
  'study_log': ('Study log', Icons.timer_outlined),
  'milestone': ('Milestone', Icons.emoji_events_outlined),
  'mock_score': ('Mock score', Icons.fact_check_outlined),
};

/// One post: author, kind, text, photos, and React · Comment · Repost · Save · Share. A repost shows the original
/// inside. My own posts also show how many learners saw them (only to me). A post that stays on screen for a
/// second counts as seen.
class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post, this.openable = true});

  final PostView post;

  /// False on the post's own page.
  final bool openable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final t = post.target;
    final actions = ref.read(postActionsProvider);
    void open() => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PostScreen(postId: t.id)));
    void say(String? msg) {
      if (msg != null && context.mounted) _snack(context, msg);
    }

    return SeenOnScreen(
      onSeen: () => ref.read(postViewReporterProvider).seen(t),
      child: HmCard(
        key: Key('post-${post.id}'),
        onTap: openable ? open : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (post.repostOf != null)
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.sm),
                child: Row(
                  children: [
                    Icon(Icons.repeat_rounded, size: 16, color: p.textMuted),
                    const SizedBox(width: HmSpace.xs),
                    Text(
                      '${post.isMine ? 'You' : post.author.name} reposted',
                      style: text.labelMedium?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
            _Header(post: t, onMenu: () => _menu(context, ref, post)),
            const SizedBox(height: HmSpace.sm),
            if (_kindLabel[t.kind] case (final label, final icon))
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.xs),
                child: HmTag(label: label, icon: icon, dense: true),
              ),
            if (t.body.isNotEmpty) Text(t.body, style: text.bodyLarge),
            if (t.images.isNotEmpty) ...[
              if (t.body.isNotEmpty) const SizedBox(height: HmSpace.sm),
              PostImages(images: t.images),
            ],
            if (t.likeCount > 0 || t.impressions != null) ...[
              const SizedBox(height: HmSpace.sm),
              Row(
                children: [
                  ReactionSummary(post: t),
                  const Spacer(),
                  if (t.impressions case final seen?)
                    Semantics(
                      label:
                          'Seen by $seen ${seen == 1 ? 'learner' : 'learners'}. Only you can see this.',
                      excludeSemantics: true,
                      child: Tooltip(
                        message: 'Only you can see this',
                        child: Row(
                          key: Key('impressions-${t.id}'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 16,
                              color: p.textMuted,
                            ),
                            const SizedBox(width: HmSpace.xs),
                            Text(
                              'Seen by $seen',
                              style: text.bodySmall?.copyWith(
                                color: p.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: HmSpace.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ReactionButton(
                        key: Key('like-${post.id}'),
                        mine: t.myReaction,
                        total: t.likeCount,
                        onReact: (r) async => say(await actions.react(post, r)),
                      ),
                      HmIconButton(
                        key: Key('comment-${post.id}'),
                        name: HmIconName.comment,
                        count: t.commentCount,
                        burst: false,
                        onTap: open,
                      ),
                      HmIconButton(
                        key: Key('repost-${post.id}'),
                        name: HmIconName.repost,
                        active: t.repostedByMe,
                        count: t.repostCount,
                        label: t.repostedByMe ? 'Undo repost' : 'Repost',
                        onTap: () async => say(await actions.repost(post)),
                      ),
                    ],
                  ),
                ),
                HmIconButton(
                  key: Key('save-${post.id}'),
                  name: HmIconName.save,
                  active: t.savedByMe,
                  label: t.savedByMe ? 'Remove from saved' : 'Save',
                  onTap: () => actions.save(post),
                ),
                HmIconButton(
                  key: Key('share-${post.id}'),
                  name: HmIconName.share,
                  burst: false,
                  onTap: () => showShareSheet(context, _shareObject(t)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _snack(BuildContext context, String msg) => HmToast.of(context).show(msg);

/// Only what the author wrote can be edited: not reposts and not posts the app wrote from a result.
bool _editable(PostView t) =>
    t.kind == 'text' || t.kind == 'doubt' || t.kind == 'question';

Future<String?> _editSheet(BuildContext context, String current) =>
    showHmSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => _EditPostSheet(initial: current),
    );

Future<bool?> _confirmBoost(
  BuildContext context,
  BoostOfferView offer,
) => showDialog<bool>(
  context: context,
  builder: (d) => AlertDialog(
    title: const Text('Boost this post?'),
    content: Text(
      'It is shown to more learners of your exam for ${offer.hours} hours. '
      'This costs ${offer.costSparks} Sparks. Boosting does not change who may see your post or how it is moderated. '
      'You get the Sparks back only if a moderator removes the post.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(d).pop(false),
        child: const Text('Not now'),
      ),
      FilledButton(
        key: const Key('boost-confirm'),
        onPressed: () => Navigator.of(d).pop(true),
        child: Text('Boost for ${offer.costSparks} Sparks'),
      ),
    ],
  ),
);

class _EditPostSheet extends StatefulWidget {
  const _EditPostSheet({required this.initial});

  final String initial;

  @override
  State<_EditPostSheet> createState() => _EditPostSheetState();
}

class _EditPostSheetState extends State<_EditPostSheet> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        HmSpace.lg,
        0,
        HmSpace.lg,
        HmSpace.lg + inset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Edit post',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.sm),
          TextField(
            key: const Key('edit-post-field'),
            controller: _c,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            maxLength: 1500,
            decoration: const InputDecoration(
              helperText: 'People will see that you edited it.',
            ),
          ),
          const SizedBox(height: HmSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: HmSpace.sm),
              FilledButton(
                key: const Key('edit-post-save'),
                onPressed: () => Navigator.of(context).pop(_c.text.trim()),
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

ShareObject _shareObject(PostView t) => ShareObject(
  kind: t.kind == 'doubt' ? 'doubt' : 'post',
  id: t.id,
  title: t.body.isEmpty
      ? '${t.author.name} shared a photo on HeyMey.'
      : '${t.author.name} on HeyMey: "${t.body.length > 200 ? '${t.body.substring(0, 200)}...' : t.body}"',
);

Future<void> _menu(BuildContext context, WidgetRef ref, PostView post) async {
  final actions = ref.read(postActionsProvider);
  // Boost is only offered to the author, and only when the server says it is on.
  final offer = post.isMine
      ? await ref.read(boostOfferProvider.future)
      : BoostOfferView.off;
  if (!context.mounted) return;
  final choice = await showHmSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text('Share'),
            onTap: () => Navigator.of(sheet).pop('share'),
          ),
          ListTile(
            leading: Icon(
              post.target.savedByMe
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
            title: Text(post.target.savedByMe ? 'Remove from saved' : 'Save'),
            onTap: () => Navigator.of(sheet).pop('save'),
          ),
          if (post.isMine && _editable(post.target))
            ListTile(
              key: const Key('post-menu-edit'),
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit post'),
              onTap: () => Navigator.of(sheet).pop('edit'),
            ),
          if (post.isMine && offer.enabled && post.kind != 'repost')
            ListTile(
              key: const Key('post-menu-boost'),
              leading: const Icon(Icons.rocket_launch_outlined),
              title: Text(post.boosted ? 'Boosted right now' : 'Boost post'),
              subtitle: Text(
                post.boosted
                    ? 'Your post is being shown to more learners.'
                    : offer.affordable
                    ? '${offer.costSparks} Sparks for ${offer.hours} hours. You have ${offer.balance}.'
                    : 'Needs ${offer.costSparks} Sparks. You have ${offer.balance}.',
              ),
              enabled: !post.boosted && offer.affordable,
              onTap: () => Navigator.of(sheet).pop('boost'),
            ),
          if (post.isMine)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete post'),
              onTap: () => Navigator.of(sheet).pop('delete'),
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: Text('View ${post.target.author.name}'),
              onTap: () => Navigator.of(sheet).pop('profile'),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Report post'),
              onTap: () => Navigator.of(sheet).pop('report'),
            ),
          ],
        ],
      ),
    ),
  );
  if (!context.mounted || choice == null) return;
  switch (choice) {
    case 'share':
      await showShareSheet(context, _shareObject(post.target));
    case 'save':
      await actions.save(post);
    case 'edit':
      final text = await _editSheet(context, post.target.body);
      if (text == null || text == post.target.body.trim()) return;
      final msg = await actions.edit(post.target, text);
      if (context.mounted) _snack(context, msg ?? 'Post updated.');
    case 'boost':
      final ok = await _confirmBoost(context, offer);
      if (ok != true) return;
      final msg = await actions.boost(post.target);
      if (msg != null && context.mounted) _snack(context, msg);
    case 'delete':
      final msg = await actions.delete(post);
      if (msg != null && context.mounted) _snack(context, msg);
    case 'profile':
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PublicProfileScreen(userId: post.target.author.id),
        ),
      );
    case 'report':
      final reason = await pickReportReason(context);
      if (reason == null) return;
      final msg = await actions.report('post', post.target.id, reason);
      if (msg != null && context.mounted) _snack(context, msg);
  }
}

/// The report reasons moderation understands.
Future<String?> pickReportReason(BuildContext context) => showHmSheet<String>(
  context: context,
  showDragHandle: true,
  builder: (sheet) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (value, label) in const [
          ('spam', 'Spam or advertising'),
          ('harassment', 'Bullying or harassment'),
          ('hate', 'Hate or abuse'),
          ('cheating', 'Leaked paper or cheating'),
          ('self_harm', 'Someone may be at risk'),
          ('other', 'Something else'),
        ])
          ListTile(
            title: Text(label),
            onTap: () => Navigator.of(sheet).pop(value),
          ),
      ],
    ),
  ),
);

class _Header extends StatelessWidget {
  const _Header({required this.post, required this.onMenu});

  final PostView post;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final track = trackName(post.trackCode);
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PublicProfileScreen(userId: post.author.id),
            ),
          ),
          child: HmAvatar(
            avatarKey: post.author.avatarKey,
            name: post.author.name,
            size: 40,
            ring: false,
          ),
        ),
        const SizedBox(width: HmSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                post.author.name,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [
                  if (track.isNotEmpty) track,
                  ago(post.createdAt, DateTime.now()),
                  if (post.editedAt != null) 'edited',
                  if (post.boosted) 'Boosted',
                ].join(' · '),
                style: text.bodySmall?.copyWith(color: p.textMuted),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'More',
          icon: const Icon(Icons.more_horiz_rounded),
          onPressed: onMenu,
        ),
      ],
    );
  }
}
