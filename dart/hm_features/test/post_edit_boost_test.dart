// r30: the edited mark, the Boosted label and the Boost offer.
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';

Map<String, dynamic> _post({String? editedAt, bool boosted = false}) => {
  'id': 'p1',
  'kind': 'text',
  'body': 'hello',
  'author': {'id': 'u1', 'displayName': 'Asha'},
  'createdAt': '2026-12-04T08:00:00.000Z',
  'editedAt': editedAt,
  'boosted': boosted,
  'isMine': true,
};

void main() {
  test('a post that was never edited has no edited mark', () {
    final p = PostView.fromJson(_post());
    expect(p.editedAt, isNull);
    expect(p.boosted, isFalse);
  });

  test('an edited and boosted post carries both', () {
    final p = PostView.fromJson(
      _post(editedAt: '2026-12-04T09:00:00.000Z', boosted: true),
    );
    expect(p.editedAt, isNotNull);
    expect(p.boosted, isTrue);
  });

  test('copyWith keeps the edit mark and swaps the text', () {
    final p = PostView.fromJson(_post(editedAt: '2026-12-04T09:00:00.000Z'));
    final q = p.copyWith(body: 'new words');
    expect(q.body, 'new words');
    expect(q.editedAt, p.editedAt);
  });

  test('Boost is only affordable with enough Sparks', () {
    final on = BoostOfferView.fromJson({
      'enabled': true,
      'costSparks': 50,
      'hours': 24,
      'balance': 49,
    });
    expect(on.affordable, isFalse);
    expect(BoostOfferView.off.enabled, isFalse);
  });
}
