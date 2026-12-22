import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../profile/application/profile_controller.dart';
import '../../common/ports.dart';
import '../application/feed_controller.dart';
import '../application/post_images.dart';
import '../domain/feed_models.dart';

enum _PhotoStep { preparing, uploading, ready, failed }

/// One photo in the composer and where its upload stands.
class _Photo {
  _Photo(this.source);
  final PickedPhoto source;
  PreparedPhoto? prepared;
  String? uploadId;
  String? problem;
  _PhotoStep step = _PhotoStep.preparing;
}

/// Write a post, a doubt or a question, with up to 4 photos (release 2.1). Photos are shrunk and stripped of
/// EXIF on the phone, then uploaded straight away so Post is quick; each one shows its own progress and retry.
class ComposerScreen extends ConsumerStatefulWidget {
  const ComposerScreen({super.key, this.kind = 'text'});

  final String kind;

  @override
  ConsumerState<ComposerScreen> createState() => _ComposerScreenState();
}

class _ComposerScreenState extends ConsumerState<ComposerScreen> {
  final _body = TextEditingController();
  late String _kind = widget.kind;
  final _photos = <_Photo>[];
  bool _busy = false;
  bool _photosOff = false;
  String? _error;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  HmApi get _api => ref.read(hmApiProvider);

  bool get _uploading => _photos.any(
    (p) => p.step == _PhotoStep.preparing || p.step == _PhotoStep.uploading,
  );
  bool get _hasFailed => _photos.any((p) => p.step == _PhotoStep.failed);
  bool get _canPost =>
      !_busy &&
      !_uploading &&
      !_hasFailed &&
      (_body.text.trim().isNotEmpty || _photos.isNotEmpty);

  Future<void> _add({required bool camera}) async {
    final picker = ref.read(photoPickerProvider);
    final room = postImageMaxCount - _photos.length;
    if (room <= 0) return;
    setState(() => _error = null);
    try {
      final picked = camera
          ? [?await picker.takePhoto()]
          : await picker.pickFromGallery(room);
      if (!mounted || picked.isEmpty) return;
      final added = [for (final p in picked.take(room)) _Photo(p)];
      setState(() {
        _photos.addAll(added);
        if (picked.length > room) {
          _error = 'You can add up to $postImageMaxCount photos.';
        }
      });
      for (final p in added) {
        unawaited(_upload(p));
      }
    } on PhotoProblem catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _upload(_Photo photo) async {
    void step(_PhotoStep s, [String? problem]) {
      if (!mounted || !_photos.contains(photo)) return;
      setState(() {
        photo.step = s;
        photo.problem = problem;
      });
    }

    step(_PhotoStep.preparing);
    try {
      final prepared = photo.prepared ??= await preparePhoto(
        photo.source.bytes,
      );
      if (jpegHasExif(prepared.bytes)) {
        throw const PhotoProblem(
          'This photo could not be cleaned. Try another one.',
        );
      }
      step(_PhotoStep.uploading);
      final ticket = await _api.createPostUpload(
        contentType: prepared.contentType,
        bytes: prepared.bytes.length,
        width: prepared.width,
        height: prepared.height,
      );
      await _api.putSignedUpload(
        '${ticket['uploadUrl']}',
        prepared.bytes,
        prepared.contentType,
      );
      photo.uploadId = '${ticket['uploadId']}';
      step(_PhotoStep.ready);
    } on PhotoProblem catch (e) {
      step(_PhotoStep.failed, e.message);
    } on HmApiException catch (e) {
      if (e.code == 'IMAGE_UPLOADS_DISABLED' && mounted) {
        setState(() {
          _photosOff = true;
          _photos.clear();
          _error = e.message;
        });
        return;
      }
      step(_PhotoStep.failed, e.message);
    } on Object {
      step(_PhotoStep.failed, HmApiException.unknownMessage);
    }
  }

  void _remove(_Photo p) => setState(() {
    _photos.remove(p);
    if (_photos.length < postImageMaxCount && _error != null) _error = null;
  });

  Future<void> _post() async {
    if (!_canPost) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final json = await _api.createPost(
        _kind,
        _body.text.trim(),
        imageIds: [for (final p in _photos) p.uploadId!],
      );
      final post = PostView.fromJson(json);
      for (final t in FeedTab.values) {
        ref.read(feedControllerProvider(t).notifier).prepend(post);
      }
      if (mounted) Navigator.of(context).pop(true);
      return;
    } on HmApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        // An upload the server would not accept has to be added again.
        if (e.code == 'IMAGE_UPLOAD_INVALID') {
          final i = (e.details['index'] as num?)?.toInt();
          if (i != null && i >= 0 && i < _photos.length) {
            _photos[i]
              ..step = _PhotoStep.failed
              ..uploadId = null
              ..problem = 'Upload again';
          }
        }
        if (e.code == 'IMAGE_UPLOADS_DISABLED') {
          _photosOff = true;
          _photos.clear();
        }
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final me = ref.watch(meProvider).value;
    final serverOff = !ref.watch(
      feedControllerProvider(FeedTab.forYou).select((s) => s.imageUploads),
    );
    final photosOff = _photosOff || serverOff;
    final picker = ref.watch(photoPickerProvider);
    final full = _photos.length >= postImageMaxCount;
    return HmScreen(
      title: 'New post',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: HmSpace.md),
          child: FilledButton(
            key: const Key('composer-post'),
            onPressed: _canPost ? _post : null,
            child: Text(
              _busy
                  ? 'Posting'
                  : _uploading
                  ? 'Adding photos'
                  : 'Post',
            ),
          ),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          Row(
            children: [
              HmAvatar(
                avatarKey: me?.avatarKey,
                name: me?.nickname ?? '',
                size: 44,
                ring: false,
              ),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'text', label: Text('Post')),
                    ButtonSegment(value: 'doubt', label: Text('Doubt')),
                    ButtonSegment(value: 'question', label: Text('Question')),
                  ],
                  selected: {_kind},
                  onSelectionChanged: (v) => setState(() => _kind = v.first),
                ),
              ),
            ],
          ),
          const SizedBox(height: HmSpace.md),
          TextField(
            key: const Key('composer-body'),
            controller: _body,
            autofocus: true,
            minLines: _photos.isEmpty ? 6 : 3,
            maxLines: 14,
            maxLength: 1500,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: _photos.isNotEmpty
                  ? 'Add a caption (optional)'
                  : switch (_kind) {
                      'doubt' =>
                        'What are you stuck on? Mates and Mey can help.',
                      'question' => 'Post a question for your mates to solve.',
                      _ => 'Share what you studied, a tip, or a win.',
                    },
              border: InputBorder.none,
            ),
          ),
          if (_photos.isNotEmpty) ...[
            const SizedBox(height: HmSpace.sm),
            _PhotoStrip(
              photos: _photos,
              onRemove: _remove,
              onRetry: (ph) => unawaited(_upload(ph)),
            ),
          ],
          const SizedBox(height: HmSpace.md),
          if (photosOff)
            Row(
              key: const Key('composer-photos-off'),
              children: [
                Icon(Icons.hide_image_outlined, color: p.textMuted, size: 20),
                const SizedBox(width: HmSpace.sm),
                Expanded(
                  child: Text(
                    'Photo posts are switched off for now. You can still post text.',
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                ),
              ],
            )
          else
            Wrap(
              spacing: HmSpace.sm,
              runSpacing: HmSpace.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  key: const Key('composer-add-photo'),
                  onPressed: full || _busy ? null : () => _add(camera: false),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Photo'),
                ),
                if (picker.canUseCamera)
                  OutlinedButton.icon(
                    key: const Key('composer-camera'),
                    onPressed: full || _busy ? null : () => _add(camera: true),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                  ),
                Text(
                  full
                      ? '$postImageMaxCount of $postImageMaxCount photos'
                      : 'Up to $postImageMaxCount photos',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          if (_error != null) ...[
            const SizedBox(height: HmSpace.sm),
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                key: const Key('composer-error'),
                style: text.bodyMedium?.copyWith(color: p.error),
              ),
            ),
          ],
          const SizedBox(height: HmSpace.md),
          Text(
            'Be kind. No phone numbers, emails or links to other apps. Posts '
            'are public to learners on HeyMey. Photo location and camera '
            'details are removed before upload.',
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
        ],
      ),
    );
  }
}

