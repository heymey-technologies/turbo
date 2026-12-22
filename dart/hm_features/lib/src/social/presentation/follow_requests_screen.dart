import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../feed/domain/feed_models.dart' show trackName;
import '../../feed/presentation/feed_screens.dart' show PublicProfileScreen;
import '../application/direct_providers.dart';
import '../domain/social_models.dart';

/// Follow requests (private account): who asked, with Accept and Reject. Opening a name shows their profile first.
class FollowRequestsScreen extends ConsumerWidget {
  const FollowRequestsScreen({super.key});

  static Future<void> answer(
    BuildContext context,
    WidgetRef ref,
    FollowRowView row, {
    required bool accept,
  }) async {
    final toast = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .answerFollowRequest(row.person.id, accept: accept);
      ref
        ..invalidate(followRequestsProvider)
        ..invalidate(followRequestCountProvider);
      toast.success(
        accept
            ? '${row.person.name} now follows you.'
            : 'Request from ${row.person.name} removed.',
      );
    } on Object catch (e) {
      // A request that was already withdrawn is simply gone from the list.
      if (e is HmApiException && e.code == 'NOT_FOUND') {
        ref
          ..invalidate(followRequestsProvider)
          ..invalidate(followRequestCountProvider);
        toast.show('That request is no longer there.', kind: HmToastKind.info);
      } else {
        toast.show(messageOf(e), kind: HmToastKind.error);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(followRequestsProvider);
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return HmScreen(
      title: 'Follow requests',
      onRefresh: () async {
        ref.invalidate(followRequestsProvider);
        await ref.read(followRequestsProvider.future);
      },
      body: list.when(
        loading: () => const HmSkeletonList(label: 'Loading requests'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(followRequestsProvider),
        ),
        data: (rows) => rows.isEmpty
            ? const HmEmptyView(
                art: HmArtName.mascotWave,
                title: 'No requests right now',
                message:
                    'When someone asks to follow your private account, you can accept or reject them here.',
              )
            : ListView.separated(
                key: const Key('follow-requests-list'),
                padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
                itemCount: rows.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 76),
                itemBuilder: (context, i) {
                  final row = rows[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HmSpace.lg,
                      vertical: HmSpace.sm,
                    ),
                    child: Row(
                      children: [
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  PublicProfileScreen(userId: row.person.id),
                            ),
                          ),
                          child: HmAvatar(
                            avatarKey: row.person.avatarKey,
                            name: row.person.name,
                            size: 48,
                            ring: false,
                          ),
                        ),
                        const SizedBox(width: HmSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.person.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (row.trackCode != null)
                                Text(
                                  trackName(row.trackCode),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall?.copyWith(
                                    color: p.textMuted,
                                  ),
                                ),
                              const SizedBox(height: HmSpace.sm),
                              Wrap(
                                spacing: HmSpace.sm,
                                runSpacing: HmSpace.xs,
                                children: [
                                  FilledButton(
                                    key: Key('accept-${row.person.id}'),
                                    onPressed: () =>
                                        answer(context, ref, row, accept: true),
                                    child: const Text('Accept'),
                                  ),
                                  OutlinedButton(
                                    key: Key('reject-${row.person.id}'),
                                    onPressed: () => answer(
                                      context,
                                      ref,
                                      row,
                                      accept: false,
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
