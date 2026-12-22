import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/chat_models.dart';
import 'message_bubble.dart';

/// The row of quick reactions that appears over the chat on long-press, with a "+" for more.
class QuickReactionBar extends StatelessWidget {
  const QuickReactionBar({
    super.key,
    required this.onPick,
    required this.onMore,
    this.mine,
  });

  final void Function(String emoji) onPick;
  final VoidCallback onMore;

  /// The emoji I already chose on the selected message, shown with a ring.
  final String? mine;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Material(
      elevation: 4,
      color: p.surface,
      borderRadius: BorderRadius.circular(HmRadius.pill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HmSpace.sm,
          vertical: HmSpace.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in quickReactions)
              Semantics(
                button: true,
                label: 'React $e',
                child: InkWell(
                  key: Key('react-$e'),
                  customBorder: const CircleBorder(),
                  onTap: () => onPick(e),
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: mine == e
                        ? BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.primary.withValues(alpha: 0.18),
                          )
                        : null,
                    child: Text(e, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ),
            IconButton(
              key: const Key('react-more'),
              tooltip: 'More reactions',
              onPressed: onMore,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

/// A grid of emoji, used by the "+" on the reaction bar and by the input bar's emoji button.
class EmojiGrid extends StatelessWidget {
  const EmojiGrid({super.key, required this.onPick, this.height});

  final void Function(String emoji) onPick;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: GridView.builder(
        shrinkWrap: height == null,
        padding: const EdgeInsets.all(HmSpace.sm),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 52,
        ),
        itemCount: moreReactions.length,
        itemBuilder: (_, i) => Semantics(
          button: true,
          label: 'Emoji ${moreReactions[i]}',
          child: InkWell(
            key: Key('emoji-${moreReactions[i]}'),
            customBorder: const CircleBorder(),
            onTap: () => onPick(moreReactions[i]),
            child: Center(
              child: Text(
                moreReactions[i],
                style: const TextStyle(fontSize: 26),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<String?> pickMoreEmoji(BuildContext context) => showHmSheet<String>(
  context: context,
  builder: (c) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: HmSpace.xs),
          child: Text(
            'Pick a reaction',
            style: Theme.of(
              c,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        Flexible(child: EmojiGrid(onPick: (e) => Navigator.pop(c, e))),
      ],
    ),
  ),
);

/// What the clip button offers.
enum AttachChoice { gallery, camera }

/// The WhatsApp-style input bar: emoji, text, clip, and camera while the field is empty or send once there is text.
class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.emojiOpen,
    required this.onToggleEmoji,
    required this.onSend,
    required this.onAttach,
    required this.onCamera,
    required this.busy,
    required this.canUseCamera,
    this.replyTo,
    this.onCancelReply,
    this.enabled = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool emojiOpen;
  final VoidCallback onToggleEmoji;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onCamera;
  final bool busy;
  final bool canUseCamera;
  final ChatMsg? replyTo;
  final VoidCallback? onCancelReply;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Container(
      color: p.background,
      padding: const EdgeInsets.fromLTRB(
        HmSpace.sm,
        HmSpace.xs,
        HmSpace.sm,
        HmSpace.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (replyTo != null)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.xs),
              child: ChatQuoteBlock(
                name: replyTo!.mine ? 'You' : replyTo!.displayName,
                snippet: replyTo!.preview,
                onClose: onCancelReply,
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(HmRadius.xl),
                    border: Border.all(color: p.outline.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconButton(
                        key: const Key('chat-emoji'),
                        tooltip: emojiOpen ? 'Show keyboard' : 'Emoji',
                        onPressed: enabled ? onToggleEmoji : null,
                        icon: Icon(
                          emojiOpen
                              ? Icons.keyboard_rounded
                              : Icons.emoji_emotions_outlined,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          key: const Key('chat-input'),
                          controller: controller,
                          focusNode: focusNode,
                          enabled: enabled,
                          minLines: 1,
                          maxLines: 5,
                          maxLength: 1000,
                          textCapitalization: TextCapitalization.sentences,
                          buildCounter:
                              (
                                _, {
                                required currentLength,
                                required isFocused,
                                maxLength,
                              }) => null,
                          decoration: const InputDecoration(
                            hintText: 'Message',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: HmSpace.md,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('chat-attach'),
                        tooltip: 'Attach a photo',
                        onPressed: enabled && !busy ? onAttach : null,
                        icon: const Icon(Icons.attach_file_rounded),
                      ),
                      if (canUseCamera)
                        ListenableBuilder(
                          listenable: controller,
                          builder: (_, _) => controller.text.trim().isEmpty
                              ? IconButton(
                                  key: const Key('chat-camera-inline'),
                                  tooltip: 'Camera',
                                  onPressed: enabled && !busy ? onCamera : null,
                                  icon: const Icon(Icons.photo_camera_outlined),
                                )
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: HmSpace.xs),
              ListenableBuilder(
                listenable: controller,
                builder: (_, _) {
                  final hasText = controller.text.trim().isNotEmpty;
                  if (busy) {
                    return const SizedBox(
                      width: 48,
                      height: 48,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    );
                  }
                  return IconButton.filled(
                    key: Key(hasText ? 'chat-send' : 'chat-camera'),
                    tooltip: hasText ? 'Send' : 'Camera',
                    onPressed: !enabled
                        ? null
                        : hasText
                        ? onSend
                        : (canUseCamera ? onCamera : onAttach),
                    icon: Icon(
                      hasText
                          ? Icons.send_rounded
                          : (canUseCamera
                                ? Icons.photo_camera_rounded
                                : Icons.add_photo_alternate_rounded),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The bar that replaces the app bar while messages are selected.
class ChatSelectionBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatSelectionBar({
    super.key,
    required this.count,
    required this.onClose,
    required this.canReply,
    required this.onReply,
    required this.onForward,
    required this.starred,
    required this.onStar,
    required this.onDelete,
    required this.onCopy,
    required this.menu,
    required this.onMenu,
  });

  final int count;
  final VoidCallback onClose;
  final bool canReply;
  final VoidCallback onReply;
  final VoidCallback onForward;
  final bool starred;
  final VoidCallback onStar;
  final VoidCallback onDelete;
  final VoidCallback onCopy;

  /// The 3-dot menu: pin, report, message info (only the ones that apply).
  final List<PopupMenuEntry<String>> menu;
  final ValueChanged<String> onMenu;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return AppBar(
      backgroundColor: p.surface2,
      leading: IconButton(
        key: const Key('selection-close'),
        tooltip: 'Cancel selection',
        icon: const Icon(Icons.close_rounded),
        onPressed: onClose,
      ),
      title: Text(
        '$count selected',
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
      actions: [
        if (canReply)
          IconButton(
            key: const Key('sel-reply'),
            tooltip: 'Reply',
            icon: const Icon(Icons.reply_rounded),
            onPressed: onReply,
          ),
        IconButton(
          key: const Key('sel-forward'),
          tooltip: 'Forward',
          icon: const Icon(Icons.shortcut_rounded),
          onPressed: onForward,
        ),
        IconButton(
          key: const Key('sel-star'),
          tooltip: starred ? 'Remove star' : 'Star',
          icon: Icon(starred ? Icons.star_rounded : Icons.star_outline_rounded),
          onPressed: onStar,
        ),
        IconButton(
          key: const Key('sel-delete'),
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: onDelete,
        ),
        IconButton(
          key: const Key('sel-copy'),
          tooltip: 'Copy',
          icon: const Icon(Icons.copy_rounded),
          onPressed: onCopy,
        ),
        if (menu.isNotEmpty)
          PopupMenuButton<String>(
            key: const Key('sel-more'),
            tooltip: 'More',
            itemBuilder: (_) => menu,
            onSelected: onMenu,
          ),
      ],
    );
  }
}

/// "You are offline" strip at the top of a chat.
class ChatOfflineBanner extends StatelessWidget {
  const ChatOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Container(
      key: const Key('chat-offline'),
      width: double.infinity,
      color: p.infoTint,
      padding: const EdgeInsets.symmetric(
        horizontal: HmSpace.md,
        vertical: HmSpace.sm,
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18, color: p.onInfoTint),
          const SizedBox(width: HmSpace.sm),
          Expanded(
            child: Text(
              'You are offline. The chat updates when you are back.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.onInfoTint),
            ),
          ),
        ],
      ),
    );
  }
}

/// The pinned message under the app bar.
class ChatPinnedBanner extends StatelessWidget {
  const ChatPinnedBanner({
    super.key,
    required this.message,
    required this.onTap,
  });
  final ChatMsg message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Material(
      color: p.surface2,
      child: InkWell(
        key: const Key('pinned-banner'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HmSpace.md,
            vertical: HmSpace.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.push_pin_rounded, size: 18, color: p.primary),
              const SizedBox(width: HmSpace.sm),
              Expanded(
                child: Text(
                  'Pinned: ${message.preview}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
