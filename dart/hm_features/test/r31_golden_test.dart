@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/src/feed/application/share_to_chat.dart';
import 'package:hm_features/src/feed/domain/feed_models.dart' show PersonView;
import 'package:hm_features/src/feed/presentation/share_sheet.dart';
import 'package:hm_features/src/pyq_vault/presentation/request_paper_sheet.dart';
import 'package:hm_features/src/social/application/direct_providers.dart';
import 'package:hm_features/src/social/domain/social_models.dart';
import 'package:hm_features/src/social/presentation/follow_requests_strip.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

class _Repo implements ShareToChatRepository {
  @override
  Future<List<ShareTarget>> targets() async => const [
    ShareTarget(
      id: 's1',
      name: 'Group 4 study squad with a long name',
      isSquad: true,
    ),
    ShareTarget(id: 'd1', name: 'Kavi', isSquad: false),
  ];
  @override
  Future<void> send(ShareTarget t, ShareObject o, {String? note}) async {}
}

/// R31 goldens at 100% and 200% text, light and dark. Layout fixtures only. Generate on Linux:
/// flutter test --update-goldens --tags golden test/r31_golden_test.dart
void main() {
  final themes = [('light', HmTheme.light()), ('dark', HmTheme.dark())];
  const scales = [(1.0, ''), (2.0, '_200')];
  final screens = <(String, Widget, List<Override>)>[
    (
      'request_paper',
      const Padding(
        padding: EdgeInsets.all(16),
        child: RequestPaperCard(examCode: 'TNPSC_G4'),
      ),
      const [],
    ),
    (
      'follow_strip',
      const SingleChildScrollView(child: FollowRequestsStrip()),
      [
        followRequestsProvider.overrideWith(
          (ref) async => const [
            FollowRowView(
              person: PersonView(id: 'a', name: 'Asha K'),
              followedByMe: false,
              isMe: false,
            ),
            FollowRowView(
              person: PersonView(
                id: 'b',
                name: 'A learner with a long display name',
              ),
              followedByMe: false,
              isMe: false,
            ),
          ],
        ),
      ],
    ),
    (
      'share_sheet',
      const ShareSheet(
        object: ShareObject(kind: 'post', id: 'p1', title: 'A post'),
      ),
      [shareToChatRepositoryProvider.overrideWithValue(_Repo())],
    ),
  ];
  for (final (screen, widget, overrides) in screens) {
    for (final (name, theme) in themes) {
      for (final (scale, suffix) in scales) {
        testWidgets('$screen golden ($name$suffix)', (tester) async {
          tester.view.physicalSize = Size(412, scale > 1 ? 1200 : 700);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            Harness().app(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: ProviderScope(
                    overrides: overrides,
                    child: Scaffold(body: widget),
                  ),
                ),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'no overflow');
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/r31_${screen}_$name$suffix.png'),
          );
        });
      }
    }
  }
}
