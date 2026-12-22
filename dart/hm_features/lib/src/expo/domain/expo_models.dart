/// Expo Challenge models (BOLT-0111): a short quiz for stall visitors that ends with a sticker code.
library;

class ExpoOption {
  const ExpoOption({
    required this.id,
    required this.text,
    this.imageUrl,
    this.imageAlt,
  });

  final String id;
  final String text;

  /// A picture for this option, with what it shows (release 2.1).
  final String? imageUrl;
  final String? imageAlt;
}

class ExpoQuestion {
  const ExpoQuestion({
    required this.id,
    required this.stem,
    required this.options,
    this.imageUrl,
    this.imageAlt,
  });

  final String id;
  final String stem;
  final List<ExpoOption> options;

  /// A figure or diagram for the question (release 2.1).
  final String? imageUrl;
  final String? imageAlt;
}

class ExpoChallenge {
  const ExpoChallenge({
    required this.challengeId,
    required this.questions,
    required this.secondsPerQuestion,
    this.examCode,
  });

  final String challengeId;
  final List<ExpoQuestion> questions;
  final int secondsPerQuestion;

  /// Set when the questions were drawn for the learner's own exam.
  final String? examCode;
}

/// One answer. [optionId] is null when the time ran out.
class ExpoAnswer {
  const ExpoAnswer({
    required this.questionId,
    required this.optionId,
    required this.ms,
  });

  final String questionId;
  final String? optionId;
  final int ms;

  Map<String, Object?> toJson() => {
    'questionId': questionId,
    'optionId': optionId,
    'ms': ms,
  };
}

class ExpoQuestionResult {
  const ExpoQuestionResult({
    required this.questionId,
    required this.correct,
    required this.correctOptionId,
    required this.explanation,
  });

  final String questionId;
  final bool correct;
  final String correctOptionId;
  final String explanation;
}

class ExpoResult {
  const ExpoResult({
    required this.score,
    required this.total,
    required this.results,
    required this.stickerCode,
    this.stickerWithheld,
    this.passMark = 6,
  });

  final int score;
  final int total;
  final List<ExpoQuestionResult> results;
  final String? stickerCode;

  /// Why no code came back: `low_score`, `left_app`, `screen_capture` or `needs_post` (passed; post about it next, D-2026-11-30-10);
  /// null when a code did.
  final String? stickerWithheld;

  /// A clean pass: checklist step 1 is done (with or without the code yet).
  bool get passed => stickerCode != null || stickerWithheld == 'needs_post';

  /// Right answers needed for a sticker.
  final int passMark;
}

class StickerCode {
  const StickerCode({required this.code, required this.redeemed});

  final String? code;
  final bool redeemed;
}

/// Parses the contract JSON. Unknown or missing fields fall back to safe values.
abstract final class ExpoJson {
  static ExpoChallenge challenge(Map<String, dynamic> json) => ExpoChallenge(
    challengeId: '${json['challengeId']}',
    secondsPerQuestion: json['secondsPerQuestion'] is int
        ? json['secondsPerQuestion'] as int
        : 20,
    examCode: json['examCode'] as String?,
    questions: [
      for (final q in (json['questions'] as List? ?? const []))
        if (q is Map)
          ExpoQuestion(
            id: '${q['id']}',
            stem: '${q['stem']}',
            imageUrl: q['imageUrl'] as String?,
            imageAlt: q['imageAlt'] as String?,
            options: [
              for (final o in (q['options'] as List? ?? const []))
                if (o is Map)
                  ExpoOption(
                    id: '${o['id']}',
                    text: '${o['text'] ?? ''}',
                    imageUrl: o['imageUrl'] as String?,
                    imageAlt: o['imageAlt'] as String?,
                  ),
            ],
          ),
    ],
  );

  static ExpoResult result(Map<String, dynamic> json) => ExpoResult(
    score: json['score'] is int ? json['score'] as int : 0,
    total: json['total'] is int ? json['total'] as int : 0,
    stickerCode: json['stickerCode'] as String?,
    stickerWithheld: json['stickerWithheld'] as String?,
    passMark: json['passMark'] is int ? json['passMark'] as int : 6,
    results: [
      for (final r in (json['results'] as List? ?? const []))
        if (r is Map)
          ExpoQuestionResult(
            questionId: '${r['questionId']}',
            correct: r['correct'] == true,
            correctOptionId: '${r['correctOptionId']}',
            explanation: '${r['explanation'] ?? ''}',
          ),
    ],
  );

  static StickerCode sticker(Map<String, dynamic> json) => StickerCode(
    code: json['code'] as String?,
    redeemed: json['redeemed'] == true,
  );
}

/// The stall checklist (D-2026-11-30-10): pass the challenge, then post about it. The server issues the
/// sticker code only when both steps are done.
class ExpoChecklist {
  const ExpoChecklist({
    required this.challengeDone,
    required this.challengeDetail,
    required this.postDone,
    required this.postDetail,
    this.score,
    this.total,
    this.passMark = 6,
    this.postBody,
    this.shareText,
    this.stickerCode,
    this.redeemed = false,
  });

  final bool challengeDone;
  final String challengeDetail;
  final bool postDone;
  final String postDetail;

  /// Best clean pass, when there is one.
  final int? score;
  final int? total;
  final int passMark;

  /// The post that counts for step 2.
  final String? postBody;

  /// What "Post about it" publishes, written by the server from the real score.
  final String? shareText;

  /// Null until both steps are done.
  final String? stickerCode;
  final bool redeemed;

  int get stepsDone => (challengeDone ? 1 : 0) + (postDone ? 1 : 0);
}

/// Parses `ExpoChecklist`. Missing steps count as not done.
ExpoChecklist parseExpoChecklist(Map<String, dynamic> json) {
  Map<dynamic, dynamic> step(String key) {
    for (final s in (json['steps'] as List? ?? const [])) {
      if (s is Map && s['key'] == key) return s;
    }
    return const {};
  }

  final challenge = json['challenge'];
  final post = json['post'];
  final c = step('challenge');
  final p = step('post');
  return ExpoChecklist(
    challengeDone: c['done'] == true,
    challengeDetail: '${c['detail'] ?? ''}',
    postDone: p['done'] == true,
    postDetail: '${p['detail'] ?? ''}',
    score: challenge is Map && challenge['score'] is int
        ? challenge['score'] as int
        : null,
    total: challenge is Map && challenge['total'] is int
        ? challenge['total'] as int
        : null,
    passMark: challenge is Map && challenge['passMark'] is int
        ? challenge['passMark'] as int
        : 6,
    postBody: post is Map ? post['body'] as String? : null,
    shareText: json['shareText'] as String?,
    stickerCode: json['stickerCode'] as String?,
    redeemed: json['redeemed'] == true,
  );
}
