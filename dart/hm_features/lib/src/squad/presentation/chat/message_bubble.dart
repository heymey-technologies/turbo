import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/chat_models.dart';
import '../../application/share_opener.dart';

String messageClock(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.hour < 12 ? 'am' : 'pm'}';
}

String messageDay(DateTime t, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${t.day} ${months[t.month - 1]} ${t.year}';
}

/// One tick sent, two delivered, two yellow ticks when the server says everyone has seen it.
class ChatTicks extends StatelessWidget {
  const ChatTicks({
    super.key,
    required this.tick,
    required this.pending,
    this.mutedColor,
  });

  final ChatTick? tick;
  final bool pending;

  /// The grey of the sent and delivered ticks; defaults to the muted text colour. Seen is always gold.
  final Color? mutedColor;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final grey = mutedColor ?? p.textMuted;
    if (pending) {
      return Icon(
        Icons.schedule_rounded,
        size: 14,
        color: grey,
        semanticLabel: 'Sending',
      );
    }
    return switch (tick) {
      ChatTick.sent => Icon(
        Icons.done_rounded,
        size: 16,
        color: grey,
        semanticLabel: 'Sent',
      ),
      ChatTick.delivered => Icon(
        Icons.done_all_rounded,
        size: 16,
        color: grey,
        semanticLabel: 'Delivered',
      ),
      ChatTick.seen => Icon(
        Icons.done_all_rounded,
        size: 16,
        color: p.gold,
        semanticLabel: 'Seen',
      ),
      null => const SizedBox.shrink(),
    };
  }
}

/// A line in the middle of the chat: a day, or "Asha added Ravi".
class ChatSystemLine extends StatelessWidget {
  const ChatSystemLine({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: HmSpace.md,
            vertical: HmSpace.xs,
          ),
          decoration: BoxDecoration(
            color: p.surface2,
            borderRadius: BorderRadius.circular(HmRadius.pill),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: p.textMuted),
          ),
        ),
      ),
    );
  }
}

/// A shared object as a card. Tapping opens the object when the app knows how.
class ChatShareCard extends ConsumerWidget {
  const ChatShareCard({super.key, required this.share});

  final ChatShare share;

