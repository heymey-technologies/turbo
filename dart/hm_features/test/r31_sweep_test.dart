import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/src/feed/domain/feed_models.dart' show PersonView;
import 'package:hm_features/src/social/application/direct_providers.dart';
import 'package:hm_features/src/social/domain/social_models.dart';
import 'package:hm_features/src/social/presentation/follow_requests_strip.dart';
import 'package:hm_features/src/feed/application/share_to_chat.dart';
import 'package:hm_features/src/feed/presentation/share_sheet.dart';
import 'package:hm_features/src/pyq_vault/presentation/request_paper_sheet.dart';

class _Repo implements ShareToChatRepository {
  _Repo(this.list);
  final List<ShareTarget> list;
  final sent = <String>[];
  @override
  Future<List<ShareTarget>> targets() async => list;
  @override
  Future<void> send(ShareTarget t, ShareObject o, {String? note}) async =>
      sent.add('${t.id}:${o.id}');
}

Widget _wrap(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: HmTheme.light(),
        home: Scaffold(body: child),
      ),
    );

void main() {
  followStripTests();
  testWidgets('share sheet sends to a squad and offers Open chat', (t) async {
    final repo = _Repo(const [
      ShareTarget(id: 's1', name: 'Group 4 squad', isSquad: true),
    ]);
    await t.pumpWidget(
      _wrap(
        const ShareSheet(
          object: ShareObject(kind: 'post', id: 'p1', title: 'A post'),
        ),
        overrides: [shareToChatRepositoryProvider.overrideWithValue(repo)],
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(repo.sent, ['s1:p1']);
    expect(find.byKey(const Key('share-open-s1')), findsOneWidget);
  });

  testWidgets('request paper card opens the form and asks for a paper', (
    t,
  ) async {
    await t.pumpWidget(_wrap(const RequestPaperCard(examCode: 'TNPSC_G4')));
    await t.tap(find.byKey(const Key('request-paper-open')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('request-paper-send')));
    await t.pumpAndSettle();
    expect(find.textContaining('Say which exam'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });
}

void followStripTests() {
  testWidgets('Activity shows follow requests with Accept and Reject on top', (
    t,
  ) async {
    await t.pumpWidget(
      _wrap(
        const FollowRequestsStrip(),
        overrides: [
          followRequestsProvider.overrideWith(
            (ref) async => const [
              FollowRowView(
                person: PersonView(id: 'u1', name: 'Asha K'),
                followedByMe: false,
                isMe: false,
              ),
            ],
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Follow requests'), findsOneWidget);
    expect(find.byKey(const Key('strip-accept-u1')), findsOneWidget);
    expect(find.byKey(const Key('strip-reject-u1')), findsOneWidget);
  });

  testWidgets('Activity strip is empty when nobody is waiting', (t) async {
    await t.pumpWidget(
      _wrap(
        const FollowRequestsStrip(),
        overrides: [
          followRequestsProvider.overrideWith((ref) async => const []),
        ],
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Follow requests'), findsNothing);
  });
}
