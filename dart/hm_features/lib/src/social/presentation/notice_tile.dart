import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart' show messageOf;
import '../../feed/application/feed_controller.dart' show publicProfileProvider;
import '../../feed/domain/feed_models.dart' show FollowState, ago;
import '../../feed/presentation/feed_screens.dart'
    show PostScreen, PublicProfileScreen;
import '../application/direct_providers.dart';
import '../application/follow_state_provider.dart';
import '../domain/social_models.dart';
import '../../squad/presentation/join_requests_screen.dart';
import '../../squad/presentation/chat/squad_chat_screen.dart';
import 'follow_state_button.dart';

/// Which block of the activity list a row belongs to.
enum NoticeGroup {
  today('Today'),
  thisWeek('This week'),
  earlier('Earlier');

  const NoticeGroup(this.label);
  final String label;
}

/// Today, then the last seven days, then everything older. Newest first inside each block; empty blocks are left out.
Map<NoticeGroup, List<NoticeView>> groupNotices(
  Iterable<NoticeView> items,
  DateTime now,
) {
  final startOfToday = DateTime(now.year, now.month, now.day);
  final weekAgo = startOfToday.subtract(const Duration(days: 6));
  final out = {for (final g in NoticeGroup.values) g: <NoticeView>[]};
  for (final n in items) {
    final at = n.createdAt.toLocal();
    final g = !at.isBefore(startOfToday)
        ? NoticeGroup.today
        : !at.isBefore(weekAgo)
        ? NoticeGroup.thisWeek
        : NoticeGroup.earlier;
    out[g]!.add(n);
  }
  out.removeWhere((_, v) => v.isEmpty);
  return out;
}

IconData noticeIcon(NoticeView n) => switch (n.kind) {
  'follow_request' => Icons.how_to_reg_outlined,
  'new_follower' || 'follow_accepted' => Icons.person_add_alt_1_rounded,
  'post_reaction' => Icons.favorite_rounded,
  'post_comment' || 'comment_reply' => Icons.mode_comment_outlined,
  'comment_mention' => Icons.alternate_email_rounded,
  'post_repost' => Icons.repeat_rounded,
  'squad_join_request' ||
  'squad_join_accepted' ||
  'squad_join_declined' => Icons.group_add_outlined,
  _ => Icons.emoji_events_outlined,
};

/// New follower, follow request and follow accepted rows are about one person, so they show that person.
bool isPersonNotice(NoticeView n) =>
    n.actorId != null &&
    (n.kind == 'new_follower' ||
        n.kind == 'follow_request' ||
        n.kind == 'follow_accepted' ||
        n.kind == 'squad_join_request');

/// Where a tap on an activity row goes: a post, the requests list, a profile, or nowhere.
void openNoticeTarget(BuildContext context, NoticeView n) {
  final route = n.route;
  if (route != null && route.startsWith('/post/')) {
    final target = Uri.parse(route);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PostScreen(
          postId: target.pathSegments.last,
          focusCommentId: target.queryParameters['comment'],
        ),
      ),
    );
    return;
  }
  if (route != null &&
      route.startsWith('/squad/') &&
      route.endsWith('/requests')) {
    final id = Uri.parse(route).pathSegments[1];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SquadJoinRequestsScreen(squadId: id),
      ),
    );
    return;
  }
  if (n.kind == 'squad_join_declined') return;
  if (n.kind == 'squad_join_accepted') {
    final id = squadIdOfRoute(route);
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (c) =>
            SquadChatScreen(id: id, onLeft: () => Navigator.of(c).pop()),
      ),
    );
    return;
  }
  final actor = n.actorId;
  if (actor == null) return;
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PublicProfileScreen(userId: actor)),
  );
}

/// The squad id in a route such as `/squad/abc` or `/squad/abc/requests`; null for anything else.
String? squadIdOfRoute(String? route) {
  if (route == null || !route.startsWith('/squad/')) return null;
  final segments = Uri.parse(route).pathSegments;
  return segments.length >= 2 && segments[1].isNotEmpty ? segments[1] : null;
}

/// One activity row: icon, the sentence, the time, an unread dot, and when it helps a button right on the row:
/// Accept and Reject for a follow request, Follow back for a new follower.
class NoticeTile extends ConsumerStatefulWidget {
  const NoticeTile({super.key, required this.notice, required this.now});

  final NoticeView notice;
  final DateTime now;

  @override
  ConsumerState<NoticeTile> createState() => _NoticeTileState();
}

class _NoticeTileState extends ConsumerState<NoticeTile> {
  /// Set once the learner answered a request here: `accepted` or `rejected`.
  String? _answered;
  var _busy = false;

  /// Set once a squad request was answered here, so the unread dot goes at once.
  var _markedRead = false;

