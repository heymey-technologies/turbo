// r30: one follow state per person, shared by every screen; avatar fallbacks never show a question mark.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

class _Api implements HmApi {
  Completer<Map<String, dynamic>>? pending;
  Object? error;
  String answer = 'following';

  @override
  Future<Map<String, dynamic>> follow(String userId, bool on) async {
    if (error != null) throw error!;
    if (pending != null) return pending!.future;
    return {'followState': on ? answer : 'none'};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProviderContainer _container(_Api api) {
  final c = ProviderContainer(
    overrides: [hmApiProvider.overrideWithValue(api)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('Follow shows Following at once, before the server answers', () async {
    final api = _Api()..pending = Completer();
    final c = _container(api);
    final future = c
        .read(followStatesProvider.notifier)
        .toggle('u1', FollowState.none);
    expect(c.read(followStatesProvider)['u1'], FollowState.following);
    api.pending!.complete({'followState': 'requested'});
    expect(await future, FollowState.requested);
    expect(c.read(followStatesProvider)['u1'], FollowState.requested);
  });

  test('a private account answers Requested and everyone sees it', () async {
    final api = _Api()..answer = 'requested';
    final c = _container(api);
    await c.read(followStatesProvider.notifier).toggle('u1', FollowState.none);
    final n = c.read(followStatesProvider.notifier);
    expect(n.of('u1', FollowState.none), FollowState.requested);
    expect(n.of('u2', FollowState.none), FollowState.none);
  });

  test('a failed request rolls back and rethrows', () async {
    final api = _Api()..error = StateError('offline');
    final c = _container(api);
    final n = c.read(followStatesProvider.notifier);
    await expectLater(n.toggle('u1', FollowState.none), throwsStateError);
    expect(c.read(followStatesProvider)['u1'], FollowState.none);
    expect(n.isBusy('u1'), isFalse);
  });

  test('tapping Following takes the follow back', () async {
    final c = _container(_Api());
    final n = c.read(followStatesProvider.notifier);
    expect(await n.toggle('u1', FollowState.following), FollowState.none);
  });

  test('avatar initials are never a question mark', () {
    expect(HmAvatar.initials('  '), 'H');
    expect(HmAvatar.initials(''), 'H');
    expect(HmAvatar.initials('Asha K'), 'AK');
    expect(HmAvatar.tileColour('Asha'), HmAvatar.tileColour('Asha'));
  });
}
