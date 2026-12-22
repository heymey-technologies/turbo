import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/feedback.dart';
import '../../../common/ports.dart';
import '../../../feed/application/post_images.dart';
import '../../application/chat_models.dart';
import '../../application/squad_chat_controller.dart';
import '../rooms_screens.dart';
import '../squads_screens.dart';
import 'chat_actions.dart';
import 'chat_extras_screens.dart';
import 'chat_timeline.dart';
import 'chat_widgets.dart';
import 'message_bubble.dart';
import 'squad_icons.dart';
import 'squad_info_screen.dart';

/// One squad chat, WhatsApp style: ticks, long-press reactions and selection bar, replies, pins, photos, info.
class SquadChatScreen extends ConsumerStatefulWidget {
  const SquadChatScreen({
    super.key,
    required this.id,
    required this.onLeft,
    this.onOpenRankings,
    this.pollEvery = const Duration(seconds: 5),
  });

  final String id;
  final VoidCallback onLeft;
  final ValueChanged<String>? onOpenRankings;
  final Duration pollEvery;

  @override
  ConsumerState<SquadChatScreen> createState() => _SquadChatScreenState();
}

class _SquadChatScreenState extends ConsumerState<SquadChatScreen>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _keys = <String, GlobalKey>{};
  SquadChatController? _c;
  String? _myId;
  bool _emojiOpen = false;
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(() {
      if (_focus.hasFocus && _emojiOpen) setState(() => _emojiOpen = false);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c?.dispose();
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _c?.resume();
      unawaited(_c?.poll());
    } else if (state == AppLifecycleState.paused) {
      _c?.pause();
    }
  }

  SquadChatController _controller(String myId) {
    if (_c != null && _myId == myId) return _c!;
    _c?.dispose();
    _myId = myId;
    final c = SquadChatController(
      api: ref.read(hmApiProvider),
      squadId: widget.id,
      myUserId: myId,
      pollEvery: widget.pollEvery,
    )..addListener(_onChange);
    _c = c;
    c.start();
    return c;
  }

  void _onChange() {
    final c = _c;
    if (c == null || !mounted) return;
    final count = c.messages.length;
    if (count > _lastCount) {
      final atBottom =
          !_scroll.hasClients ||
          _scroll.position.maxScrollExtent - _scroll.offset < 160 ||
          (c.messages.isNotEmpty && c.messages.last.mine);
      if (_lastCount == 0 || atBottom) _toBottom(animate: _lastCount != 0);
    }
    _lastCount = count;
  }

  void _toBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(
          end,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(end);
      }
    });
  }

  void _jumpTo(String id) {
    final ctx = _keys[id]?.currentContext;
    if (ctx == null) {
      HmToast.of(context).show(
        'That message is further up. Scroll up and tap "Earlier messages" first.',
        kind: HmToastKind.info,
      );
      return;
    }
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 250),
      alignment: 0.3,
    );
  }

  // ---------------------------------------------------------------- actions

  void _send(SquadChatController c) {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    final toast = HmToast.of(context);
    unawaited(
      c.sendText(
        text,
        onFailed: (e, body) {
          if (_input.text.isEmpty) _input.text = body;
          toast.failure(e);
        },
      ),
    );
  }

  Future<void> _attach(SquadChatController c, {bool camera = false}) =>
      sendPhotoFlow(context, ref, c, camera: camera);

  Future<void> _showAttachSheet(SquadChatController c) async {
    final choice = await chooseAttachment(context, ref);
    if (choice == null || !mounted) return;
    await _attach(c, camera: choice == AttachChoice.camera);
  }

  Future<void> _reactMore(SquadChatController c, ChatMsg m) async {
    final e = await pickMoreEmoji(context);
    if (e == null || !mounted) return;
    await _react(c, m.id, e);
  }

  Future<void> _react(SquadChatController c, String id, String emoji) async {
    final toast = HmToast.of(context);
    try {
      await c.react(id, emoji);
    } on Object catch (e) {
      toast.failure(e);
    }
  }

  Future<void> _star(SquadChatController c, List<ChatMsg> sel) async {
    final toast = HmToast.of(context);
    try {
      await c.star(sel.where((m) => m.actionable).toList());
    } on Object catch (e) {
      toast.failure(e);
    }
  }

  Future<void> _delete(
    SquadChatController c,
    List<ChatMsg> sel,
    bool isAdmin,
  ) async {
    final canEveryone =
        sel.every((m) => !m.isSystem && !m.deleted) &&
        (isAdmin || sel.every((m) => m.mine));
    final scope = await chooseDeleteScope(
      context,
      count: sel.length,
      canEveryone: canEveryone,
      everyoneHint: isAdmin
          ? 'Everyone in the squad sees "This message was deleted".'
          : 'You can do this for 48 hours after sending.',
      meHint: 'Others in the squad still see it.',
    );
    if (scope == null || !mounted) return;
    final toast = HmToast.of(context);
    try {
      await c.delete(sel, scope);
    } on Object catch (e) {
      toast.failure(e);
    }
  }

  void _copy(List<ChatMsg> sel) {
    copyMessagesToClipboard(context, sel);
    _c?.clearSelection();
  }

  Future<void> _forward(SquadChatController c, List<ChatMsg> sel) async {
    final ids = [
      for (final m in sel)
        if (m.actionable && m.kind != 'image') m.id,
    ];
    if (ids.isEmpty) {
      HmToast.of(context).show(
        'Photos and system lines cannot be forwarded.',
        kind: HmToastKind.info,
      );
      return;
    }
    c.clearSelection();
    await showForwardSheet(context, ref, messageIds: ids);
  }

  Future<void> _report(ChatMsg m) async {
    final reason = await askReportReason(context);
    _c?.clearSelection();
    if (reason == null || !mounted) return;
    final toast = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).reportSquadMessage(m.id, reason);
      toast.success('Thanks. A moderator will look at it.');
    } on Object catch (e) {
      toast.failure(e);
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

  Future<void> _menu(
    SquadChatController c,
    String v,
    ChatMsg? one,
    bool isAdmin,
  ) async {
    if (one == null) return;
    switch (v) {
      case 'pin':
        final toast = HmToast.of(context);
        try {
          await c.pin(c.pinned?.id == one.id ? null : one.id);
        } on Object catch (e) {
          toast.failure(e);
        }
      case 'report':
        await _report(one);
      case 'info':
        c.clearSelection();
        await Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => MessageInfoScreen(message: one)),
        );
    }
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(squadDetailProvider(widget.id));
    return detail.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Squad')),
        body: const HmLoadingView(),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Squad')),
        body: HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(squadDetailProvider(widget.id)),
        ),
      ),
      data: (d) {
        final members = [
          for (final m in (d['members'] as List? ?? const []))
            if (m is Map) m.cast<String, dynamic>(),
        ];
        final me = members.where((m) => m['isMe'] == true).firstOrNull;
        final c = _controller('${me?['userId'] ?? ''}');
        return ListenableBuilder(
          listenable: c,
          builder: (context, _) => _scaffold(context, c, d, members),
        );
      },
    );
  }

  Widget _scaffold(
    BuildContext context,
    SquadChatController c,
    Map<String, dynamic> d,
    List<Map<String, dynamic>> members,
  ) {
    final squad = (d['squad'] as Map).cast<String, dynamic>();
    final isAdmin = d['isAdmin'] == true;
    final sel = c.selectedMessages;
    final one = sel.length == 1 ? sel.first : null;
    final active = members
        .where((m) => m['online'] == true && m['isMe'] != true)
        .length;
    final subtitle = [
      '${squad['memberCount']} members',
      if (active > 0) '$active active',
    ].join(' · ');
    final canUseCamera = ref.read(photoPickerProvider).canUseCamera;

    final appBar = c.selecting
        ? ChatSelectionBar(
            count: sel.length,
            onClose: c.clearSelection,
            canReply: one != null && one.actionable,
            onReply: () => c.setReply(one),
            onForward: () => _forward(c, sel),
            starred: sel.isNotEmpty && sel.every((m) => m.starred),
            onStar: () => _star(c, sel),
            onDelete: () => _delete(c, sel, isAdmin),
            onCopy: () => _copy(sel),
            menu: [
              if (one != null && one.actionable && isAdmin)
                PopupMenuItem(
                  value: 'pin',
                  child: Text(c.pinned?.id == one.id ? 'Unpin' : 'Pin'),
                ),
              if (one != null && one.actionable && !one.mine)
                const PopupMenuItem(value: 'report', child: Text('Report')),
              if (one != null && one.actionable && one.mine)
                const PopupMenuItem(value: 'info', child: Text('Message info')),
            ],
            onMenu: (v) => _menu(c, v, one, isAdmin),
          )
        : AppBar(
            titleSpacing: 0,
            title: InkWell(
              key: const Key('squad-title'),
              onTap: () => _openInfo(squad['id'] as String),
              child: Row(
                children: [
                  SquadIconAvatar(
                    iconKey: '${squad['iconKey'] ?? 'lamp'}',
                    size: 36,
                  ),
                  const SizedBox(width: HmSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${squad['name']}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: active > 0
                                    ? context.hm.success
                                    : context.hm.textMuted,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                key: const Key('squad-rooms'),
                tooltip: 'Study rooms',
                icon: const Icon(Icons.videocam_outlined),
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => RoomsScreen(
                      squadId: widget.id,
                      squadName: '${squad['name']}',
                    ),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                key: const Key('chat-menu'),
                tooltip: 'More',
                onSelected: (v) async {
                  if (v == 'info') _openInfo(widget.id);
                  if (v == 'starred') {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const StarredMessagesScreen(),
                      ),
                    );
                  }
                  if (v == 'mute') {
                    final toast = HmToast.of(context);
                    try {
                      await ref
                          .read(hmApiProvider)
                          .muteSquad(widget.id, d['muted'] != true);
                      ref.invalidate(squadDetailProvider(widget.id));
                    } on Object catch (e) {
                      toast.failure(e);
                    }
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'info', child: Text('Squad info')),
                  const PopupMenuItem(
                    value: 'starred',
                    child: Text('Starred messages'),
                  ),
                  PopupMenuItem(
                    value: 'mute',
                    child: Text(d['muted'] == true ? 'Unmute' : 'Mute'),
                  ),
                ],
              ),
            ],
          );

    return PopScope(
      canPop: !c.selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) c.clearSelection();
      },
      child: Scaffold(
        appBar: appBar,
        body: HmContentColumn(
          child: Column(
            children: [
              if (c.offline) const ChatOfflineBanner(),
              if (c.pinned != null && !c.selecting)
                ChatPinnedBanner(
                  message: c.pinned!,
                  onTap: () => _jumpTo(c.pinned!.id),
                ),
              Expanded(child: _list(context, c, one)),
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
                onSend: () => _send(c),
                onAttach: () => _showAttachSheet(c),
                onCamera: () => _attach(c, camera: true),
                busy: c.sending,
                canUseCamera: canUseCamera,
                replyTo: c.replyTo,
                onCancelReply: () => c.setReply(null),
              ),
              if (_emojiOpen)
                Container(
                  color: context.hm.surface,
                  child: EmojiGrid(
                    height: 240,
                    onPick: (e) => insertEmoji(_input, e),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openInfo(String squadId) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => SquadInfoScreen(
            id: squadId,
            onLeft: widget.onLeft,
            onOpenRankings: widget.onOpenRankings,
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, SquadChatController c, ChatMsg? one) {
    if (c.loading) return const HmLoadingView();
    if (c.error != null && c.messages.isEmpty) {
      return HmErrorView(message: messageOf(c.error!), onRetry: c.load);
    }
    if (c.messages.isEmpty) {
      return const HmEmptyView(
        title: 'Say hello',
        message:
            'Be kind and keep it about studying. No phone numbers or links.',
      );
    }
    final now = DateTime.now();
    final items = <Widget>[];
    if (c.hasOlder) {
      items.add(
        Padding(
          padding: const EdgeInsets.all(HmSpace.sm),
          child: Center(
            child: TextButton(
              key: const Key('chat-older'),
              onPressed: c.loadingOlder ? null : c.loadOlder,
              child: Text(c.loadingOlder ? 'Loading' : 'Earlier messages'),
            ),
          ),
        ),
      );
    }
    items.addAll(
      chatTimelineItems(
        messages: c.messages,
        now: now,
        keyOf: (id) => _keys.putIfAbsent(id, GlobalKey.new),
        bubble: (m, first) => ChatBubble(
          message: m,
          firstInRun: first,
          avatar: (x) => HmAvatar(
            avatarKey: null,
            name: x.displayName,
            size: 28,
            ring: false,
          ),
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
          onReactionTap: (e) => _react(c, m.id, e),
          onSwipeReply: () => c.setReply(m),
        ),
      ),
    );
    final showBar = one != null && one.actionable;
    return Stack(
      children: [
        ListView(
          key: const Key('chat-list'),
          controller: _scroll,
          padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
          children: items,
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
                  onPick: (e) => _react(c, one.id, e),
                  onMore: () => _reactMore(c, one),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
