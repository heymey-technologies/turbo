import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';

const _user = '0199f5a0-0000-7000-8000-000000000001';

Map<String, dynamic> _sub() => {
  'plan': 'free',
  'proUntil': null,
  'addonUntil': null,
  'sparks': 100,
  'purchases': <Object>[],
  'preDebitNotice': '',
  'autopay': <Object>[],
};

class _FakeApi implements HmApi {
  final calls = <String>[];
  String status = 'paid';

  @override
  Future<Map<String, dynamic>> mySubscription() async => _sub();

  @override
  Future<Map<String, dynamic>> verifyPlayPurchase({
    required String productId,
    required String purchaseToken,
  }) async {
    calls.add('play:$productId:$purchaseToken');
    return {'status': status, 'subscription': _sub()};
  }

  @override
  Future<Map<String, dynamic>> createOrder(String productId) async {
    calls.add('razorpay:$productId');
    throw StateError('the Play build must never open Razorpay');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _FakePlay implements PlayBillingPort {
  final bought = <String>[];
  final finished = <String>[];
  final stream = StreamController<PlayPurchase>.broadcast();
  bool pending = false;

  @override
  Future<PlayPurchase> buy(
    String productId, {
    required String accountId,
  }) async {
    bought.add('$productId:$accountId');
    return PlayPurchase(
      productId: productId,
      purchaseToken: 'tok-$productId',
      pending: pending,
    );
  }

  @override
  Stream<PlayPurchase> get delivered => stream.stream;

  @override
  Future<void> resync() async {}

  @override
  Future<void> finish(PlayPurchase purchase) async =>
      finished.add(purchase.purchaseToken);
}

class _Me extends MeController {
  @override
  Future<MeInfo> build() async => const MeInfo(
    id: _user,
    email: 'a@example.test',
    calmMode: false,
    roles: [],
  );
}

const _sparks = ProductView(
  id: 'sparks_100',
  kind: 'sparks',
  title: '100 Sparks',
  description: 'Cosmetic only.',
  pricePaise: 2900,
  sparks: 100,
);

ProviderContainer _container({
  required Distribution distribution,
  required bool playBilling,
  required _FakeApi api,
  required _FakePlay play,
}) => ProviderContainer(
  overrides: [
    distributionProvider.overrideWithValue(distribution),
    playBillingEnabledProvider.overrideWithValue(playBilling),
    hmApiProvider.overrideWithValue(api),
    playBillingProvider.overrideWithValue(play),
    meProvider.overrideWith(_Me.new),
  ],
);

void main() {
  test(
    'distribution comes from the build define; anything but play is sideload',
    () {
      expect(distributionFrom('play'), Distribution.play);
      expect(distributionFrom(''), Distribution.sideload);
      expect(distributionFrom('sideload'), Distribution.sideload);
    },
  );

  test(
    'Play build buys through Play Billing, the server grants, then Play is told',
    () async {
      final api = _FakeApi();
      final play = _FakePlay();
      final c = _container(
        distribution: Distribution.play,
        playBilling: true,
        api: api,
        play: play,
      );
      addTearDown(c.dispose);
      final out = await c.read(buyControllerProvider.notifier).buy(_sparks);
      expect(out, isA<BuyPaid>());
      expect(play.bought, ['sparks_100:$_user']);
      expect(api.calls, ['play:sparks_100:tok-sparks_100']);
      expect(play.finished, ['tok-sparks_100']);
    },
  );

  test(
    'Play build sells nothing while Play Billing is off, and never opens Razorpay',
    () async {
      final api = _FakeApi();
      final play = _FakePlay();
      final c = _container(
        distribution: Distribution.play,
        playBilling: false,
        api: api,
        play: play,
      );
      addTearDown(c.dispose);
      final out = await c.read(buyControllerProvider.notifier).buy(_sparks);
      expect(out, isA<BuyFailed>());
      expect(api.calls, isEmpty);
      expect(play.bought, isEmpty);
    },
  );

  test('Play build refuses auto-renew plans before opening Play', () async {
    final api = _FakeApi();
    final play = _FakePlay();
    final c = _container(
      distribution: Distribution.play,
      playBilling: true,
      api: api,
      play: play,
    );
    addTearDown(c.dispose);
    const sub = ProductView(
      id: 'pro_sub_1m',
      kind: 'pro_sub',
      title: 'Pro monthly',
      description: '',
      pricePaise: 14900,
      recurring: true,
    );
    expect(
      await c.read(buyControllerProvider.notifier).buy(sub),
      isA<BuyFailed>(),
    );
    expect(play.bought, isEmpty);
  });

  test(
    'a pending Play payment is not sent to the server until Play delivers it',
    () async {
      final api = _FakeApi();
      final play = _FakePlay()..pending = true;
      final c = _container(
        distribution: Distribution.play,
        playBilling: true,
        api: api,
        play: play,
      );
      addTearDown(c.dispose);
      final out = await c.read(buyControllerProvider.notifier).buy(_sparks);
      expect(out, isA<BuyCancelled>());
      expect(api.calls, isEmpty);
      play.stream.add(
        const PlayPurchase(
          productId: 'sparks_100',
          purchaseToken: 'late',
          pending: false,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(api.calls, ['play:sparks_100:late']);
      expect(play.finished, ['late']);
    },
  );

  test(
    'Play build updates through Google Play; sideload opens the APK link',
    () async {
      final opened = <String>[];
      final opener = _Opener(opened);
      const u = AppUpdate(
        level: UpdateLevel.soft,
        currentVersion: '0.1.0',
        currentBuild: 481000,
        latestVersion: '0.1.0',
        latestBuild: 482000,
        notes: '',
        downloadUrl: 'https://dl.heymey.app/heymey.apk',
      );
      final side = ProviderContainer(
        overrides: [
          distributionProvider.overrideWithValue(Distribution.sideload),
          linkOpenerProvider.overrideWithValue(opener),
        ],
      );
      addTearDown(side.dispose);
      await side.read(updateInstallerProvider)(u);
      expect(opened, ['https://dl.heymey.app/heymey.apk']);

      // In a test there is no Play Store, so Play's update screen fails and the listing opens instead of an APK.
      final play = ProviderContainer(
        overrides: [
          distributionProvider.overrideWithValue(Distribution.play),
          linkOpenerProvider.overrideWithValue(opener),
        ],
      );
      addTearDown(play.dispose);
      await play.read(updateInstallerProvider)(u);
      expect(opened.last, playListingUrl);
    },
  );
}

class _Opener implements LinkOpener {
  _Opener(this.opened);
  final List<String> opened;

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}
