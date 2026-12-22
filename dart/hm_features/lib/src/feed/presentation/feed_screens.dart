import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../../engage/presentation/next_step_panel.dart';
import '../application/feed_controller.dart';
import '../domain/feed_models.dart';
import '../../social/domain/social_models.dart' show FollowKind;
import '../../social/application/direct_providers.dart'
    show suggestedPeopleProvider;
import '../../social/presentation/follow_counts.dart';
import '../../profile/presentation/name_screen.dart' show NameScreen;
import '../../social/application/follow_state_provider.dart';
import '../../social/presentation/follow_state_button.dart';
import '../../social/presentation/new_message_screen.dart' show startDirectChat;
import 'comment_thread.dart';
import '../application/comment_thread_controller.dart';
import 'post_card.dart';
import 'profile_parts.dart';

/// The endless list for one tab, as slivers so it scrolls together with the Today header.
class FeedSliver extends ConsumerWidget {
  const FeedSliver({super.key, required this.tab, this.onWrite});

  final FeedTab tab;
  final VoidCallback? onWrite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(feedControllerProvider(tab));
    final ctrl = ref.read(feedControllerProvider(tab).notifier);
    if (s.items.isEmpty) {
      if (s.loading) {
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(HmSpace.xl),
            child: Center(child: HmSpinner()),
          ),
        );
      }
      if (s.error != null) {
        return SliverToBoxAdapter(
          child: HmErrorView(
            message: messageOf(s.error!),
            onRetry: ctrl.refresh,
          ),
        );
      }
      return SliverToBoxAdapter(
        child: HmEmptyView(
          art: null,
          title: tab == FeedTab.mates
              ? 'Your mates are quiet'
              : 'Be the first to post',
          message: tab == FeedTab.mates
              ? 'Follow learners preparing for your exam, and their posts show here.'
              : 'Share a doubt, a tip or what you studied today.',
          actionLabel: onWrite == null ? null : 'Write a post',
          onAction: onWrite,
        ),
      );
    }
    return SliverList.builder(
      itemCount: s.items.length + 1,
      itemBuilder: (context, i) {
        if (i == s.items.length) {
          if (!s.done) {
            // Reaching the end asks for the next page.
            Future.microtask(ctrl.loadMore);
            return const Padding(
              padding: EdgeInsets.all(HmSpace.lg),
              child: Center(child: HmSpinner()),
            );
          }
          return const EndOfListNext(
            line: "You're all caught up. Here is your next study step.",
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            HmSpace.lg,
            0,
            HmSpace.lg,
            HmSpace.md,
          ),
          child: PostCard(post: s.items[i]),
        );
      },
    );
  }
}

/// One post with its comments as a thread. [focusCommentId] (from an activity row) opens the thread holding that
/// comment and scrolls to it.
class PostScreen extends ConsumerStatefulWidget {
  const PostScreen({super.key, required this.postId, this.focusCommentId});

  final String postId;
  final String? focusCommentId;

  @override
  ConsumerState<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends ConsumerState<PostScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _keys = <String, GlobalKey>{};
  bool _sending = false;
  bool _revealed = false;
  Timer? _highlightTimer;
  CommentView? _replyTo;
  String? _prefill;
  String? _highlight;

  @override
  void initState() {
    super.initState();
    if (widget.focusCommentId != null) {
      ref.listenManual(commentThreadProvider(widget.postId), (_, next) {
        if (next.hasValue && !_revealed) {
          _revealed = true;
          _reveal(widget.focusCommentId!);
        }
      }, fireImmediately: true);
    }
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String id) => _keys.putIfAbsent(id, GlobalKey.new);

  Future<void> _reveal(String id) async {
    final found = await ref
        .read(commentThreadProvider(widget.postId).notifier)
        .reveal(id);
    if (!mounted) return;
    if (!found) {
      HmToast.of(context).show('That comment is no longer there.');
      return;
    }
    setState(() => _highlight = id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _keys[id]?.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.3,
          duration: HmModes.reduceMotion(ctx)
              ? Duration.zero
              : const Duration(milliseconds: 250),
        );
      }
    });
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _highlight = null);
    });
  }

  /// Reply under a comment: fills "@name " and moves to the input. A reply to a reply names that person.
  void _startReply(CommentView target) {
    final prefill = '@${CommentView.handleOf(target.author.name)} ';
    setState(() {
      _replyTo = target;
      _prefill = prefill;
      _input.value = TextEditingValue(
        text: prefill,
        selection: TextSelection.collapsed(offset: prefill.length),
      );
    });
    _focus.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      if (_input.text == _prefill) _input.clear();
      _replyTo = null;
      _prefill = null;
    });
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    final prefill = _prefill?.trim();
    if (body.isEmpty || body == prefill) {
      HmToast.of(context).show(
        _replyTo == null ? 'Write a comment first.' : 'Write your reply first.',
      );
      return;
    }
    final toast = HmToast.of(context);
    setState(() => _sending = true);
    try {
      await ref
          .read(commentThreadProvider(widget.postId).notifier)
          .send(body, replyTo: _replyTo);
      if (!mounted) return;
      _input.clear();
      _replyTo = null;
      _prefill = null;
      ref.invalidate(postProvider(widget.postId));
    } on Object catch (e) {
      toast.failure(e);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final post = ref.watch(postProvider(widget.postId));
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Post',
      body: post.when(
        loading: () => const HmSkeletonList(label: 'Loading post'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(postProvider(widget.postId)),
        ),
        data: (p) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(HmSpace.lg),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  PostCard(post: p, openable: false),
                  const SizedBox(height: HmSpace.lg),
                  Text('Comments', style: text.titleMedium),
                  const SizedBox(height: HmSpace.sm),
                  CommentsSection(
                    postId: p.id,
                    isDoubt: p.kind == 'doubt',
                    onReply: _startReply,
                    keyFor: _keyFor,
                    highlightId: _highlight,
                  ),
                ],
              ),
            ),
            CommentComposer(
              controller: _input,
              focusNode: _focus,
              replyingTo: _replyTo,
              onCancelReply: _cancelReply,
              sending: _sending,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }
}

