// r30: followers and following sit next to the level on my own profile card.
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('compact counts read as a sentence and still open their lists', (
    tester,
  ) async {
    var opened = '';
    await tester.pumpWidget(
      MaterialApp(
        theme: HmTheme.light(),
        home: Scaffold(
          body: FollowCounts(
            compact: true,
            followers: 12,
            following: 3,
            onOpenFollowers: () => opened = 'followers',
            onOpenFollowing: () => opened = 'following',
          ),
        ),
      ),
    );
    expect(
      find.textContaining('12 followers', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('3 following', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('count-following')));
    expect(opened, 'following');
  });
}
