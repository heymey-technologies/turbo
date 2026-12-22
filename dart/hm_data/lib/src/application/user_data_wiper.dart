import '../data/local_stores.dart';
import '../data/mock_answer_store.dart';

/// Removes the signed-out account's study data from this phone: the outbox, the lamp copies and Exam Hall
/// answers. Downloaded content packs are public and stay. A second account on the same phone starts clean.
class UserDataWiper {
  const UserDataWiper({
    required OutboxStore outbox,
    required TopicStateStore topicStates,
    required MockAnswerStore mockAnswers,
  }) : _outbox = outbox,
       _topics = topicStates,
       _mock = mockAnswers;

  final OutboxStore _outbox;
  final TopicStateStore _topics;
  final MockAnswerStore _mock;

  Future<void> wipe() async {
    await _outbox.clear();
    await _topics.clear();
    await _mock.clearAll();
  }
}
