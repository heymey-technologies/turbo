import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/ports.dart' show messageOf;

import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../feed/application/feed_controller.dart' show publicProfileProvider;
import '../domain/social_models.dart';
import 'follow_list_screen.dart';

/// Followers and following counts, each a button that opens its list (r22). Counts are the server's real numbers.
class FollowCounts extends StatelessWidget {
  const FollowCounts({
    super.key,
    required this.followers,
    required this.following,
    required this.onOpenFollowers,
    required this.onOpenFollowing,
    this.compact = false,
  });

  /// Left-aligned and tighter, to sit under a name next to the level.
  final bool compact;

  final int followers;
  final int following;
  final VoidCallback onOpenFollowers;
  final VoidCallback onOpenFollowing;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: compact
        ? MainAxisAlignment.start
        : MainAxisAlignment.center,
    children: [
      _CountButton(
        key: const Key('count-followers'),
        compact: compact,
        value: followers,
        label: 'Followers',
        semantics: '$followers ${followers == 1 ? 'follower' : 'followers'}',
        onTap: onOpenFollowers,
      ),
      _CountButton(
        key: const Key('count-following'),
        compact: compact,
        value: following,
        label: 'Following',
        semantics: 'Following $following',
        onTap: onOpenFollowing,
      ),
    ],
  );
}

class _CountButton extends StatelessWidget {
  const _CountButton({
    super.key,
    required this.value,
    required this.label,
    required this.semantics,
    required this.onTap,
    this.compact = false,
  });

  final bool compact;
  final int value;
  final String label;
  final String semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$semantics. Opens the list.',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: compact ? 0 : 96,
            minHeight: 48,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? HmSpace.sm : HmSpace.lg,
              vertical: HmSpace.xs,
            ),
            child: compact
                ? Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$value ',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        TextSpan(text: label.toLowerCase()),
                      ],
                    ),
                    style: text.bodyMedium,
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$value',
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(label, style: text.bodySmall),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Opens one list from anywhere.
void openFollowList(
  BuildContext context, {
  required String userId,
  required FollowKind kind,
  String? ownerName,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) =>
        FollowListScreen(userId: userId, kind: kind, ownerName: ownerName),
  ),
);

/// My own counts, for the Profile. Loads from my public profile; if that fails it says so and offers a retry instead of
/// showing zeros.
class MyFollowCounts extends ConsumerWidget {
  const MyFollowCounts({super.key, required this.userId, this.compact = false});

  final String userId;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(publicProfileProvider(userId));
    return switch (profile) {
      AsyncData(:final value) => FollowCounts(
        compact: compact,
        followers: value.followers,
        following: value.following,
        onOpenFollowers: () =>
            openFollowList(context, userId: userId, kind: FollowKind.followers),
        onOpenFollowing: () =>
            openFollowList(context, userId: userId, kind: FollowKind.following),
      ),
      AsyncError(:final error) => Center(
        child: TextButton.icon(
          key: const Key('count-retry'),
          onPressed: () => ref.invalidate(publicProfileProvider(userId)),
          icon: const Icon(Icons.refresh_rounded),
          label: Text('${messageOf(error)} Tap to retry'),
        ),
      ),
      _ => const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox(width: 20, height: 20, child: HmSpinner(size: 20)),
        ),
      ),
    };
  }
}
