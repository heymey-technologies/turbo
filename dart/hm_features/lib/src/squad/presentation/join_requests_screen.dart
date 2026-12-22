// Join requests (squads): the captain and admins see who asked to join a private group and accept or reject each
// person. Display names only. The person is told the answer in their Alerts.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';

/// People waiting to join one squad.
final squadJoinRequestsProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>(
      (ref, squadId) => ref.watch(hmApiProvider).squadJoinRequests(squadId),
    );

class SquadJoinRequestsScreen extends ConsumerStatefulWidget {
  const SquadJoinRequestsScreen({super.key, required this.squadId});

  final String squadId;

  @override
  ConsumerState<SquadJoinRequestsScreen> createState() =>
      _SquadJoinRequestsScreenState();
}

class _SquadJoinRequestsScreenState
    extends ConsumerState<SquadJoinRequestsScreen> {
  final _busy = <String>{};

  Future<void> _answer(String userId, String name, bool accept) async {
    if (_busy.contains(userId)) return;
    setState(() => _busy.add(userId));
    final toast = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .answerSquadJoinRequest(widget.squadId, userId, accepted: accept);
      ref.invalidate(squadJoinRequestsProvider(widget.squadId));
      toast.success(accept ? '$name joined the group.' : 'Request removed.');
    } on Object catch (e) {
      // A request someone else already answered is simply gone from the list.
      if (e is HmApiException && e.code == 'NOT_FOUND') {
        ref.invalidate(squadJoinRequestsProvider(widget.squadId));
      } else {
        toast.show(messageOf(e), kind: HmToastKind.error);
      }
    } finally {
      if (mounted) setState(() => _busy.remove(userId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(squadJoinRequestsProvider(widget.squadId));
    return Scaffold(
      appBar: AppBar(title: const Text('Join requests')),
      body: requests.when(
        loading: () => const HmSkeletonList(label: 'Loading requests'),
        error: (e, _) => HmFailureView(
          error: e,
          onRetry: () =>
              ref.invalidate(squadJoinRequestsProvider(widget.squadId)),
        ),
        data: (items) => items.isEmpty
            ? const HmEmptyView(
                key: Key('join-requests-empty'),
                title: 'No requests right now',
                message:
                    'When someone asks to join this group, they show up here.',
              )
            : ListView(
                key: const Key('join-requests-list'),
                children: [
                  for (final r in items)
                    _tile(
                      '${r['userId']}',
                      '${r['displayName'] ?? 'A learner'}',
                    ),
                ],
              ),
      ),
    );
  }

  Widget _tile(String userId, String name) {
    final busy = _busy.contains(userId);
    return ListTile(
      key: Key('join-request-$userId'),
      leading: HmAvatar(avatarKey: null, name: name, size: 40, ring: false),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: const Text('Wants to join'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlinedButton(
            key: Key('join-reject-$userId'),
            onPressed: busy ? null : () => _answer(userId, name, false),
            child: const Text('Reject'),
          ),
          const SizedBox(width: HmSpace.sm),
          FilledButton(
            key: Key('join-accept-$userId'),
            onPressed: busy ? null : () => _answer(userId, name, true),
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }
}
