import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../../feed/application/post_images.dart' show photoPickerProvider;
import '../../feed/domain/feed_models.dart' show PersonView;
import '../../feed/presentation/feed_screens.dart' show PublicProfileScreen;
import '../../squad/application/chat_backend.dart';
import '../../squad/application/chat_models.dart';
import '../../squad/application/squad_chat_controller.dart';
import '../../squad/presentation/chat/chat_actions.dart';
import '../../squad/presentation/chat/chat_extras_screens.dart'
    show pickForwardTargets;
import '../../squad/presentation/chat/chat_timeline.dart';
import '../../squad/presentation/chat/chat_widgets.dart';
import '../../squad/presentation/chat/message_bubble.dart';
import '../application/direct_providers.dart';
import '../domain/direct_models.dart';

/// Asks why, then reports one message. Shared by the thread and the chat list.
Future<void> reportDirectMessageFlow(
  BuildContext context,
  WidgetRef ref,
  String messageId,
) async {
  final reason = await askReportReason(context);
  if (reason == null || !context.mounted) return;
  final toast = HmToast.of(context);
  try {
    await ref.read(hmApiProvider).reportDirectMessage(messageId, reason);
    toast.success('Thanks. A moderator will look at it.');
  } on Object catch (e) {
    toast.show(messageOf(e), kind: HmToastKind.error);
  }
}

/// "Active now", "Last seen today at 10:04 am", or nothing when the other person does not share it (or I do not).
String? presenceLine(bool? online, DateTime? lastSeen, DateTime now) {
  if (online == true) return 'Active now';
  if (lastSeen == null) return null;
  final day = messageDay(lastSeen, now);
  final when = day == 'Today' || day == 'Yesterday' ? day.toLowerCase() : day;
  return 'Last seen $when at ${messageClock(lastSeen)}';
}

/// A one-to-one chat, the same as a squad chat in look and features: right and left bubbles, ticks (single sent,
/// double delivered, yellow double seen), long-press reactions and a selection bar (reply, forward, star, delete, copy,
/// pin, report), photos with a clip and a camera, emoji, and last seen and active as both people allow. Messages are
/// encrypted on the server and disappear after the chat's timer. The list refreshes every few seconds (no sockets).
class DirectThreadScreen extends ConsumerStatefulWidget {
  const DirectThreadScreen({
    super.key,
    required this.chatId,
    required this.person,
    this.pollEvery = const Duration(seconds: 6),
  });

  final String chatId;
  final PersonView person;
  final Duration pollEvery;

  @override
  ConsumerState<DirectThreadScreen> createState() => _DirectThreadScreenState();
}

