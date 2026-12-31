// R22: unverified questions carry the label "Practice set, not official"; verified ones stay plain.
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';

void main() {
  test('an unverified question is labelled', () {
    final s = sourceFromJson({
      'citation': 'HeyMey original question',
      'url': null,
      'pyq': null,
      'unverified': true,
    });
    expect(s.line, 'HeyMey original question · Practice set, not official');
  });

  test('a verified question has no label', () {
    final s = sourceFromJson({
      'citation': 'Constitution of India',
      'url': null,
      'pyq': null,
    });
    expect(s.line, 'Constitution of India');
  });

  test(
    'an unverified past-paper question keeps its paper line and the label',
    () {
      final s = sourceFromJson({
        'citation': 'x',
        'url': null,
        'pyq': {
          'examCode': 'ssc-cgl',
          'year': 2024,
          'questionNumber': 5,
          'paperCode': null,
        },
        'unverified': true,
      });
      expect(
        s.line,
        'SSC-CGL 2024, Q 5 · Auto-checked from the official paper',
      );
    },
  );
}
