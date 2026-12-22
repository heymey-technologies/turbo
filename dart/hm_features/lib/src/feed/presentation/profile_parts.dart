import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../social/application/direct_providers.dart';
import '../../social/application/follow_state_provider.dart';
import '../../social/presentation/follow_state_button.dart';
import '../domain/feed_models.dart';
import 'post_media.dart';

/// The numbers under the photo: posts, followers, following. Followers and following open their lists.
class ProfileStats extends StatelessWidget {
  const ProfileStats({
    super.key,
    required this.posts,
    required this.followers,
    required this.following,
    required this.onOpenFollowers,
    required this.onOpenFollowing,
  });

  final int posts;
  final int followers;
  final int following;
  final VoidCallback onOpenFollowers;
  final VoidCallback onOpenFollowing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _Stat(
          key: const Key('count-posts'),
          value: posts,
          label: 'Posts',
          semantics: '$posts ${posts == 1 ? 'post' : 'posts'}',
        ),
      ),
      Expanded(
        child: _Stat(
          key: const Key('count-followers'),
          value: followers,
          label: 'Followers',
          semantics:
              '$followers ${followers == 1 ? 'follower' : 'followers'}. Opens the list.',
          onTap: onOpenFollowers,
        ),
      ),
      Expanded(
        child: _Stat(
          key: const Key('count-following'),
          value: following,
          label: 'Following',
          semantics: 'Following $following. Opens the list.',
          onTap: onOpenFollowing,
        ),
      ),
    ],
  );
}

class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.value,
    required this.label,
    required this.semantics,
    this.onTap,
  });

  final int value;
  final String label;
  final String semantics;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: onTap != null,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A private account the viewer is not following: counts show, posts do not.
class PrivateAccountNotice extends StatelessWidget {
  const PrivateAccountNotice({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HmSpace.xl),
      child: Column(
        children: [
          Icon(Icons.lock_outline_rounded, size: 40, color: p.textMuted),
          const SizedBox(height: HmSpace.sm),
          Text(
            'This account is private',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.xs),
          Text(
            'Follow $name to see their posts. They get to say yes.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
        ],
      ),
    );
  }
}

/// The learner's posts as a grid of squares: the first photo, or the start of the text on a tinted tile.
class PostsGrid extends StatelessWidget {
  const PostsGrid({super.key, required this.posts, required this.onOpen});

  final List<PostView> posts;
  final ValueChanged<PostView> onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 560 ? 4 : 3;
        return GridView.builder(
          key: const Key('profile-posts-grid'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 3,
            crossAxisSpacing: 3,
          ),
          itemCount: posts.length,
          itemBuilder: (context, i) {
            final post = posts[i];
            final photo = post.images.isEmpty ? null : post.images.first;
            return Semantics(
              button: true,
              label: photo != null
                  ? 'Photo post. ${post.body}'
                  : 'Post. ${post.body}',
              excludeSemantics: true,
              child: InkWell(
                key: Key('grid-post-${post.id}'),
                onTap: () => onOpen(post),
                child: photo != null
                    ? NetworkPhoto(url: photo.url, decodeWidth: 400)
                    : Container(
                        color: p.surface2,
                        padding: const EdgeInsets.all(HmSpace.sm),
                        alignment: Alignment.center,
                        child: Text(
                          post.body.isEmpty ? 'Post' : post.body,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: text.bodySmall,
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}

/// "Suggested accounts": real adult accounts, same exam first. Hidden when there is no one real to suggest; a quiet
/// retry when it could not load. Each card follows (or asks) in place and can be dismissed for this visit.
class SuggestedAccountsRow extends ConsumerStatefulWidget {
  const SuggestedAccountsRow({
    super.key,
    required this.excludeId,
    required this.onOpenProfile,
  });

  /// The profile being viewed, never suggested on its own page.
  final String excludeId;
  final ValueChanged<String> onOpenProfile;

  @override
  ConsumerState<SuggestedAccountsRow> createState() =>
      _SuggestedAccountsRowState();
}

class _SuggestedAccountsRowState extends ConsumerState<SuggestedAccountsRow> {
  final _dismissed = <String>{};

  Future<void> _follow(PersonView person) async {
    final current = ref
        .read(followStatesProvider.notifier)
        .of(person.id, person.followState);
    final toast = HmToast.of(context);
    try {
      await ref.read(followStatesProvider.notifier).toggle(person.id, current);
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggested = ref.watch(suggestedPeopleProvider);
    final follows = ref.watch(followStatesProvider);
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return suggested.when(
      loading: () => const SizedBox(
        height: 120,
        child: Center(child: HmSpinner(label: 'Loading suggestions')),
      ),
      error: (e, _) => Row(
        children: [
          Expanded(
            child: Text(
              'Suggestions did not load.',
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
          TextButton(
            key: const Key('suggested-retry'),
            onPressed: () => ref.invalidate(suggestedPeopleProvider),
            child: const Text('Try again'),
          ),
        ],
      ),
      data: (all) {
        final people = [
          for (final x in all)
            if (x.id != widget.excludeId && !_dismissed.contains(x.id)) x,
        ];
        if (people.isEmpty) return const SizedBox.shrink();
        return Column(
          key: const Key('suggested-accounts'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Suggested accounts',
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: HmSpace.sm),
            SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: people.length,
                separatorBuilder: (_, _) => const SizedBox(width: HmSpace.sm),
                itemBuilder: (context, i) {
                  final person = people[i];
                  final state = follows[person.id] ?? person.followState;
                  return Container(
                    key: Key('suggested-${person.id}'),
                    width: 156,
                    padding: const EdgeInsets.all(HmSpace.sm),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(HmRadius.md),
                      border: Border.all(
                        color: p.outline.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: InkResponse(
                            onTap: () =>
                                setState(() => _dismissed.add(person.id)),
                            radius: 16,
                            child: Semantics(
                              button: true,
                              label: 'Hide ${person.name}',
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: p.textMuted,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => widget.onOpenProfile(person.id),
                          child: HmAvatar(
                            avatarKey: person.avatarKey,
                            name: person.name,
                            size: 56,
                            ring: false,
                          ),
                        ),
                        const SizedBox(height: HmSpace.xs),
                        Text(
                          person.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        FollowStateButton(
                          key: Key('suggested-follow-${person.id}'),
                          state: state,
                          name: person.name,
                          busy: ref
                              .read(followStatesProvider.notifier)
                              .isBusy(person.id),
                          onPressed: () => _follow(person),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
