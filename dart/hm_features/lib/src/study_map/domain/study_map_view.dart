import 'package:flutter/foundation.dart';
import 'package:hm_design/hm_design.dart';

@immutable
class TopicView {
  const TopicView({
    required this.id,
    required this.name,
    required this.order,
    required this.hasLesson,
    this.level = 'core',
    this.lamp = HmLampState.unlit,
    this.examCodes = const [],
  });

  final String id;
  final String name;
  final int order;
  final bool hasLesson;

  /// basics, core, advanced or practice.
  final String level;
  final HmLampState lamp;

  /// Exams that share this lamp.
  final List<String> examCodes;
}

@immutable
class SubjectView {
  const SubjectView({
    required this.code,
    required this.name,
    required this.order,
    required this.topics,
  });

  final String code;
  final String name;
  final int order;
  final List<TopicView> topics;
}

/// The Study Map of one exam (§5.1): subjects (islands) and topics (lamps), in order.
@immutable
class StudyMapView {
  const StudyMapView({
    required this.examCode,
    required this.subjects,
    required this.totalTopics,
  });

  final String examCode;
  final List<SubjectView> subjects;
  final int totalTopics;
}

/// Levels in study order, with their learner-facing names.
const topicLevels = <String, String>{
  'basics': 'Basics',
  'core': 'Core',
  'advanced': 'Advanced',
  'practice': 'Exam practice',
};

int levelRank(String level) {
  final i = topicLevels.keys.toList().indexOf(level);
  return i < 0 ? 1 : i;
}

/// One level's progress on the map.
class LevelProgress {
  const LevelProgress(this.level, this.lit, this.total);
  final String level;
  final int lit;
  final int total;
  bool get done => total > 0 && lit >= total;
}

/// Progress per level present in [topics], in study order.
List<LevelProgress> levelProgress(List<TopicView> topics) {
  final out = <LevelProgress>[];
  for (final l in topicLevels.keys) {
    final of = topics.where((t) => t.level == l).toList();
    if (of.isEmpty) continue;
    out.add(LevelProgress(l, of.where((t) => t.lamp.lit).length, of.length));
  }
  return out;
}