/// A learner's profile: photo, counts, name, exam and bio, then Follow (or Following, or Requested for a private
/// account) and Message, a row of suggested accounts, and their posts as a grid or a list. A private account you do
/// not follow shows counts only.
class PublicProfileScreen extends ConsumerStatefulWidget {
  const PublicProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<PublicProfileScreen> createState() =>
      _PublicProfileScreenState();
}

class _PublicProfileScreenState extends ConsumerState<PublicProfileScreen> {
  var _grid = true;

  /// 0 = posts, 1 = reposts (a profile lists both in recentPosts; reposts carry repostOf).
  var _tab = 0;

  /// Suggested accounts stay folded until the learner opens them, like Instagram.
  var _suggestedOpen = false;

  List<PostView> _shown(ProfileView pr) => [
    for (final p in pr.recentPosts)
      if ((p.repostOf != null) == (_tab == 1)) p,
  ];

  void _invalidate() => ref
    ..invalidate(publicProfileProvider(widget.userId))
    ..invalidate(feedControllerProvider(FeedTab.mates));

  Future<void> _toggleFollow(ProfileView pr) async {
    final toast = HmToast.of(context);
    final notifier = ref.read(followStatesProvider.notifier);
    try {
      await notifier.toggle(
        widget.userId,
        notifier.of(widget.userId, pr.followState),
      );
      _invalidate();
    } on Object catch (e) {
      toast.failure(e);
    }
  }

  Future<void> _message(ProfileView pr) async {
    if (!pr.canMessage) {
      HmToast.of(context).show(
        'You can message ${pr.person.name} once you follow each other, or if they allow messages from anyone.',
        kind: HmToastKind.info,
      );
      return;
    }
    await startDirectChat(context, ref, pr.person);
  }