  Future<void> _answer(bool accept) async {
    final actor = widget.notice.actorId;
    if (actor == null || _busy) return;
    setState(() => _busy = true);
    final toast = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).answerFollowRequest(actor, accept: accept);
      if (mounted) setState(() => _answered = accept ? 'accepted' : 'rejected');
      ref
        ..invalidate(followRequestsProvider)
        ..invalidate(followRequestCountProvider);
    } on Object catch (e) {
      // A request the person already withdrew is simply gone.
      if (e is HmApiException && e.code == 'NOT_FOUND') {
        if (mounted) setState(() => _answered = 'rejected');
      } else {
        toast.show(messageOf(e), kind: HmToastKind.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Accept or Reject a request to join a squad, right on the row. On a failure the buttons stay so the learner can
  /// try again; a request someone else already answered is shown as the answer the learner chose.
  Future<void> _answerSquad(bool accept) async {
    final actor = widget.notice.actorId;
    final squadId = squadIdOfRoute(widget.notice.route);
    if (actor == null || squadId == null || _busy) return;
    setState(() => _busy = true);
    final toast = HmToast.of(context);
    final api = ref.read(hmApiProvider);
    try {
      await api.answerSquadJoinRequest(squadId, actor, accepted: accept);
      if (mounted) {
        setState(() {
          _answered = accept ? 'accepted' : 'rejected';
          _markedRead = true;
        });
      }
      try {
        await api.markNoticesRead();
      } on Object {
        // The dot is already gone here; the next refresh brings the server's count back.
      }
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _followBack(String actor) async {
    final toast = HmToast.of(context);
    final n = ref.read(followStatesProvider.notifier);
    final known =
        ref.read(publicProfileProvider(actor)).value?.followState ??
        FollowState.none;
    try {
      await n.toggle(actor, n.of(actor, known));
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  /// "Follow back", "Requested" or "Following", from the person's real state (the profile) until the learner acts.
  /// While that loads nothing is shown, so an account the learner already follows never flashes "Follow back".
  Widget? _followButton(String actor, String name, Key key) {
    final mine = ref.watch(followStatesProvider)[actor];
    final profile = ref.watch(publicProfileProvider(actor));
    final state =
        mine ??
        (profile.hasError ? FollowState.none : profile.value?.followState);
    if (state == null) return null;
    return FollowStateButton(
      key: key,
      state: state,
      name: name,
      busy: ref.read(followStatesProvider.notifier).isBusy(actor),
      text: state == FollowState.none ? 'Follow back' : null,
      onPressed: () => _followBack(actor),
    );
  }

  Widget? _action(BuildContext context) {
    final n = widget.notice;
    final actor = n.actorId;
    if (actor == null) return null;
    if (n.kind == 'follow_request') {
      final done = _answered;
      if (done != null) {
        final label = Text(
          done == 'accepted' ? 'Accepted' : 'Removed',
          key: Key('notice-answered-${n.id}'),
          style: Theme.of(context).textTheme.labelLarge,
        );
        // Like Instagram: once you accept, you can follow them back right here.
        final back = done == 'accepted'
            ? _followButton(actor, n.title, Key('notice-follow-${n.id}'))
            : null;
        return back == null
            ? label
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  label,
                  const SizedBox(width: HmSpace.md),
                  back,
                ],
              );
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            key: Key('notice-accept-${n.id}'),
            onPressed: _busy ? null : () => _answer(true),
            child: const Text('Accept'),
          ),
          const SizedBox(width: HmSpace.sm),
          OutlinedButton(
            key: Key('notice-reject-${n.id}'),
            onPressed: _busy ? null : () => _answer(false),
            child: const Text('Reject'),
          ),
        ],
      );
    }
    if (n.kind == 'squad_join_request' && squadIdOfRoute(n.route) != null) {
      final done = _answered;
      if (done != null) {
        return Text(
          done == 'accepted' ? 'Accepted' : 'Rejected',
          key: Key('notice-answered-${n.id}'),
          style: Theme.of(context).textTheme.labelLarge,
        );
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            key: Key('notice-accept-${n.id}'),
            onPressed: _busy ? null : () => _answerSquad(true),
            child: const Text('Accept'),
          ),
          const SizedBox(width: HmSpace.sm),
          OutlinedButton(
            key: Key('notice-reject-${n.id}'),
            onPressed: _busy ? null : () => _answerSquad(false),
            child: const Text('Reject'),
          ),
        ],
      );
    }
    if (n.kind == 'new_follower') {
      return _followButton(actor, n.title, Key('notice-follow-${n.id}'));
    }
    return null;
  }

  /// Follow notices show the person; everything else keeps its kind icon.
  Widget _leading(NoticeView n, HmPalette p) {
    if (isPersonNotice(n)) {
      return HmAvatar(
        key: Key('notice-avatar-${n.id}'),
        avatarKey: n.actorAvatarKey,
        name: n.title,
        size: 40,
        ring: false,
      );
    }
    return CircleAvatar(
      backgroundColor: p.surface3,
      child: Icon(noticeIcon(n), color: p.primaryText),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.notice;
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final action = _action(context);
    final read = n.read || _markedRead;
    final open =
        n.kind == 'squad_join_declined' ||
            (n.actorId == null && n.route == null)
        ? null
        : () => openNoticeTarget(context, n);
    return Semantics(
      container: true,
      label: '${n.body}${read ? '' : ' New.'}',
      child: Material(
        color: read ? Colors.transparent : p.primary.withValues(alpha: 0.08),
        child: InkWell(
          key: Key('notice-${n.id}'),
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HmSpace.lg,
              vertical: HmSpace.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _leading(n, p),
                const SizedBox(width: HmSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.body,
                        style: text.bodyLarge?.copyWith(
                          fontWeight: read ? FontWeight.w500 : FontWeight.w800,
                        ),
                      ),
                      Text(
                        ago(n.createdAt, widget.now),
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                      if (action != null)
                        Padding(
                          padding: const EdgeInsets.only(top: HmSpace.sm),
                          child: action,
                        ),
                    ],
                  ),
                ),
                if (!read)
                  Container(
                    key: Key('notice-dot-${n.id}'),
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(
                      left: HmSpace.sm,
                      top: HmSpace.sm,
                    ),
                    decoration: BoxDecoration(
                      color: p.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
