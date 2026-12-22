// Photos on a Help request: up to 3, made small on the phone (no location or camera data), uploaded to private
// storage only when the request is sent. Staff see them in Desk Support through short-lived links.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../feed/application/post_images.dart';

const helpPhotoMaxCount = 3;

/// The photos picked for one request. Preparing happens as soon as a photo is picked; uploading at [uploadAll].
class HelpPhotos extends ChangeNotifier {
  final List<PreparedPhoto> items = [];
  bool preparing = false;
  String? problem;

  bool get full => items.length >= helpPhotoMaxCount;

  Future<void> add(Future<List<PickedPhoto>> Function(int room) pick) async {
    if (full || preparing) return;
    preparing = true;
    problem = null;
    notifyListeners();
    try {
      final picked = await pick(helpPhotoMaxCount - items.length);
      for (final p in picked) {
        if (full) break;
        items.add(await preparePhoto(p.bytes));
      }
    } on PhotoProblem catch (e) {
      problem = e.message;
    } on Object {
      problem = 'Could not use that photo. Please try another one.';
    } finally {
      preparing = false;
      notifyListeners();
    }
  }

  void removeAt(int i) {
    if (i < 0 || i >= items.length) return;
    items.removeAt(i);
    notifyListeners();
  }

  /// Uploads every photo and returns their ids for the request. Throws [HmApiException] with a plain reason.
  Future<List<String>> uploadAll(HmApi api) async {
    final ids = <String>[];
    for (final p in items) {
      final t = await api.requestHelpImageUpload(
        contentType: p.contentType,
        bytes: p.bytes.length,
      );
      await api.putSignedUpload('${t['uploadUrl']}', p.bytes, p.contentType);
      ids.add('${t['uploadId']}');
    }
    return ids;
  }
}

/// "Add photos" row with thumbnails. Every button is at least 48 dp.
class HelpPhotoField extends ConsumerWidget {
  const HelpPhotoField({super.key, required this.photos});

  final HelpPhotos photos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final picker = ref.watch(photoPickerProvider);
    return ListenableBuilder(
      listenable: photos,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Photos (optional)',
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.xs),
          Text(
            'A screenshot helps us see what you see. Up to $helpPhotoMaxCount photos.',
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: HmSpace.sm),
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.sm,
            children: [
              for (var i = 0; i < photos.items.length; i++)
                _Thumb(
                  key: Key('help-photo-$i'),
                  bytes: photos.items[i].bytes,
                  label: 'Photo ${i + 1} of ${photos.items.length}',
                  onRemove: () => photos.removeAt(i),
                ),
              if (!photos.full)
                OutlinedButton.icon(
                  key: const Key('help-add-photo'),
                  onPressed: photos.preparing
                      ? null
                      : () => photos.add(picker.pickFromGallery),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(photos.preparing ? 'Preparing' : 'Add a photo'),
                ),
              if (!photos.full && picker.canUseCamera)
                OutlinedButton.icon(
                  key: const Key('help-take-photo'),
                  onPressed: photos.preparing
                      ? null
                      : () => photos.add((_) async {
                          final one = await picker.takePhoto();
                          return [?one];
                        }),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take a photo'),
                ),
            ],
          ),
          if (photos.problem != null)
            Padding(
              padding: const EdgeInsets.only(top: HmSpace.xs),
              child: Text(
                photos.problem!,
                key: const Key('help-photo-problem'),
                style: text.bodySmall?.copyWith(color: p.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    super.key,
    required this.bytes,
    required this.label,
    required this.onRemove,
  });

  final Uint8List bytes;
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 88,
    height: 88,
    child: Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(HmRadius.md),
            child: Semantics(
              image: true,
              label: label,
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                cacheWidth: 176,
                gaplessPlayback: true,
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton.filledTonal(
            tooltip: 'Remove $label',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ),
      ],
    ),
  );
}
