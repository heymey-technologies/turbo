import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// The six catalogue groups (plan v2 §2), in display order.
enum TrackCategory {
  government('government', 'Government jobs', Icons.account_balance_rounded),
  entrance('entrance', 'Entrance exams', Icons.school_rounded),
  university('university', 'College and university', Icons.apartment_rounded),
  professional(
    'professional',
    'Professional courses',
    Icons.work_outline_rounded,
  ),
  school('school', 'School', Icons.backpack_outlined),
  others('others', 'Study abroad and skills', Icons.public_rounded);

  const TrackCategory(this.wire, this.label, this.icon);
  final String wire;
  final String label;
  final IconData icon;

  static TrackCategory of(String? wire) =>
      values.firstWhere((c) => c.wire == wire, orElse: () => government);
}

@immutable
class TrackView {
  const TrackView({
    required this.code,
    required this.name,
    required this.conductingBody,
    required this.category,
    required this.live,
    required this.forMinors,
    this.level = 'central',
    this.minQualification = 'sslc',
  });

  final String code;
  final String name;
  final String conductingBody;
  final TrackCategory category;

  /// Full lessons, past papers and mocks are ready. Other exams start with the syllabus map and practice while
  /// lessons are written; the app says so plainly.
  final bool live;

  /// Mostly learners under 18 (school, JEE, NEET). Accounts are 18+ for now; under-18s join through a guardian
  /// later (DPDP).
  final bool forMinors;

  /// `central` or `state`.
  final String level;

  /// The lowest qualification the exam accepts (contract `Qualification`: sslc, hsc, iti, diploma, degree, pg).
  final String minQualification;

  static TrackView fromJson(Map<String, dynamic> j) => TrackView(
    code: '${j['code']}',
    name: '${j['name']}',
    conductingBody: '${j['conductingBody'] ?? ''}',
    category: TrackCategory.of(j['category'] as String?),
    live: j['fullPrep'] == true,
    forMinors: j['audience'] == 'minor',
    level: j['level'] == 'state' ? 'state' : 'central',
    minQualification: '${j['minQualification'] ?? 'sslc'}',
  );
}

/// Qualification levels, lowest first (contract `QUALIFICATIONS`), with the words learners use.
const qualificationLevels = [
  ('sslc', 'Class 10'),
  ('hsc', 'Class 12'),
  ('iti', 'ITI'),
  ('diploma', 'Diploma'),
  ('degree', 'Degree'),
  ('pg', 'Postgraduate'),
];

int qualificationRank(String wire) {
  final i = qualificationLevels.indexWhere((q) => q.$1 == wire);
  return i < 0 ? 0 : i;
}

String qualificationLabel(String wire) =>
    qualificationLevels[qualificationRank(wire)].$2;

/// Quick groups for the exam picker, in display order. An exam can sit in more than one (a state TET is both
/// a state exam and Teaching). Worked out from each exam's body, level and category, so new exams fall into place
/// and no state is listed ahead of another.
const examGroups = [
  'UPSC and defence',
  'SSC',
  'Banking',
  'Railways',
  'Teaching',
  'State exams',
  'Professional',
  'Entrance exams',
  'College and university',
  'School',
  'Study abroad and skills',
];

Set<String> groupsOf(TrackView t) {
  final body = t.conductingBody.toUpperCase();
  final code = t.code;
  final g = <String>{};
  if (body == 'UPSC' ||
      body.contains('AIR FORCE') ||
      body.contains('ARMY') ||
      body.contains('NAVY') ||
      body.contains('DEFENCE')) {
    g.add('UPSC and defence');
  }
  if (body == 'SSC' || body.startsWith('SSC ')) {
    g.add('SSC');
  }
  if (const {'IBPS', 'SBI', 'RBI', 'NABARD', 'SEBI'}.contains(body) ||
      body.contains('BANK')) {
    g.add('Banking');
  }
  if (body.startsWith('RRB') || body.contains('RAILWAY')) {
    g.add('Railways');
  }
  if (RegExp(r'(^|-)(tet|ctet|trb)(-|$)').hasMatch(code) ||
      code.contains('-trb-') ||
      code.endsWith('tet')) {
    g.add('Teaching');
  }
  if (t.level == 'state' && t.category == TrackCategory.government) {
    g.add('State exams');
  }
  final byCategory = switch (t.category) {
    TrackCategory.professional => 'Professional',
    TrackCategory.entrance => 'Entrance exams',
    TrackCategory.university => 'College and university',
    TrackCategory.school => 'School',
    TrackCategory.others => 'Study abroad and skills',
    TrackCategory.government => null,
  };
  if (byCategory != null) g.add(byCategory);
  return g;
}

/// The picture on an exam card.
HmPic trackPic(TrackView t) => switch (t.category) {
  TrackCategory.government =>
    t.code.contains('group-1')
        ? HmPic.icGroup1
        : t.code.contains('group-2')
        ? HmPic.icGroup2
        : HmPic.icGroup4,
  TrackCategory.entrance => HmPic.icPencilMath,
  TrackCategory.university => HmPic.icAptitude,
  TrackCategory.professional => HmPic.icEconomy,
  TrackCategory.school => HmPic.meyPencil,
  TrackCategory.others => HmPic.icGeography,
};
