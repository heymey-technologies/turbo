import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

/// Sticker checklist goldens (D-2026-11-30-10): passed and waiting for the post, and all done with the code,
/// in light and dark at 100% and 200% text.
/// Regenerate with: flutter test --update-goldens test/expo_checklist_golden_test.dart
class _Repo implements ExpoRepository {
  _Repo(this.list);

  final ExpoChecklist list;

  @override
  Future<ExpoChecklist> checklist() async => list;

  @override
  Future<ExpoChecklist> shareResult({
    String? line,
    required String idempotencyKey,
  }) async => list;

  @override
  Future<ExpoChallenge> fetchChallenge() => throw UnimplementedError();

  @override
  Future<ExpoResult> submit(
    String challengeId,
    List<ExpoAnswer> answers, {
    required String idempotencyKey,
    int leftApp = 0,
    int screenCaptures = 0,
  }) => throw UnimplementedError();

  @override
  Future<StickerCode> myStickerCode() async =>
      StickerCode(code: list.stickerCode, redeemed: list.redeemed);

  @override
  String newIdempotencyKey() => 'k';
}

const _passed = ExpoChecklist(
  challengeDone: true,
  challengeDetail: 'Passed with 8/10.',
  postDone: false,
  postDetail: 'Share your result, or post about your study.',
  score: 8,
  total: 10,
  shareText:
      'I scored 8/10 in the HeyMey Expo Challenge at CODISSIA. '
      'Preparing for TNPSC Group 4.',
);

const _done = ExpoChecklist(
  challengeDone: true,
  challengeDetail: 'Passed with 8/10.',
  postDone: true,
  postDetail: 'Posted on your feed.',
  score: 8,
  total: 10,
  postBody:
      'I scored 8/10 in the HeyMey Expo Challenge at CODISSIA. '
      'Preparing for TNPSC Group 4.',
  stickerCode: 'HM-7K2Q',
);

void main() {
  final cases = [('passed', _passed), ('done', _done)];
  final themes = [('light', HmTheme.light()), ('dark', HmTheme.dark())];

  for (final (name, list) in cases) {
    for (final (themeName, theme) in themes) {
      for (final scale in [1.0, 2.0]) {
        final tag = scale == 1 ? themeName : '${themeName}_large_text';
        testWidgets('expo checklist $name golden ($tag)', (tester) async {
          tester.view.physicalSize = Size(412, scale == 1 ? 915 : 2400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final h = Harness(
            extra: [expoRepositoryProvider.overrideWithValue(_Repo(list))],
          );
          await tester.pumpWidget(
            h.app(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: const ExpoChecklistScreen(),
                ),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(ExpoChecklistScreen),
            matchesGoldenFile('goldens/expo_checklist_${name}_$tag.png'),
          );
        });
      }
    }
  }
}