class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({
    required this.photos,
    required this.onRemove,
    required this.onRetry,
  });

  final List<_Photo> photos;
  final ValueChanged<_Photo> onRemove;
  final ValueChanged<_Photo> onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: HmSpace.sm),
        itemBuilder: (context, i) {
          final ph = photos[i];
          final n = i + 1;
          final status = switch (ph.step) {
            _PhotoStep.preparing => 'getting ready',
            _PhotoStep.uploading => 'uploading',
            _PhotoStep.ready => 'ready',
            _PhotoStep.failed => 'not uploaded. ${ph.problem ?? ''}',
          };
          return Semantics(
            label: 'Photo $n of ${photos.length}, $status',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(HmRadius.md),
              child: SizedBox(
                width: 104,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(
                      color: p.surface2,
                      child: Image.memory(
                        ph.prepared?.bytes ?? ph.source.bytes,
                        fit: BoxFit.cover,
                        cacheWidth: 312,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.broken_image_outlined,
                          color: p.textMuted,
                        ),
                      ),
                    ),
                    if (ph.step == _PhotoStep.preparing ||
                        ph.step == _PhotoStep.uploading)
                      const ColoredBox(
                        color: Color(0x66000000),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    if (ph.step == _PhotoStep.failed)
                      Material(
                        color: const Color(0xB3000000),
                        child: InkWell(
                          key: Key('composer-photo-retry-$i'),
                          onTap: () => onRetry(ph),
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.refresh_rounded,
                                  color: Colors.white,
                                ),
                                Text(
                                  'Retry',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    PositionedDirectional(
                      top: 2,
                      end: 2,
                      child: IconButton.filledTonal(
                        key: Key('composer-photo-remove-$i'),
                        tooltip: 'Remove photo $n',
                        visualDensity: VisualDensity.compact,
                        iconSize: 18,
                        onPressed: () => onRemove(ph),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
