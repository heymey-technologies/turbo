import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// Limits the server enforces (contract POST_IMAGE_*). Photos are made smaller than this on the phone first.
const postImageMaxCount = 4;
const postImageMaxBytes = 5 * 1024 * 1024;

/// The longest side after resizing. Sharp on any phone screen, and a typical photo lands around 300 to 600 KB.
const postImageMaxSide = 1600;

/// A photo the learner picked, before it is prepared.
@immutable
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.name});
  final Uint8List bytes;
  final String name;
}

/// A photo ready to upload: resized, turned upright, re-encoded as JPEG with no EXIF (no location, no camera data).
@immutable
class PreparedPhoto {
  const PreparedPhoto({
    required this.bytes,
    required this.width,
    required this.height,
  });
  final Uint8List bytes;
  final int width;
  final int height;
  String get contentType => 'image/jpeg';
}

/// A plain-English reason a photo could not be used.
class PhotoProblem implements Exception {
  const PhotoProblem(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Picks photos: gallery or camera on Android, the browser's file picker on the web.
abstract interface class PhotoPicker {
  /// Whether "Take a photo" makes sense here (not on the web).
  bool get canUseCamera;

  /// Up to [max] photos from the gallery (or files on the web). Empty when the learner cancels.
  Future<List<PickedPhoto>> pickFromGallery(int max);

  /// One photo from the camera, or null when cancelled.
  Future<PickedPhoto?> takePhoto();
}

class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  @override
  bool get canUseCamera =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<List<PickedPhoto>> pickFromGallery(int max) async {
    if (max <= 0) return const [];
    final List<XFile> files;
    try {
      files = max == 1
          ? [
              ?await _picker.pickImage(
                source: ImageSource.gallery,
                requestFullMetadata: false,
              ),
            ]
          : await _picker.pickMultiImage(
              limit: max,
              requestFullMetadata: false,
            );
    } on PlatformException catch (e) {
      throw PhotoProblem(_permissionMessage(e, 'photos'));
    }
    return [
      for (final f in files.take(max))
        PickedPhoto(bytes: await f.readAsBytes(), name: f.name),
    ];
  }

  @override
  Future<PickedPhoto?> takePhoto() async {
    final XFile? f;
    try {
      f = await _picker.pickImage(
        source: ImageSource.camera,
        requestFullMetadata: false,
      );
    } on PlatformException catch (e) {
      throw PhotoProblem(_permissionMessage(e, 'camera'));
    }
    if (f == null) return null;
    return PickedPhoto(bytes: await f.readAsBytes(), name: f.name);
  }

  static String _permissionMessage(PlatformException e, String what) =>
      e.code.contains('access_denied') || e.code.contains('permission')
      ? 'HeyMey needs permission to use your $what. You can allow it in your '
            'phone settings.'
      : 'Could not open your $what. Please try again.';
}

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => ImagePickerPhotoPicker(),
);

/// Prepares one photo off the main thread (a separate isolate on phones).
Future<PreparedPhoto> preparePhoto(Uint8List bytes) =>
    compute(preparePhotoSync, bytes);

/// Decode, turn upright from the EXIF orientation, shrink to [postImageMaxSide], put transparent areas on white,
/// and write a fresh JPEG. The new file carries no EXIF at all. Throws [PhotoProblem] with a plain reason.
PreparedPhoto preparePhotoSync(Uint8List bytes) {
  if (bytes.isEmpty) throw const PhotoProblem('This photo is empty.');
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } on Object {
    decoded = null;
  }
  if (decoded == null) {
    throw const PhotoProblem(
      'This file is not a photo HeyMey can read. Use a JPEG, PNG or WebP photo.',
    );
  }
  var image = img.bakeOrientation(decoded);
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > postImageMaxSide) {
    image = image.width >= image.height
        ? img.copyResize(
            image,
            width: postImageMaxSide,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: postImageMaxSide,
            interpolation: img.Interpolation.average,
          );
  }
  if (image.hasAlpha) {
    final white = img.Image(
      width: image.width,
      height: image.height,
      numChannels: 3,
    )..clear(img.ColorRgb8(255, 255, 255));
    image = img.compositeImage(white, image);
  }
  // Nothing from the original file's metadata goes out: no location, no device, no time.
  image.exif = img.ExifData();
  for (final quality in const [82, 72, 60, 50]) {
    final out = img.encodeJpg(image, quality: quality);
    if (out.length <= postImageMaxBytes) {
      return PreparedPhoto(
        bytes: out,
        width: image.width,
        height: image.height,
      );
    }
  }
  throw const PhotoProblem('This photo is too large. Pick a smaller one.');
}

/// True when [jpeg] has an EXIF block (APP1 "Exif"). Used by tests and as a last check before upload.
bool jpegHasExif(Uint8List jpeg) {
  for (var i = 0; i + 9 < jpeg.length && i < 64 * 1024; i++) {
    if (jpeg[i] == 0xFF &&
        jpeg[i + 1] == 0xE1 &&
        jpeg[i + 4] == 0x45 && // E
        jpeg[i + 5] == 0x78 && // x
        jpeg[i + 6] == 0x69 && // i
        jpeg[i + 7] == 0x66) {
      return true;
    }
  }
  return false;
}
