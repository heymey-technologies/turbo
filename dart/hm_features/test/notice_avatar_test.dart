// Follow notices show the person's avatar, with their initial as the fallback, instead of a generic icon.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

NoticeView _notice(String kind, {String? actor = 'u1', String? avatar}) =>
    NoticeView.fromJson({
      'id': 'n1',
      'kind': kind,
      'actorId': actor,
      'actorAvatarKey': avatar,
      'title': 'Asha',
      'body': 'Asha accepted your follow request.',
      'createdAt': '2026-12-05T06:00:00.000Z',
      'read': false,
      'route': null,
      'count': 1,
    });

Widget _tile(NoticeView n) => ProviderScope(
  child: MaterialApp(
    theme: HmTheme.light(),
    home: Scaffold(
      body: NoticeTile(notice: n, now: DateTime.utc(2026, 12, 5, 8)),
    ),
  ),
);

void main() {
  test('the model reads the actor avatar seed', () {
    expect(
      _notice('follow_accepted', avatar: 'seed-1').actorAvatarKey,
      'seed-1',
    );
    expect(_notice('follow_accepted').actorAvatarKey, isNull);
  });

  testWidgets('a follow notice shows the person, not the generic icon', (
    t,
  ) async {
    await t.pumpWidget(_tile(_notice('follow_accepted', avatar: 'seed-1')));
    expect(find.byKey(const Key('notice-avatar-n1')), findsOneWidget);
    expect(find.byIcon(Icons.person_add_alt_1_rounded), findsNothing);
  });

  testWidgets('without an avatar seed the avatar still shows (initial)', (
    t,
  ) async {
    await t.pumpWidget(_tile(_notice('follow_accepted')));
    expect(find.byKey(const Key('notice-avatar-n1')), findsOneWidget);
  });

  testWidgets('other notices keep their kind icon', (t) async {
    await t.pumpWidget(_tile(_notice('post_reaction')));
    expect(find.byKey(const Key('notice-avatar-n1')), findsNothing);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
  });
}
