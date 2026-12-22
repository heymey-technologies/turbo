import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_data/hm_data.dart';

final _cacheProvider = NotifierProvider<_Cache, int>(_Cache.new);

class _Cache extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

void main() {
  testWidgets('sign-out wipes phone data and drops every cached provider', (
    tester,
  ) async {
    final outbox = MemoryOutboxStore();
    await outbox.add(
      NewOutboxEntry(
        clientActionId: 'x',
        kind: 'lesson_complete',
        payloadJson: '{}',
        clientAt: DateTime.utc(2026),
        userId: 'user-a',
      ),
    );
    final wiper = UserDataWiper(
      outbox: outbox,
      topicStates: MemoryTopicStateStore(),
      mockAnswers: MemoryMockAnswerStore(),
    );
    late WidgetRef captured;
    await tester.pumpWidget(
      UserScope(
        overrides: [
          userDataWiperProvider.overrideWithValue(wiper),
          secureKeyValueProvider.overrideWithValue(MemoryKeyValue()),
          tokenStoreProvider.overrideWithValue(
            MemoryTokenStore(
              StoredTokens(
                accessToken: 'a',
                refreshToken: 'r-0123456789012345678',
                accessTokenExpiresAt: DateTime.utc(2030),
              ),
            ),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            captured = ref;
            return Directionality(
              textDirection: TextDirection.ltr,
              child: Text('cache ${ref.watch(_cacheProvider)}'),
            );
          },
        ),
      ),
    );
    await tester.pump();
    expect(captured.read(sessionProvider), SessionStatus.signedIn);
    captured.read(_cacheProvider.notifier).bump();
    await tester.pump();
    expect(find.text('cache 1'), findsOneWidget);

    captured.read(sessionProvider.notifier).markSignedOut();
    await tester.pumpAndSettle();

    expect(await outbox.pendingCount(), 0);
    expect(find.text('cache 0'), findsOneWidget);
  });
}
