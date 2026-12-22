import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';

void main() {
  test('first Lit check story has two short steps', () {
    expect(Stories.litCheck.length, 2);
    for (final s in Stories.litCheck) {
      expect(s.title.isNotEmpty && s.body.isNotEmpty, isTrue);
    }
  });
}
