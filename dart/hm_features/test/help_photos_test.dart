import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/src/feed/application/post_images.dart';
import 'package:hm_features/src/support/presentation/help_photos.dart';
import 'package:image/image.dart' as img;

PickedPhoto _photo(String name) => PickedPhoto(
  bytes: img.encodePng(img.Image(width: 8, height: 8)),
  name: name,
);

void main() {
  test('keeps at most 3 photos and strips them to JPEG without EXIF', () async {
    final photos = HelpPhotos();
    await photos.add(
      (room) async =>
          [for (var i = 0; i < 5; i++) _photo('p$i')].take(room).toList(),
    );
    expect(photos.items, hasLength(helpPhotoMaxCount));
    expect(photos.full, isTrue);
    expect(photos.items.first.contentType, 'image/jpeg');
    expect(jpegHasExif(photos.items.first.bytes), isFalse);
    photos.removeAt(0);
    expect(photos.items, hasLength(2));
    expect(photos.full, isFalse);
  });

  test(
    'a file that is not a photo gives a plain reason, not an exception',
    () async {
      final photos = HelpPhotos();
      await photos.add(
        (_) async => [
          PickedPhoto(bytes: Uint8List.fromList([1, 2, 3]), name: 'x'),
        ],
      );
      expect(photos.items, isEmpty);
      expect(photos.problem, contains('not a photo'));
    },
  );
}
