// Release 2.1 feed and shell: reactions, impressions, photos, search, badges and the hide-on-scroll chrome.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _post({
  String id = 'p1',
  bool mine = false,
  String? myReaction,
  Map<String, int> reactions = const {},
  int? impressions,
  String body = 'Polity notes for today',
}) {
  final total = reactions.values.fold(0, (a, b) => a + b);
  return {
    'id': id,
    'kind': 'text',
    'body': body,
    'imageUrl': null,
    'images': const <Object>[],
    'trackCode': 'tnpsc-group-4',
    'author': {
      'id': mine ? 'me' : 'u2',
      'displayName': mine ? 'Me' : 'Kavi',
      'avatarId': null,
    },
    'likeCount': total,
    'reactions': {
      for (final r in Reaction.values) r.wire: reactions[r.wire] ?? 0,
    },
    'myReaction': myReaction,
    'impressions': impressions,
    'commentCount': 0,
    'repostCount': 0,
    'likedByMe': myReaction != null,
    'savedByMe': false,
    'repostedByMe': false,
    'isMine': mine,
    'createdAt': '2026-12-01T06:00:00.000Z',
    'repostOf': null,
  };
}

/// Only the feed calls used here are real; anything else fails loudly.
class _FakeApi implements HmApi {
  final calls = <String>[];
  Object? reactError;
  Object? uploadError;
  Object? putError;
  int uploads = 0;
  List<String> lastImageIds = const [];
  Map<String, dynamic> post = _post();

  @override
  Future<Map<String, dynamic>> feed(String tab, {String? cursor}) async => {
    'items': [post],
    'nextCursor': null,
    'imageUploads': true,
  };

  @override
  Future<Map<String, dynamic>> reactToPost(String id, String? type) async {
    calls.add('react:$id:$type');
    if (reactError != null) throw reactError!;
    final counts = <String, int>{?type: 1};
    return _post(id: id, myReaction: type, reactions: counts);
  }

  @override
  Future<void> recordPostViews(List<String> postIds) async =>
      calls.add('views:${postIds.join(',')}');

  @override
  Future<Map<String, dynamic>> createPostUpload({
    required String contentType,
    required int bytes,
    required int width,
    required int height,
  }) async {
    calls.add('ticket:$contentType:${width}x$height');
    if (uploadError != null) throw uploadError!;
    uploads++;
    return {
      'uploadId': '00000000-0000-7000-8000-00000000000$uploads',
      'uploadUrl': 'https://storage.test/upload/$uploads',
      'expiresAt': '2026-12-01T07:00:00.000Z',
    };
  }

  @override
  Future<void> putSignedUpload(String url, Uint8List bytes, String type) async {
    calls.add('put:$url');
    if (putError != null) throw putError!;
  }

  @override
  Future<Map<String, dynamic>> createPost(
    String kind,
    String body, {
    List<String> imageIds = const [],
  }) async {
    lastImageIds = imageIds;
    calls.add('post:$kind:$body:${imageIds.length}');
    return _post(id: 'new', mine: true, body: body);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _FakePicker implements PhotoPicker {
  _FakePicker(this.photos);
  final List<PickedPhoto> photos;
  @override
  bool get canUseCamera => false;
  @override
  Future<List<PickedPhoto>> pickFromGallery(int max) async =>
      photos.take(max).toList();
  @override
  Future<PickedPhoto?> takePhoto() async => null;
}

Uint8List _jpeg({int w = 40, int h = 30, bool exif = false}) {
  final image = img.Image(width: w, height: h)
    ..clear(img.ColorRgb8(200, 120, 40));
  if (exif) {
    image.exif.imageIfd['Make'] = img.IfdValueAscii('PhoneMaker');
    image.exif.imageIfd['Model'] = img.IfdValueAscii('Model X');
  }
  return img.encodeJpg(image);
}

Widget _app(
  Widget child, {
  List<Override> overrides = const [],
  bool reduceMotion = false,
}) => ProviderScope(
  key: UniqueKey(),
  retry: (_, _) => null,
  overrides: overrides,
  child: MaterialApp(
    theme: HmTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: child,
    ),
  ),
);

void main() {
  group('ReactionButton', () {
    Future<List<Reaction?>> pump(WidgetTester tester, {Reaction? mine}) async {
      final chosen = <Reaction?>[];
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Center(
              child: ReactionButton(mine: mine, total: 3, onReact: chosen.add),
            ),
          ),
        ),
      );
      return chosen;
    }

