import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/direct_providers.dart';
import 'follow_requests_screen.dart';

/// The top of Activity, like Instagram: the first few follow requests with Accept and Reject, then "See all". Shows
/// nothing while loading, when it fails (the full screen has the retry) or when nobody is waiting.
class FollowRequestsStrip extends ConsumerWidget {
  const FollowRequestsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(followRequestsProvider).value ?? const [];
    if (rows.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final shown = rows.take(3).toList();
    return Padding(
      key: const Key('activity-follow-requests'),
      padding: const EdgeInsets.fromLTRB(HmSpace.lg, HmSpace.md, HmSpace.lg, 0),
      child: HmCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Follow requests',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            for (final row in shown)
              Padding(
                padding: const EdgeInsets.only(top: HmSpace.sm),
                child: Row(
                  children: [
                    HmAvatar(
                      avatarKey: row.person.avatarKey,
                      name: row.person.name,
                      size: 40,
                      ring: false,
                    ),
                    const SizedBox(width: HmSpace.md),
                    Expanded(
                      child: Text(
                        row.person.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      key: Key('strip-reject-${row.person.id}'),
                      tooltip: 'Reject ${row.person.name}',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => FollowRequestsScreen.answer(
                        context,
                        ref,
                        row,
                        accept: false,
                      ),
                    ),
                    FilledButton(
                      key: Key('strip-accept-${row.person.id}'),
                      onPressed: () => FollowRequestsScreen.answer(
                        context,
                        ref,
                        row,
                        accept: true,
                      ),
                      child: const Text('Accept'),
                    ),
                  ],
                ),
              ),
            if (rows.length > shown.length)
              HmGhostButton(
                key: const Key('strip-see-all'),
                label: 'See all ${rows.length} requests',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FollowRequestsScreen(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
