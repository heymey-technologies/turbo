// r29: the merged chat list filters (All, Unread, Drafts, Squads, People) and search.
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/hm_features.dart';

DirectChatView _chat(
  String id,
  String name, {
  int unread = 0,
  String? body,
  String at = '2026-12-02T06:00:00.000Z',
}) => DirectChatView.fromJson({
  'chatId': id,
  'person': {
    'id': 'u-$id',
    'displayName': name,
    'avatarKey': null,
    'followedByMe': true,
    'isMe': false,
  },
  'muted': false,
  'disappearSeconds': 604800,
  'unread': unread,
  'last': body == null
      ? null
      : {
          'id': 'm-$id',
          'body': body,
          'hidden': false,
          'mine': false,
          'createdAt': at,
        },
});

void main() {
  final people = [
    _chat('a', 'Asha', unread: 2, body: 'see you at the mock'),
    _chat('b', 'Bala', body: 'thanks', at: '2026-12-03T06:00:00.000Z'),
  ];

  List<String> names(
    ChatFilter f, {
    String q = '',
    Map<String, String> drafts = const {},
  }) => [
    for (final e in filterChats(
      squads: const [],
      people: people,
      filter: f,
      query: q,
      drafts: drafts,
    ))
      e.name,
  ];

  test(
    'newest chat first',
    () => expect(names(ChatFilter.all), ['Bala', 'Asha']),
  );
  test(
    'unread keeps only chats with unread messages',
    () => expect(names(ChatFilter.unread), ['Asha']),
  );
  test(
    'drafts keeps only chats with a saved draft',
    () => expect(names(ChatFilter.drafts, drafts: {'b': 'hi'}), ['Bala']),
  );
  test(
    'squads filter hides people',
    () => expect(names(ChatFilter.squads), isEmpty),
  );
  test('search matches the name or the last message', () {
    expect(names(ChatFilter.all, q: 'ash'), ['Asha']);
    expect(names(ChatFilter.all, q: 'mock'), ['Asha']);
  });
}