  IconData get _icon => switch (share.objectType) {
    'post' => Icons.dynamic_feed_rounded,
    'doubt' => Icons.help_outline_rounded,
    'topic' || 'lesson' => Icons.menu_book_rounded,
    'mock' => Icons.fact_check_outlined,
    _ => Icons.link_rounded,
  };

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final opener = ref.read(chatShareOpenerProvider);
    final opened = opener == null ? false : await opener(context, share);
    if (!opened && context.mounted) {
      HmToast.of(context).show(
        'This cannot be opened from here yet. Find it in the app.',
        kind: HmToastKind.info,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Shared ${share.objectType}: ${share.title}. Opens it.',
      child: InkWell(
        key: Key('share-card-${share.objectId}'),
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: () => _open(context, ref),
        child: Container(
          padding: const EdgeInsets.all(HmSpace.md),
          decoration: BoxDecoration(
            color: p.surface2,
            borderRadius: BorderRadius.circular(HmRadius.md),
            border: Border(left: BorderSide(color: p.primary, width: 4)),
          ),
          child: Row(
            children: [
              Icon(_icon, color: p.primary),
              const SizedBox(width: HmSpace.md),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      share.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if ((share.subtitle ?? '').isNotEmpty)
                      Text(
                        share.subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// The reply quote at the top of a bubble (and above the input while composing). [onBubble] draws it for use inside
/// one of my own (brand coloured) bubbles.
class ChatQuoteBlock extends StatelessWidget {
  const ChatQuoteBlock({
    super.key,
    required this.name,
    required this.snippet,
    this.onTap,
    this.onClose,
    this.onBubble = false,
  });

  final String name;
  final String snippet;
  final VoidCallback? onTap;
  final VoidCallback? onClose;
  final bool onBubble;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final accent = onBubble ? p.onPrimary : p.primary;
    final muted = onBubble ? p.onPrimary.withValues(alpha: 0.8) : p.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HmRadius.sm),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          HmSpace.sm,
          HmSpace.xs,
          HmSpace.xs,
          HmSpace.xs,
        ),
        decoration: BoxDecoration(
          color: onBubble
              ? Colors.black.withValues(alpha: 0.16)
              : p.background.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(HmRadius.sm),
          border: Border(left: BorderSide(color: accent, width: 3)),
        ),
        child: Row(
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: accent,
                    ),
                  ),
                  Text(
                    snippet,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            if (onClose != null)
              IconButton(
                key: const Key('reply-close'),
                tooltip: 'Cancel reply',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: onClose,
              ),
          ],
        ),
      ),
    );
  }
}

/// Share of the width a bubble may take, like WhatsApp. Never full width.
const chatBubbleMaxFraction = 0.78;

/// Tight spacing inside a run of messages from one sender, and the gap between runs.
const chatGapInRun = 2.0;
const chatGapBetweenRuns = 10.0;

/// The widest a photo gets inside a bubble.
const chatPhotoMaxWidth = 260.0;

/// One message bubble. Mine sit on the right in the brand colour, other people's on the left in a neutral colour.
/// Selection, the reaction bar and the long-press are handled by the screen; this only draws.
///
/// [firstInRun] and [lastInRun] come from [ChatTimeline]: the first bubble of a run has the small tail and the gap
/// above it, [showSender] puts the sender's name on the first bubble of another person's run (squad chats), and
/// [avatar] draws the sender's picture there (the other bubbles of the run keep the same left gutter).
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.selected,
    required this.selecting,
    required this.onLongPress,
    required this.onTap,
    required this.onOpenImage,
    required this.onJumpTo,
    required this.onReactionTap,
    required this.onSwipeReply,
    this.firstInRun = true,
    this.showSender = true,
    this.avatar,
  });

  final ChatMsg message;
  final bool selected;
  final bool selecting;
  final VoidCallback onLongPress;
  final VoidCallback onTap;
  final void Function(ChatMsg) onOpenImage;
  final void Function(String id) onJumpTo;
  final void Function(String emoji) onReactionTap;
  final VoidCallback onSwipeReply;
  final bool firstInRun;
  final bool showSender;

  /// Builds the sender's picture for the first bubble of another person's run. Null: no picture gutter.
  final Widget Function(ChatMsg)? avatar;

  static const _avatarSlot = 28.0 + HmSpace.xs;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final mine = m.mine;
    final bubbleColor = mine ? p.primary : p.surface;
    final fg = mine ? p.onPrimary : p.text;
    final sub = mine ? p.onPrimary.withValues(alpha: 0.78) : p.textMuted;
    final gutter = !mine && avatar != null ? _avatarSlot : 0.0;
    const radius = Radius.circular(HmRadius.lg);
    const tail = Radius.circular(4);

    Widget content(double photoWidth) {
      if (m.deleted) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block_rounded, size: 16, color: sub),
            const SizedBox(width: HmSpace.xs),
            Flexible(
              child: Text(
                'This message was deleted',
                style: text.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: sub,
                ),
              ),
            ),
          ],
        );
      }
      if (m.hidden) {
        return Text(
          'Removed by a moderator',
          style: text.bodyMedium?.copyWith(
            fontStyle: FontStyle.italic,
            color: sub,
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (m.forwarded)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shortcut_rounded, size: 14, color: sub),
                  const SizedBox(width: HmSpace.xs),
                  Text(
                    'Forwarded',
                    style: text.labelSmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: sub,
                    ),
                  ),
                ],
              ),
            ),
          if (m.replyTo != null)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.xs),
              child: ChatQuoteBlock(
                name: m.replyTo!.displayName,
                snippet: m.replyTo!.snippet,
                onBubble: mine,
                onTap: () => onJumpTo(m.replyTo!.id),
              ),
            ),
          if (m.kind == 'image')
            _Photo(message: m, onOpen: onOpenImage, width: photoWidth),
          if (m.kind == 'share' && m.share != null)
            ChatShareCard(share: m.share!),
          if ((m.body ?? '').isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: m.kind == 'text' ? 0 : HmSpace.xs),
              child: Text(
                m.body!,
                softWrap: true,
                style: text.bodyLarge?.copyWith(color: fg),
              ),
            ),
        ],
      );
    }

    final reactions = m.reactions.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(
              top: 2,
              left: HmSpace.sm,
              right: HmSpace.sm,
            ),
            child: Wrap(
              spacing: 4,
              children: [
                for (final r in m.reactions)
                  InkWell(
                    key: Key('reaction-${m.id}-${r.emoji}'),
                    borderRadius: BorderRadius.circular(HmRadius.pill),
                    onTap: selecting ? null : () => onReactionTap(r.emoji),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HmSpace.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: r.mine
                            ? p.primary.withValues(alpha: 0.2)
                            : p.surface2,
                        borderRadius: BorderRadius.circular(HmRadius.pill),
                        border: Border.all(
                          color: r.mine
                              ? p.primary
                              : p.outline.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        r.count > 1 ? '${r.emoji} ${r.count}' : r.emoji,
                        style: text.labelMedium,
                      ),
                    ),
                  ),
              ],
            ),
          );

    final row = LayoutBuilder(
      builder: (context, box) {
        // 78% of the room the row has, less the picture gutter. Never the full width, at any text size.
        final maxBubble = (box.maxWidth - gutter) * chatBubbleMaxFraction;
        final photoWidth = (maxBubble - HmSpace.md * 2).clamp(
          80.0,
          chatPhotoMaxWidth,
        );
        final bubble = Container(
          key: Key('msg-${m.id}'),
          constraints: BoxConstraints(maxWidth: maxBubble),
          padding: const EdgeInsets.fromLTRB(
            HmSpace.md,
            HmSpace.sm,
            HmSpace.md,
            HmSpace.xs,
          ),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: !mine && firstInRun ? tail : radius,
              topRight: mine && firstInRun ? tail : radius,
              bottomLeft: radius,
              bottomRight: radius,
            ),
            border: mine
                ? null
                : Border.all(color: p.outline.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!mine && showSender && firstInRun && !m.gone)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    m.displayName,
                    key: Key('sender-${m.id}'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: p.primaryText,
                    ),
                  ),
                ),
              content(photoWidth),
              const SizedBox(height: 2),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  key: Key('meta-${m.id}'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (m.starred)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: mine ? p.onPrimary : p.gold,
                          semanticLabel: 'Starred',
                        ),
                      ),
                    Text(
                      messageClock(m.createdAt),
                      style: text.labelSmall?.copyWith(color: sub),
                    ),
                    if (mine && !m.gone) ...[
                      const SizedBox(width: 4),
                      ChatTicks(
                        tick: m.tick,
                        pending: m.pending,
                        mutedColor: sub,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
        return Row(
          mainAxisAlignment: mine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!mine && avatar != null)
              SizedBox(
                width: _avatarSlot,
                child: firstInRun && !m.gone
                    ? Align(alignment: Alignment.topLeft, child: avatar!(m))
                    : null,
              ),
            Column(
              crossAxisAlignment: mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [bubble, reactions],
            ),
          ],
        );
      },
    );

    return Semantics(
      container: true,
      selected: selected,
      label:
          '${mine ? 'You' : m.displayName}: ${m.preview}, ${messageClock(m.createdAt)}',
      onLongPressHint: 'Select message',
      child: Dismissible(
        key: ValueKey('swipe-${m.id}'),
        direction: m.actionable && !selecting
            ? DismissDirection.startToEnd
            : DismissDirection.none,
        confirmDismiss: (_) async {
          onSwipeReply();
          return false;
        },
        background: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: HmSpace.lg),
            child: Icon(Icons.reply_rounded, color: p.textMuted),
          ),
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onLongPress: onLongPress,
          onTap: onTap,
          child: Container(
            color: selected
                ? p.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            padding: EdgeInsets.fromLTRB(
              HmSpace.md,
              firstInRun ? chatGapBetweenRuns : chatGapInRun,
              HmSpace.md,
              0,
            ),
            child: row,
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.message,
    required this.onOpen,
    required this.width,
  });
  final ChatMsg message;
  final void Function(ChatMsg) onOpen;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final url = message.imageUrl;
    return Semantics(
      button: true,
      label: 'Photo. Opens it full screen.',
      child: GestureDetector(
        key: Key('photo-${message.id}'),
        onTap: url == null ? null : () => onOpen(message),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(HmRadius.md),
          child: SizedBox(
            width: width,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: url == null
                  ? Container(
                      color: p.surface2,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(HmSpace.sm),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.image_not_supported_outlined,
                            color: p.textMuted,
                          ),
                          const SizedBox(height: HmSpace.xs),
                          Text(
                            'Photo unavailable right now',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: p.textMuted),
                          ),
                        ],
                      ),
                    )
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      cacheWidth: 800,
                      loadingBuilder: (c, child, progress) => progress == null
                          ? child
                          : Container(
                              color: p.surface2,
                              alignment: Alignment.center,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                      errorBuilder: (c, e, s) => Container(
                        color: p.surface2,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: p.textMuted,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-screen photo with pinch to zoom.
class ChatImageViewer extends StatelessWidget {
  const ChatImageViewer({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: InteractiveViewer(
          maxScale: 5,
          child: Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (c, e, s) => const Padding(
              padding: EdgeInsets.all(HmSpace.xl),
              child: Text(
                'This photo could not be loaded. Go back and open it again.',
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