  void _openProfile(String id) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PublicProfileScreen(userId: id)),
  );

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(publicProfileProvider(widget.userId));
    return HmScreen(
      onRefresh: () async {
        ref.invalidate(suggestedPeopleProvider);
        ref.invalidate(publicProfileProvider(widget.userId));
        await ref.read(publicProfileProvider(widget.userId).future);
      },
      body: profile.when(
        loading: () => const HmSkeletonList(label: 'Loading profile'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(publicProfileProvider(widget.userId)),
        ),
        data: _loaded,
      ),
    );
  }

  Widget _loaded(ProfileView pr) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final name = pr.person.name;
    final fs = ref.watch(followStatesProvider)[widget.userId] ?? pr.followState;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          key: const Key('profile-list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            Container(
              key: const Key('profile-cover'),
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(HmRadius.lg),
                gradient: LinearGradient(
                  colors: [
                    p.primary.withValues(alpha: 0.35),
                    context.tint(HmTint.amber).withValues(alpha: 0.5),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 60,
              child: OverflowBox(
                alignment: Alignment.bottomLeft,
                minHeight: 0,
                maxHeight: 88,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: HmSpace.md),
                      child: HmAvatar(
                        avatarKey: pr.person.avatarKey,
                        name: name,
                        size: 88,
                      ),
                    ),
                    const SizedBox(width: HmSpace.md),
                    Expanded(
                      child: ProfileStats(
                        posts: pr.posts,
                        followers: pr.followers,
                        following: pr.following,
                        onOpenFollowers: () => openFollowList(
                          context,
                          userId: widget.userId,
                          kind: FollowKind.followers,
                          ownerName: pr.isMe ? null : name,
                        ),
                        onOpenFollowing: () => openFollowList(
                          context,
                          userId: widget.userId,
                          kind: FollowKind.following,
                          ownerName: pr.isMe ? null : name,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Flexible(
                  child: Text(
                    name,
                    key: const Key('profile-name'),
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (pr.isPrivate)
                  Padding(
                    padding: const EdgeInsets.only(left: HmSpace.xs),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: p.textMuted,
                      semanticLabel: 'Private account',
                    ),
                  ),
              ],
            ),
            if (pr.trackCode != null)
              Text(
                'Preparing for ${trackName(pr.trackCode)}',
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
            if (pr.bio.isNotEmpty) ...[
              const SizedBox(height: HmSpace.xs),
              Text(
                pr.bio,
                key: const Key('profile-bio'),
                style: text.bodyMedium,
              ),
            ],
            if (pr.isMe) ...[
              const SizedBox(height: HmSpace.md),
              HmChunkyButton(
                key: const Key('profile-edit'),
                label: 'Edit profile',
                icon: Icons.edit_outlined,
                expand: true,
                tone: HmButtonTone.secondary,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NameScreen(mandatory: false),
                  ),
                ),
              ),
            ],
            if (!pr.isMe) ...[
              const SizedBox(height: HmSpace.md),
              Row(
                children: [
                  Expanded(
                    child: HmChunkyButton(
                      key: const Key('profile-follow'),
                      label: FollowStateButton.label(fs),
                      icon: switch (fs) {
                        FollowState.following => Icons.check_rounded,
                        FollowState.requested => Icons.hourglass_top_rounded,
                        FollowState.none => Icons.person_add_alt_rounded,
                      },
                      expand: true,
                      tone: fs == FollowState.none
                          ? HmButtonTone.primary
                          : HmButtonTone.secondary,
                      onPressed:
                          ref
                              .read(followStatesProvider.notifier)
                              .isBusy(widget.userId)
                          ? null
                          : () => _toggleFollow(pr),
                    ),
                  ),
                  const SizedBox(width: HmSpace.sm),
                  Expanded(
                    child: HmChunkyButton(
                      key: const Key('profile-message'),
                      label: 'Message',
                      icon: Icons.chat_bubble_outline_rounded,
                      expand: true,
                      tone: HmButtonTone.secondary,
                      onPressed: () => _message(pr),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: HmSpace.sm),
            InkWell(
              key: const Key('suggested-toggle'),
              borderRadius: BorderRadius.circular(HmRadius.md),
              onTap: () => setState(() => _suggestedOpen = !_suggestedOpen),
              child: Semantics(
                button: true,
                expanded: _suggestedOpen,
                label: 'Suggested accounts',
                excludeSemantics: true,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Suggested accounts',
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Icon(
                        _suggestedOpen
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_suggestedOpen)
              SuggestedAccountsRow(
                excludeId: widget.userId,
                onOpenProfile: _openProfile,
              ),
            const SizedBox(height: HmSpace.sm),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Posts',
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                if (!pr.postsHidden && pr.recentPosts.isNotEmpty)
                  SegmentedButton<bool>(
                    key: const Key('profile-layout'),
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.grid_view_rounded),
                        tooltip: 'Grid',
                      ),
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.view_agenda_outlined),
                        tooltip: 'List',
                      ),
                    ],
                    selected: {_grid},
                    onSelectionChanged: (v) => setState(() => _grid = v.first),
                  ),
              ],
            ),
            if (!pr.postsHidden &&
                pr.recentPosts.any((p) => p.repostOf != null))
              SegmentedButton<int>(
                key: const Key('profile-tabs'),
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0, label: Text('Posts')),
                  ButtonSegment(value: 1, label: Text('Reposts')),
                ],
                selected: {_tab},
                onSelectionChanged: (v) => setState(() => _tab = v.first),
              ),
            const SizedBox(height: HmSpace.sm),
            if (pr.postsHidden)
              PrivateAccountNotice(name: name)
            else if (_shown(pr).isEmpty)
              HmEmptyView(
                title: pr.isMe ? 'You have not posted yet' : 'No posts yet',
                message: pr.isMe
                    ? 'Your posts show up here.'
                    : '$name has not posted anything yet.',
              )
            else if (_grid)
              PostsGrid(
                posts: _shown(pr),
                onOpen: (post) => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PostScreen(postId: post.id),
                  ),
                ),
              )
            else
              for (final post in _shown(pr))
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.md),
                  child: PostCard(post: post),
                ),
          ],
        ),
      ),
    );
  }
}

class SavedPostsScreen extends ConsumerWidget {
  const SavedPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedPostsProvider);
    return HmScreen(
      title: 'Saved posts',
      body: saved.when(
        loading: () => const HmSkeletonList(label: 'Loading saved posts'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(savedPostsProvider),
        ),
        data: (list) => list.isEmpty
            ? const HmEmptyView(
                title: 'Nothing saved yet',
                message: 'Tap the bookmark on a post to keep it here.',
              )
            : ListView(
                padding: const EdgeInsets.all(HmSpace.lg),
                children: [
                  for (final p in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: HmSpace.md),
                      child: PostCard(post: p),
                    ),
                ],
              ),
      ),
    );
  }
}
