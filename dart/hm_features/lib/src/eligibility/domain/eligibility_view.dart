import 'package:flutter/foundation.dart';

/// Shown on every eligibility result and exam page (§17.1 step 3, contract OFFICIAL_CONFIRM_LINE).
const officialConfirmLine = 'Always confirm with the official notification.';

/// One checked exam on the eligibility result.
@immutable
class ExamFit {
  const ExamFit({
    required this.code,
    required this.name,
    required this.conductingBody,
    required this.fitRank,
    required this.officialUrl,
    this.reasons = const [],
    this.eligible = true,
  });

  final String code;
  final String name;
  final String conductingBody;

  /// 1 = best fit.
  final int fitRank;
  final String officialUrl;

  /// Simple-English reasons from the server (e.g. age relaxation applied). For an exam the learner cannot
  /// write, the reasons that stop them come first.
  final List<String> reasons;

  /// False: these answers do not fit the exam's official rules.
  final bool eligible;
}

/// A picked exam whose official rules HeyMey has not added yet (contract `UncheckedExam`).
@immutable
class UncheckedExam {
  const UncheckedExam({
    required this.code,
    required this.name,
    required this.conductingBody,
    required this.officialUrl,
  });

  final String code;
  final String name;
  final String conductingBody;
  final String officialUrl;
}

/// The eligibility result (contract `EligibilityResult`) for the learner's picked exams.
@immutable
class EligibilityView {
  const EligibilityView({
    required this.eligibleCount,
    required this.eligible,
    required this.disclaimer,
    this.notEligible = const [],
    this.unchecked = const [],
  });

  static const topCount = 5;

  final int eligibleCount;

  /// Exams these answers fit, best fit first.
  final List<ExamFit> eligible;

  /// Exams these answers do not fit, with the reason.
  final List<ExamFit> notEligible;

  /// Exams without official rules in HeyMey yet.
  final List<UncheckedExam> unchecked;
  final String disclaimer;

  List<ExamFit> get top => eligible.take(topCount).toList();
  List<ExamFit> get more => eligible.skip(topCount).toList();

  int get total => eligible.length + notEligible.length + unchecked.length;

  /// One plain sentence about the learner's own exams. Never "eligible for 0 exams".
  String get headline {
    if (eligible.isNotEmpty) {
      if (eligible.length == 1) return 'You can write ${eligible.first.name}';
      if (eligible.length == total) {
        return 'You can write all ${eligible.length} of your exams';
      }
      return 'You can write ${eligible.length} of your exams';
    }
    if (notEligible.isNotEmpty) {
      return notEligible.length == 1
          ? 'On these answers, you cannot write ${notEligible.first.name}'
          : 'On these answers, you cannot write these exams';
    }
    if (unchecked.length == 1) {
      return 'We are still adding the official rules for ${unchecked.first.name}';
    }
    if (unchecked.isNotEmpty) {
      return 'We are still adding the official rules for your exams';
    }
    return 'We could not check your exams';
  }

  String shareText() {
    final names = top.map((e) => '- ${e.name}').join('\n');
    final exams = 'exam${eligibleCount == 1 ? '' : 's'}';
    return 'HeyMey shows I can write $eligibleCount $exams.\n'
        'My top exams:\n$names\n$officialConfirmLine';
  }
}