class _DirectThreadScreenState extends ConsumerState<DirectThreadScreen>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _keys = <String, GlobalKey>{};
  late final SquadChatController _c;
  bool _emojiOpen = false;
  int _lastCount = 0;

  bool get _muted => _c.directMuted ?? false;
  int get _disappear => _c.directDisappear ?? 604800;

  HmApi get _api => ref.read(hmApiProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _input.text = ref.read(chatDraftsProvider)[widget.chatId] ?? '';
    _input.addListener(
      () =>
          ref.read(chatDraftsProvider.notifier).set(widget.chatId, _input.text),
    );
    _focus.addListener(() {
      if (_focus.hasFocus && _emojiOpen) setState(() => _emojiOpen = false);
    });
    _c = SquadChatController(
      api: _api,
      backend: DirectChatBackend(_api, widget.chatId, widget.person.name),
      myUserId: 'me',
      pollEvery: widget.pollEvery,
    )..addListener(_onChange);
    _c.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c.dispose();
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _c.resume();
      unawaited(_c.poll());
    } else if (state == AppLifecycleState.paused) {
      _c.pause();
    }
  }

  void _onChange() {
    if (!mounted) return;
    final count = _c.messages.length;
    if (count > _lastCount) {
      final atBottom =
          !_scroll.hasClients ||
          _scroll.position.maxScrollExtent - _scroll.offset < 160 ||
          (_c.messages.isNotEmpty && _c.messages.last.mine);
      if (_lastCount == 0 || atBottom) _toBottom(animate: _lastCount != 0);
    }
    _lastCount = count;
    if (count > 0) unawaited(refreshDirectUnread(ref));
  }

  void _toBottom({bool animate = true}) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (animate) {
        unawaited(
          _scroll.animateTo(
            end,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          ),
        );
      } else {
        _scroll.jumpTo(end);
      }
    });
  }

  void _jumpTo(String id) {
    final ctx = _keys[id]?.currentContext;
    if (ctx == null) {
      HmToast.of(
        context,
      ).show('That message is not on screen any more.', kind: HmToastKind.info);
      return;
    }
    unawaited(
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 250),
        alignment: 0.3,
      ),
    );
  }

  String _reason(Object e) {
    if (e is HmApiException && e.details['reason'] is String) {
      return e.details['reason'] as String;
    }
    return messageOf(e);
  }

  // ---------------------------------------------------------------- actions

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    final toast = HmToast.of(context);
    unawaited(
      _c.sendText(
        text,
        onFailed: (e, body) {
          // The text goes back into the box so nothing typed is lost.
          if (_input.text.isEmpty) _input.text = body;
          toast.show(_reason(e), kind: HmToastKind.error);
        },
      ),
    );
  }

  Future<void> _attach({bool camera = false}) =>
      sendPhotoFlow(context, ref, _c, camera: camera);

  Future<void> _showAttachSheet() async {
    final choice = await chooseAttachment(context, ref);
    if (choice == null || !mounted) return;
    await _attach(camera: choice == AttachChoice.camera);
  }

  Future<void> _react(String id, String emoji) async {
    final toast = HmToast.of(context);
    try {
      await _c.react(id, emoji);
    } on Object catch (e) {
      toast.failure(e);
    }
  }

  Future<void> _reactMore(ChatMsg m) async {
    final e = await pickMoreEmoji(context);
    if (e == null || !mounted) return;
    await _react(m.id, e);
  }

  Future<void> _star(List<ChatMsg> sel) async {
    final toast = HmToast.of(context);
    try {
      await _c.star(sel.where((m) => m.actionable).toList());
    } on Object catch (e) {
      toast.failure(e);
    }
  }

  Future<void> _delete(List<ChatMsg> sel) async {
    final canEveryone = sel.every((m) => m.mine && !m.deleted && !m.pending);
    final scope = await chooseDeleteScope(
      context,
      count: sel.length,
      canEveryone: canEveryone,
      everyoneHint:
          '${widget.person.name} sees "This message was deleted". You can do this for 48 hours after sending.',
      meHint: '${widget.person.name} still sees it.',
    );
    if (scope == null || !mounted) return;
    final toast = HmToast.of(context);
    try {
      await _c.delete(sel, scope);
    } on Object catch (e) {
      toast.failure(e);
    }
  }

  void _copy(List<ChatMsg> sel) {
    copyMessagesToClipboard(context, sel);
    _c.clearSelection();
  }

  Future<void> _forward(List<ChatMsg> sel) async {
    final texts = [
      for (final m in sel)
        if (m.actionable && m.kind == 'text' && (m.body ?? '').isNotEmpty)
          m.body!,
    ];
    if (texts.isEmpty) {
      HmToast.of(context).show(
        'Only text messages can be forwarded. Photos and shared items stay here.',
        kind: HmToastKind.info,
      );
      return;
    }
    _c.clearSelection();
    final picked = await pickForwardTargets(context, ref);
    if (picked == null || picked.isEmpty || !mounted) return;
    final toast = HmToast.of(context);
    var sent = 0;
    try {
      // Each text goes through the same checks as any message the person types, in the place it lands.
      for (final t in picked) {
        for (final body in texts) {
          if (t['targetType'] == 'squad') {
            await _api.postSquadChat('${t['targetId']}', body: body);
          } else {
            await _api.sendDirectMessage(
              '${t['targetId']}',
              body,
              forwarded: true,
            );
          }
          sent++;
        }
      }
      toast.success('Forwarded.');
    } on Object catch (e) {
      toast.show(
        sent == 0
            ? _reason(e)
            : 'Some messages were forwarded, not all. ${_reason(e)}',
        kind: HmToastKind.error,
      );
    }
  }

  Future<void> _report(ChatMsg m) async {
    _c.clearSelection();
    await reportDirectMessageFlow(context, ref, m.id);
  }

  Future<void> _menu(String v, ChatMsg? one) async {
    if (one == null) return;
    switch (v) {
      case 'pin':
        final toast = HmToast.of(context);
        try {
          await _c.pin(_c.pinned?.id == one.id ? null : one.id);
        } on Object catch (e) {
          toast.failure(e);
        }
      case 'report':
        await _report(one);
    }
  }

  void _openImage(ChatMsg m) {
    final url = m.imageUrl;
    if (url == null) return;
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => ChatImageViewer(url: url)),
      ),
    );
  }

  Future<void> _setMuted(bool on) async {
    final toast = HmToast.of(context);
    try {
      await _api.updateDirectChat(widget.chatId, muted: on);
      unawaited(_c.poll());
      ref.invalidate(directInboxProvider);
      toast.success(on ? 'Chat muted.' : 'Chat unmuted.');
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  Future<void> _pickTimer() async {
    final picked = await showHmSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Disappearing messages'),
              subtitle: Text(
                'Applies to new messages. Ones already sent keep their time.',
              ),
            ),
            for (final s in disappearChoices)
              ListTile(
                key: Key('timer-$s'),
                leading: Icon(
                  s == _disappear
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(disappearLabel(s)),
                onTap: () => Navigator.pop(c, s),
              ),
          ],
        ),
      ),
    );
    if (picked == null || picked == _disappear || !mounted) return;
    final toast = HmToast.of(context);
    try {
      await _api.updateDirectChat(widget.chatId, disappearSeconds: picked);
      unawaited(_c.poll());
      toast.success(disappearHint(picked));
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  Future<void> _deleteChat() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this chat?'),
        content: const Text(
          'It is cleared for you only. The other person keeps their copy.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep'),
          ),
          TextButton(
            key: const Key('delete-chat-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final nav = Navigator.of(context);
    final toast = HmToast.of(context);
    try {
      await _api.deleteDirectChat(widget.chatId);
      ref.read(chatDraftsProvider.notifier).clear(widget.chatId);
      unawaited(refreshDirectUnread(ref));
      nav.pop();
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  void _openProfile() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PublicProfileScreen(userId: widget.person.id),
    ),
  );

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) => _scaffold(context),
    );
  }

  PreferredSizeWidget _appBar(BuildContext context, List<ChatMsg> sel) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final one = sel.length == 1 ? sel.first : null;
    if (_c.selecting) {
      return ChatSelectionBar(
        count: sel.length,
        onClose: _c.clearSelection,
        canReply: one != null && one.actionable,
        onReply: () => _c.setReply(one),
        onForward: () => _forward(sel),
        starred: sel.isNotEmpty && sel.every((m) => m.starred),
        onStar: () => _star(sel),
        onDelete: () => _delete(sel),
        onCopy: () => _copy(sel),
        menu: [
          if (one != null && one.actionable)
            PopupMenuItem(
              value: 'pin',
              child: Text(_c.pinned?.id == one.id ? 'Unpin' : 'Pin'),
            ),
          if (one != null && one.actionable && !one.mine)
            const PopupMenuItem(value: 'report', child: Text('Report')),
        ],
        onMenu: (v) => _menu(v, one),
      );
    }
    final line = presenceLine(_c.peerOnline, _c.peerLastSeenAt, DateTime.now());
    return AppBar(
      backgroundColor: p.background,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      title: InkWell(
        key: const Key('thread-title'),
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: _openProfile,
        child: Row(
          children: [
            HmAvatar(
              avatarKey: widget.person.avatarKey,
              name: widget.person.name,
              size: 36,
              ring: false,
            ),
            const SizedBox(width: HmSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (line != null)
                    Row(
                      children: [
                        if (_c.peerOnline == true)
                          Container(
                            key: const Key('active-dot'),
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: HmSpace.xs),
                            decoration: BoxDecoration(
                              color: p.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                        Flexible(
                          child: Text(
                            line,
                            key: const Key('presence-line'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium?.copyWith(
                              color: _c.peerOnline == true
                                  ? p.success
                                  : p.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        PopupMenuButton<String>(
          key: const Key('thread-menu'),
          tooltip: 'More',
          onSelected: (v) {
            switch (v) {
              case 'profile':
                _openProfile();
              case 'mute':
                unawaited(_setMuted(!_muted));
              case 'timer':
                unawaited(_pickTimer());
              case 'delete':
                unawaited(_deleteChat());
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'profile', child: Text('View profile')),
            PopupMenuItem(
              value: 'mute',
              child: Text(_muted ? 'Unmute chat' : 'Mute chat'),
            ),
            const PopupMenuItem(
              value: 'timer',
              child: Text('Disappearing messages'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('Delete chat')),
          ],
        ),
      ],
    );
  }

  Widget _scaffold(BuildContext context) {
    final p = context.hm;
    final sel = _c.selectedMessages;
    final one = sel.length == 1 ? sel.first : null;
    final canUseCamera = ref.read(photoPickerProvider).canUseCamera;
    return PopScope(
      canPop: !_c.selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _c.clearSelection();
      },
      child: Scaffold(
        backgroundColor: p.background,
        appBar: _appBar(context, sel),
        body: SafeArea(
          child: HmContentColumn(
            child: Column(
              children: [
                if (_c.offline) const ChatOfflineBanner(),
                _TimerBanner(seconds: _disappear, onTap: _pickTimer),
                if (_c.pinned != null && !_c.selecting)
                  ChatPinnedBanner(
                    message: _c.pinned!,
                    onTap: () => _jumpTo(_c.pinned!.id),
                  ),
                Expanded(child: _list(context, one)),
                ChatInputBar(
                  controller: _input,
                  focusNode: _focus,
                  emojiOpen: _emojiOpen,
                  onToggleEmoji: () {
                    setState(() => _emojiOpen = !_emojiOpen);
                    if (_emojiOpen) {
                      _focus.unfocus();
                    } else {
                      _focus.requestFocus();
                    }
                  },
                  onSend: _send,
                  onAttach: _showAttachSheet,
                  onCamera: () => _attach(camera: true),
                  busy: _c.sending,
                  canUseCamera: canUseCamera,
                  replyTo: _c.replyTo,
                  onCancelReply: () => _c.setReply(null),
                ),
                if (_emojiOpen)
                  Container(
                    color: p.surface,
                    child: EmojiGrid(
                      height: 240,
                      onPick: (e) => insertEmoji(_input, e),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, ChatMsg? one) {
    final c = _c;
    if (c.loading) return const HmSkeletonList(label: 'Loading messages');
    if (c.error != null && c.messages.isEmpty) {
      return HmErrorView(message: messageOf(c.error!), onRetry: c.load);
    }
    final now = DateTime.now();
    final shown = c.messages;
    if (shown.isEmpty) {
      return HmEmptyView(
        title: 'Say hello',
        message:
            'Be kind and keep it about studying. No phone numbers, links or other apps. '
            '${disappearHint(_disappear)}',
      );
    }
    final showBar = one != null && one.actionable;
    return Stack(
      children: [
        ListView(
          key: const Key('thread-list'),
          controller: _scroll,
          padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
          children: chatTimelineItems(
            messages: shown,
            now: now,
            keyOf: (id) => _keys.putIfAbsent(id, GlobalKey.new),
            bubble: (m, first) => ChatBubble(
              message: m,
              firstInRun: first,
              showSender: false,
              selected: c.selected.contains(m.id),
              selecting: c.selecting,
              onLongPress: () {
                if (!m.pending) c.toggleSelect(m.id);
              },
              onTap: () {
                if (c.selecting) c.toggleSelect(m.id);
              },
              onOpenImage: _openImage,
              onJumpTo: _jumpTo,
              onReactionTap: (e) => _react(m.id, e),
              onSwipeReply: () => c.setReply(m),
            ),
          ),
        ),
        if (showBar)
          Positioned(
            top: HmSpace.sm,
            left: HmSpace.md,
            right: HmSpace.md,
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: QuickReactionBar(
                  mine: one.reactions.where((r) => r.mine).firstOrNull?.emoji,
                  onPick: (e) => _react(one.id, e),
                  onMore: () => _reactMore(one),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TimerBanner extends StatelessWidget {
  const _TimerBanner({required this.seconds, required this.onTap});

  final int seconds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Disappearing messages: ${disappearLabel(seconds)}. Change.',
      child: InkWell(
        key: const Key('thread-timer'),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          color: p.surface2,
          padding: const EdgeInsets.symmetric(
            horizontal: HmSpace.md,
            vertical: HmSpace.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 18, color: p.textMuted),
              const SizedBox(width: HmSpace.sm),
              Expanded(
                child: Text(
                  'Messages are private and encrypted. ${disappearHint(seconds)}',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ),
              Icon(Icons.timer_outlined, size: 18, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