    testWidgets('a tap likes, and a tap on my reaction takes it back', (
      tester,
    ) async {
      var chosen = await pump(tester);
      await tester.tap(find.byKey(const Key('reaction-button')));
      expect(chosen, [Reaction.like]);

      chosen = await pump(tester, mine: Reaction.insightful);
      expect(find.text('Insightful'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reaction-button')));
      expect(chosen, [null]);
    });

    testWidgets(
      'long-press opens the six reactions; choosing one reports it and closes',
      (tester) async {
        final chosen = await pump(tester);
        expect(find.byKey(const Key('reaction-picker')), findsNothing);
        await tester.longPress(find.byKey(const Key('reaction-button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('reaction-picker')), findsOneWidget);
        for (final r in Reaction.values) {
          expect(find.byKey(Key('reaction-${r.wire}')), findsOneWidget);
        }
        await tester.tap(find.byKey(const Key('reaction-love')));
        await tester.pumpAndSettle();
        expect(chosen, [Reaction.love]);
        expect(find.byKey(const Key('reaction-picker')), findsNothing);
      },
    );

    testWidgets('choosing my current reaction in the picker removes it', (
      tester,
    ) async {
      final chosen = await pump(tester, mine: Reaction.sad);
      await tester.longPress(find.byKey(const Key('reaction-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reaction-sad')));
      await tester.pumpAndSettle();
      expect(chosen, [null]);
    });

    testWidgets('hovering with a mouse opens the picker; leaving closes it', (
      tester,
    ) async {
      await pump(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(
        tester.getCenter(find.byKey(const Key('reaction-button'))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const Key('reaction-picker')), findsNothing);
      await tester.pump(ReactionButton.hoverOpen);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reaction-picker')), findsOneWidget);
      await mouse.moveTo(const Offset(1, 1));
      await tester.pump(
        ReactionButton.hoverClose + const Duration(milliseconds: 50),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reaction-picker')), findsNothing);
    });

    testWidgets('Escape and a tap outside close the picker without choosing', (
      tester,
    ) async {
      final chosen = await pump(tester);
      await tester.longPress(find.byKey(const Key('reaction-button')));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reaction-picker')), findsNothing);

      await tester.longPress(find.byKey(const Key('reaction-button')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reaction-picker')), findsNothing);
      expect(chosen, isEmpty);
    });

    testWidgets(
      'screen readers hear the state and get a "Choose a reaction" action',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pump(tester, mine: Reaction.funny);
        final node = tester.getSemantics(
          find.byKey(const Key('reaction-button')),
        );
        expect(node.label, contains('Your reaction: Funny'));
        expect(node.getSemanticsData().customSemanticsActionIds, isNotEmpty);
        handle.dispose();
      },
    );

    testWidgets('the picker fits a narrow phone at 200% text', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(2),
              size: Size(320, 640),
            ),
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomLeft,
                child: ReactionButton(mine: null, total: 0, onReact: (_) {}),
              ),
            ),
          ),
        ),
      );
      await tester.longPress(find.byKey(const Key('reaction-button')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('reaction-picker')), findsOneWidget);
    });
  });

  group('PostCard', () {
    Future<_FakeApi> pumpCard(
      WidgetTester tester,
      Map<String, dynamic> json,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final api = _FakeApi()..post = json;
      await tester.pumpWidget(
        _app(
          Consumer(
            builder: (context, ref, _) {
              final s = ref.watch(feedControllerProvider(FeedTab.forYou));
              return Scaffold(
                body: ListView(
                  children: [for (final p in s.items) PostCard(post: p)],
                ),
              );
            },
          ),
          overrides: [hmApiProvider.overrideWithValue(api)],
        ),
      );
      await tester.pumpAndSettle();
      return api;
    }

    testWidgets('a reaction shows at once and settles on the server answer', (
      tester,
    ) async {
      final api = await pumpCard(tester, _post());
      await tester.longPress(find.byKey(const Key('reaction-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reaction-insightful')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('react:p1:insightful'));
      expect(find.text('Insightful'), findsOneWidget);
    });

    testWidgets('a failed reaction goes back and says why', (tester) async {
      final api = await pumpCard(tester, _post());
      api.reactError = const HmApiException(
        'FEED_RESTRICTED',
        'You can read posts but cannot post right now. See Help for details.',
        statusCode: 403,
      );
      await tester.tap(find.byKey(const Key('reaction-button')));
      await tester.pumpAndSettle();
      expect(find.text('React'), findsOneWidget);
      expect(find.textContaining('cannot post right now'), findsOneWidget);
    });

    testWidgets('impressions show only on my own post', (tester) async {
      await pumpCard(tester, _post(mine: true, impressions: 42));
      expect(find.text('Seen by 42'), findsOneWidget);
      await pumpCard(tester, _post(impressions: null, reactions: {'like': 2}));
      expect(find.textContaining('Seen by'), findsNothing);
    });

    testWidgets(
      'a post on screen for a second is reported once; my own posts never',
      (tester) async {
        final api = await pumpCard(tester, _post());
        await tester.pump(const Duration(milliseconds: 1100));
        await tester.pump(PostViewReporter.flushAfter);
        expect(api.calls.where((c) => c.startsWith('views:')), ['views:p1']);

        final mine = await pumpCard(tester, _post(mine: true, impressions: 3));
        await tester.pump(const Duration(seconds: 5));
        expect(mine.calls.where((c) => c.startsWith('views:')), isEmpty);
      },
    );
  });

  group('hide-on-scroll chrome', () {
    Widget shell({required bool enabled, bool reduceMotion = false}) => _app(
      Consumer(
        builder: (context, ref, _) {
          final visible = ref.watch(chromeVisibleProvider) || !enabled;
          return Scaffold(
            body: Column(
              children: [
                ChromeSlot(
                  key: const Key('top'),
                  visible: visible,
                  edge: VerticalDirection.up,
                  child: const SizedBox(height: 56, child: Text('Top bar')),
                ),
                Expanded(
                  child: HideChromeOnScroll(
                    enabled: enabled,
                    child: ListView.builder(
                      key: const Key('list'),
                      itemCount: 100,
                      itemBuilder: (_, i) =>
                          SizedBox(height: 80, child: Text('Row $i')),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: ChromeSlot(
              key: const Key('bottom'),
              visible: visible,
              edge: VerticalDirection.down,
              child: const SizedBox(height: 64, child: Text('Bottom bar')),
            ),
          );
        },
      ),
      reduceMotion: reduceMotion,
    );

    double height(WidgetTester tester, String key) =>
        tester.getSize(find.byKey(Key(key))).height;

    testWidgets(
      'scrolling down hides both bars; scrolling up brings them back',
      (tester) async {
        await tester.pumpWidget(shell(enabled: true));
        expect(height(tester, 'top'), 56);
        expect(height(tester, 'bottom'), 64);

        await tester.drag(find.byKey(const Key('list')), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(height(tester, 'top'), 0);
        expect(height(tester, 'bottom'), 0);

        await tester.drag(find.byKey(const Key('list')), const Offset(0, 120));
        await tester.pumpAndSettle();
        expect(height(tester, 'top'), 56);
        expect(height(tester, 'bottom'), 64);
      },
    );

    testWidgets('a tiny scroll does not toggle the bars', (tester) async {
      await tester.pumpWidget(shell(enabled: true));
      await tester.drag(find.byKey(const Key('list')), const Offset(0, -10));
      await tester.pumpAndSettle();
      expect(height(tester, 'top'), 56);
    });

    testWidgets('the bars come back at the top of the list', (tester) async {
      await tester.pumpWidget(shell(enabled: true));
      await tester.drag(find.byKey(const Key('list')), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.fling(
        find.byKey(const Key('list')),
        const Offset(0, 2000),
        4000,
      );
      await tester.pumpAndSettle();
      expect(height(tester, 'top'), 56);
    });

    testWidgets('on other tabs the bars stay fixed while content scrolls', (
      tester,
    ) async {
      await tester.pumpWidget(shell(enabled: false));
      await tester.drag(find.byKey(const Key('list')), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(height(tester, 'top'), 56);
      expect(height(tester, 'bottom'), 64);
    });

    testWidgets(
      'with reduced motion the bars switch at once (no animation frames)',
      (tester) async {
        await tester.pumpWidget(shell(enabled: true, reduceMotion: true));
        await tester.drag(find.byKey(const Key('list')), const Offset(0, -300));
        await tester.pump();
        await tester.pump();
        expect(height(tester, 'top'), 0);
        expect(tester.hasRunningAnimations, isFalse);
      },
    );

    testWidgets('hidden bars are left out of the semantics tree', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(shell(enabled: true));
      expect(find.semantics.byLabel('Top bar'), findsOneWidget);
      await tester.drag(find.byKey(const Key('list')), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Top bar'), findsNothing);
      handle.dispose();
    });
  });

  group('unread badges', () {
    testWidgets('red count, 99+ cap, hidden at 0, and a spoken label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const Scaffold(
            body: Row(
              children: [
                HmCountBadge(count: 0, child: Icon(Icons.chat)),
                HmCountBadge(count: 7, child: Icon(Icons.chat)),
                HmCountBadge(count: 140, child: Icon(Icons.chat)),
              ],
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('hm-count-badge')), findsNWidgets(2));
      expect(find.text('7'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(hmBadgeLabel('Alerts', 0), 'Alerts');
      expect(hmBadgeLabel('Alerts', 3), 'Alerts, 3 unread');
      expect(hmBadgeLabel('Chats', 100), 'Chats, more than 99 unread');
    });

    testWidgets('the bottom bar reads the Alerts count with the tab', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Scaffold(
            bottomNavigationBar: HmBottomNav(
              items: const [
                HmNavItem(label: 'Today', icon: Icons.wb_sunny_outlined),
                HmNavItem(
                  label: 'Alerts',
                  icon: Icons.notifications_none_rounded,
                  badgeCount: 5,
                ),
              ],
              currentIndex: 0,
              onSelect: (_) {},
            ),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Alerts, 5 unread, tab 2 of 2'),
        findsOneWidget,
      );
      handle.dispose();
    });

    test('counts parse from the endpoint', () {
      final b = BadgeCounts.fromJson({
        'alerts': 2,
        'chats': 100,
        'notifications': 1,
      });
      expect([b.alerts, b.chats, b.notifications], [2, 100, 1]);
    });
  });

  group('photos', () {
    test('preparing a photo removes EXIF and shrinks it to 1600 px', () {
      final source = _jpeg(w: 3200, h: 2000, exif: true);
      expect(jpegHasExif(source), isTrue);
      final out = preparePhotoSync(source);
      expect(jpegHasExif(out.bytes), isFalse);
      expect(out.width, 1600);
      expect(out.height, 1000);
      expect(out.contentType, 'image/jpeg');
      expect(out.bytes.length, lessThanOrEqualTo(postImageMaxBytes));
    });

    test('a file that is not a photo gets a plain reason', () {
      expect(
        () => preparePhotoSync(Uint8List.fromList(List.filled(64, 7))),
        throwsA(
          isA<PhotoProblem>().having(
            (e) => e.message,
            'message',
            contains('JPEG, PNG or WebP'),
          ),
        ),
      );
    });

    test('a PNG with transparency becomes a JPEG on white', () {
      final png = img.encodePng(
        img.Image(width: 10, height: 10, numChannels: 4),
      );
      final out = preparePhotoSync(png);
      final back = img.decodeJpg(out.bytes)!;
      expect(back.getPixel(5, 5).r, greaterThan(240));
    });

    testWidgets(
      'the composer uploads picked photos and posts their ids with an empty caption',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.5;
        addTearDown(tester.view.reset);
        final api = _FakeApi();
        final picker = _FakePicker([
          PickedPhoto(bytes: _jpeg(), name: 'a.jpg'),
          PickedPhoto(bytes: _jpeg(), name: 'b.jpg'),
        ]);
        await tester.pumpWidget(
          _app(
            const ComposerScreen(),
            overrides: [
              hmApiProvider.overrideWithValue(api),
              photoPickerProvider.overrideWithValue(picker),
              meProvider.overrideWith(() => _NoMe()),
            ],
          ),
        );
        await tester.pump();
        final post = find.byKey(const Key('composer-post'));
        expect(tester.widget<FilledButton>(post).onPressed, isNull);

        await tester.tap(find.byKey(const Key('composer-add-photo')));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)),
        );
        await tester.pumpAndSettle();
        expect(api.calls.where((c) => c.startsWith('put:')), hasLength(2));
        expect(tester.widget<FilledButton>(post).onPressed, isNotNull);

        await tester.tap(post);
        await tester.pumpAndSettle();
        expect(api.lastImageIds, hasLength(2));
        expect(api.calls.last, 'post:text::2');
      },
    );

    testWidgets('a failed upload shows Retry and blocks Post until it works', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final api = _FakeApi()..putError = HmApiException.network();
      await tester.pumpWidget(
        _app(
          const ComposerScreen(),
          overrides: [
            hmApiProvider.overrideWithValue(api),
            photoPickerProvider.overrideWithValue(
              _FakePicker([PickedPhoto(bytes: _jpeg(), name: 'a.jpg')]),
            ),
            meProvider.overrideWith(() => _NoMe()),
          ],
        ),
      );
      await tester.tap(find.byKey(const Key('composer-add-photo')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('composer-photo-retry-0')), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('composer-post')))
            .onPressed,
        isNull,
      );

      api.putError = null;
      await tester.tap(find.byKey(const Key('composer-photo-retry-0')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('composer-photo-retry-0')), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('composer-post')))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets(
      'when the server has photos switched off, the composer says so and keeps text posting',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.5;
        addTearDown(tester.view.reset);
        final api = _FakeApi()
          ..uploadError = const HmApiException(
            'IMAGE_UPLOADS_DISABLED',
            'Photo posts are switched off for now. You can still post text.',
            statusCode: 503,
          );
        await tester.pumpWidget(
          _app(
            const ComposerScreen(),
            overrides: [
              hmApiProvider.overrideWithValue(api),
              photoPickerProvider.overrideWithValue(
                _FakePicker([PickedPhoto(bytes: _jpeg(), name: 'a.jpg')]),
              ),
              meProvider.overrideWith(() => _NoMe()),
            ],
          ),
        );
        await tester.tap(find.byKey(const Key('composer-add-photo')));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('composer-photos-off')), findsOneWidget);
        expect(find.byKey(const Key('composer-add-photo')), findsNothing);
        await tester.enterText(
          find.byKey(const Key('composer-body')),
          'Text still works',
        );
        await tester.pump();
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('composer-post')))
              .onPressed,
          isNotNull,
        );
      },
    );
  });

  group('model and reporter', () {
    test('changing a reaction moves the counts without changing the total', () {
      final p = PostView.fromJson(
        _post(myReaction: 'like', reactions: {'like': 2, 'sad': 1}),
      );
      final q = p.withReaction(Reaction.sad);
      expect(q.likeCount, 3);
      expect(q.reactions[Reaction.like], 1);
      expect(q.reactions[Reaction.sad], 2);
      expect(q.topReactions.first, Reaction.sad);
      final r = q.withReaction(null);
      expect(r.likeCount, 2);
      expect(r.myReaction, isNull);
    });

    test('older servers without reactions still show likes', () {
      final j = _post()
        ..remove('reactions')
        ..remove('myReaction')
        ..['likeCount'] = 4
        ..['likedByMe'] = true;
      final p = PostView.fromJson(j);
      expect(p.myReaction, Reaction.like);
      expect(p.reactions[Reaction.like], 4);
    });

    test(
      'the reporter batches, sends each post once a day, skips mine, and stops on a refusal',
      () async {
        final sent = <List<String>>[];
        var refuse = false;
        var day = DateTime(2026, 12, 1, 9);
        final r = PostViewReporter((ids) async {
          if (refuse) {
            throw const HmApiException(
              'MINOR_RESTRICTED',
              'Not available.',
              statusCode: 403,
            );
          }
          sent.add(ids);
        }, now: () => day);
        final a = PostView.fromJson(_post(id: 'a'));
        final b = PostView.fromJson(_post(id: 'b'));
        final own = PostView.fromJson(_post(id: 'own', mine: true));
        r
          ..seen(a)
          ..seen(a)
          ..seen(b)
          ..seen(own);
        await r.flush();
        expect(sent, [
          ['a', 'b'],
        ]);
        r.seen(a);
        await r.flush();
        expect(sent, hasLength(1));
        day = DateTime(2026, 12, 2, 9);
        r.seen(a);
        refuse = true;
        await r.flush();
        expect(r.stopped, isTrue);
        r.seen(b);
        await r.flush();
        expect(sent, hasLength(1));
        r.dispose();
      },
    );
  });
}

class _NoMe extends MeController {
  @override
  Future<MeInfo> build() => Completer<MeInfo>().future;
}
