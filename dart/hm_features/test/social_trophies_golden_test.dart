@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

/// r22 goldens: followers list, inbox and trophies, in light and dark at 100% and 200% text.
/// The people and trophies below are layout fixtures only. Regenerate on Linux (CI renders there):
/// flutter test --update-goldens --tags golden test/social_trophies_golden_test.dart
void main() {
  final themes = [('light', HmTheme.light()), ('dark', HmTheme.dark())];
  const scales = [(1.0, ''), (2.0, '_200')];

  final people = FollowListState(
    items: [
      for (final (id, name, track, following) in [
        ('a', 'Kavi', 'tnpsc-group-4', false),
        ('b', 'Arun Kumar', 'ssc-cgl', true),
        ('c', 'A learner with a long display name', null, false),
      ])
        FollowRowView.fromJson({
          'id': id,
          'displayName': name,
          'avatarId': null,
          'avatarKey': null,
          'trackCode': track,
          'followedByMe': following,
          'isMe': false,
        }),
    ],
  );

  final notices = [
    NoticeView.fromJson({
      'id': 'n1',
      'kind': 'new_follower',
      'actorId': 'a',
      'title': 'New follower',
      'body': 'Kavi started following you.',
      'createdAt': '2026-12-02T06:00:00.000Z',
      'read': false,
    }),
    NoticeView.fromJson({
      'id': 'n2',
      'kind': 'new_follower',
      'actorId': 'b',
      'title': 'New follower',
      'body': 'Arun Kumar started following you.',
      'createdAt': '2026-12-01T06:00:00.000Z',
      'read': true,
    }),
  ];

  final trophies = TrophyListView.fromJson({
    'items': [
      {
        'code': 'first_lamp',
        'title': 'First lamp lit',
        'description': 'You lit your first lamp on the Study Map.',
        'hint': 'Pass a Lit check on any topic.',
        'tier': 'bronze',
        'rewardPoints': 10,
        'progress': {'current': 1, 'target': 1},
        'unlockedAt': '2026-12-01T06:00:00.000Z',
        'celebrated': true,
      },
      {
        'code': 'lamps_10',
        'title': 'Ten lamps lit',
        'description': 'Ten lamps are lit on your Study Map.',
        'hint': 'Light ten topics.',
        'tier': 'silver',
        'rewardPoints': 25,
        'progress': {'current': 3, 'target': 10},
        'unlockedAt': null,
        'celebrated': false,
      },
      {
        'code': 'followers_50',
        'title': 'Fifty followers',
        'description': 'Fifty learners follow you.',
        'hint': 'Share useful posts. Learners choose to follow you.',
        'tier': 'gold',
        'rewardPoints': 50,
        'progress': {'current': 4, 'target': 50},
        'unlockedAt': null,
        'celebrated': false,
      },
      {
        'code': 'expo_challenge',
        'title': 'Expo Challenge finished',
        'description': 'You finished the Expo Challenge.',
        'hint': 'Finish the Expo Challenge at the stall.',
        'tier': 'bronze',
        'rewardPoints': 0,
        'progress': null,
        'unlockedAt': null,
        'celebrated': false,
      },
    ],
  });

  final screens = <(String, Size, Widget Function())>[
    (
      'followers',
      const Size(412, 700),
      () => Scaffold(
        appBar: AppBar(title: const Text('Followers')),
        body: FollowListBody(
          kind: FollowKind.followers,
          state: people,
          onToggle: (_) {},
          onOpen: (_) {},
        ),
      ),
    ),
    (
      'followers_empty',
      const Size(412, 700),
      () => Scaffold(
        appBar: AppBar(title: const Text('Followers')),
        body: FollowListBody(
          kind: FollowKind.followers,
          state: const FollowListState(),
          onToggle: (_) {},
          onOpen: (_) {},
        ),
      ),
    ),
    (
      'notices',
      const Size(412, 500),
      () => Scaffold(
        appBar: AppBar(title: const Text('Activity')),
        body: NoticesBody(
          items: notices,
          now: DateTime.utc(2026, 12, 2, 7),
          onOpen: (_) {},
        ),
      ),
    ),
    (
      'trophies',
      const Size(412, 1100),
      () => Scaffold(
        appBar: AppBar(title: const Text('Trophies')),
        body: TrophiesBody(list: trophies),
      ),
    ),
  ];

  for (final (screen, size, build) in screens) {
    for (final (name, theme) in themes) {
      for (final (scale, suffix) in scales) {
        testWidgets('$screen golden ($name$suffix)', (tester) async {
          tester.view.physicalSize = Size(
            size.width,
            size.height * (scale > 1 ? 1.8 : 1),
          );
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final h = Harness();
          await tester.pumpWidget(
            h.app(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: ProviderScope(
                    overrides: [
                      publicProfileProvider.overrideWith(
                        (ref, id) async => ProfileView.fromJson({
                          'id': id,
                          'displayName': 'Asha',
                        }),
                      ),
                    ],
                    child: build(),
                  ),
                ),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/r22_${screen}_$name$suffix.png'),
          );
        });
      }
    }
  }
}
