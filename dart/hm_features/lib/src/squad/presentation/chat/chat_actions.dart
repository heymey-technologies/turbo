import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/feedback.dart';
import '../../../feed/application/post_images.dart';
import '../../application/chat_models.dart';
import '../../application/squad_chat_controller.dart';
import 'chat_widgets.dart';

/// The actions both chat screens (squad and one-to-one) share, so the sheets, wording and errors are identical.

/// The reasons offered when reporting a message.
const chatReportReasons = <(String, String)>[
  ('harassment', 'Bullying or insults'),
  ('hate', 'Hate against a community'),
  ('spam', 'Spam or ads'),
  ('cheating', 'Sharing answers during a test'),
  ('self_harm', 'Someone may be at risk'),
  ('other', 'Something else'),
];

/// Asks why a message is being reported. Null when the person backs out.
Future<String?> askReportReason(BuildContext context) => showHmSheet<String>(
  context: context,
  showDragHandle: true,
  builder: (c) => SafeArea(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(title: Text('Why are you reporting this?')),
          for (final r in chatReportReasons)
            ListTile(
              key: Key('report-${r.$1}'),
              title: Text(r.$2),
              onTap: () => Navigator.pop(c, r.$1),
            ),
        ],
      ),
    ),
  ),
);

/// Gallery or camera, as the clip button offers.
Future<AttachChoice?> chooseAttachment(BuildContext context, WidgetRef ref) {
  final canCamera = ref.read(photoPickerProvider).canUseCamera;
  return showHmSheet<AttachChoice>(
    context: context,
    builder: (s) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const Key('attach-gallery'),
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Photo from your gallery'),
            onTap: () => Navigator.pop(s, AttachChoice.gallery),
          ),
          if (canCamera)
            ListTile(
              key: const Key('attach-camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(s, AttachChoice.camera),
            ),
        ],
      ),
    ),
  );
}

/// Shows the photo with a caption box. Returns the caption (maybe empty) to send, or null to cancel.
Future<String?> previewPhotoCaption(BuildContext context, PickedPhoto photo) {
  final caption = TextEditingController();
  return showHmSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(HmSpace.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(HmRadius.md),
                    child: Image.memory(photo.bytes, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: HmSpace.md),
                TextField(
                  key: const Key('photo-caption'),
                  controller: caption,
                  maxLength: 300,
                  decoration: const InputDecoration(hintText: 'Add a caption'),
                ),
                const SizedBox(height: HmSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: HmSecondaryButton(
                        label: 'Cancel',
                        onPressed: () => Navigator.pop(c),
                      ),
                    ),
                    const SizedBox(width: HmSpace.md),
                    Expanded(
                      child: HmPrimaryButton(
                        key: const Key('photo-send'),
                        label: 'Send photo',
                        icon: Icons.send_rounded,
                        onPressed: () => Navigator.pop(c, caption.text),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Pick (gallery or camera), preview with a caption, resize and upload, then send. Every failure ends in a plain toast.
Future<void> sendPhotoFlow(
  BuildContext context,
  WidgetRef ref,
  SquadChatController c, {
  required bool camera,
}) async {
  final picker = ref.read(photoPickerProvider);
  final toast = HmToast.of(context);
  PickedPhoto? photo;
  try {
    photo = camera
        ? await picker.takePhoto()
        : (await picker.pickFromGallery(1)).firstOrNull;
  } on PhotoProblem catch (e) {
    toast.show(e.message, kind: HmToastKind.permission);
    return;
  }
  if (photo == null || !context.mounted) return;
  final caption = await previewPhotoCaption(context, photo);
  if (caption == null) return;
  try {
    await c.sendPhoto(photo, caption: caption);
  } on PhotoProblem catch (e) {
    toast.show(e.message, kind: HmToastKind.warning);
  } on Object catch (e) {
    if (e is HmApiException && e.code == 'IMAGE_UPLOADS_DISABLED') {
      toast.show(
        'Photos in chat are switched off for now. You can still send text.',
        kind: HmToastKind.warning,
      );
    } else {
      toast.failure(e);
    }
  }
}

/// "Delete for everyone" or "Delete for me". Null when cancelled.
Future<String?> chooseDeleteScope(
  BuildContext context, {
  required int count,
  required bool canEveryone,
  required String everyoneHint,
  required String meHint,
}) => showHmSheet<String>(
  context: context,
  builder: (s) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: Text(
            count == 1 ? 'Delete this message?' : 'Delete $count messages?',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        if (canEveryone)
          ListTile(
            key: const Key('delete-everyone'),
            leading: const Icon(Icons.delete_forever_outlined),
            title: const Text('Delete for everyone'),
            subtitle: Text(everyoneHint),
            onTap: () => Navigator.pop(s, 'everyone'),
          ),
        ListTile(
          key: const Key('delete-me'),
          leading: const Icon(Icons.delete_outline_rounded),
          title: const Text('Delete for me'),
          subtitle: Text(meHint),
          onTap: () => Navigator.pop(s, 'me'),
        ),
        ListTile(title: const Text('Cancel'), onTap: () => Navigator.pop(s)),
      ],
    ),
  ),
);

/// The text of the selected messages (a share card gives its title), or null when there is nothing to copy.
String? copyableText(List<ChatMsg> selected) {
  final text = selected
      .where((m) => !m.gone && !m.isSystem)
      .map((m) => m.kind == 'share' ? (m.share?.title ?? '') : (m.body ?? ''))
      .where((t) => t.isNotEmpty)
      .join('\n');
  return text.isEmpty ? null : text;
}

/// Copies the selected messages and says so. Returns true when something was copied.
bool copyMessagesToClipboard(BuildContext context, List<ChatMsg> selected) {
  final text = copyableText(selected);
  if (text == null) return false;
  Clipboard.setData(ClipboardData(text: text));
  HmToast.of(context).success('Copied.');
  return true;
}

/// Puts an emoji into the input at the cursor.
void insertEmoji(TextEditingController input, String emoji) {
  final t = input.text;
  final s = input.selection;
  final at = s.isValid ? s.start : t.length;
  input.value = TextEditingValue(
    text: t.replaceRange(at, s.isValid ? s.end : at, emoji),
    selection: TextSelection.collapsed(offset: at + emoji.length),
  );
}
