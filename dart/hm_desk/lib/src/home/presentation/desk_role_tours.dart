// First-run tours for each staff role's home (r22): why the role exists and what to do first. They use the shared tour
// mechanism, so each opens once per staff member and can be reopened with "Take the tour".
import 'package:material_ui/material_ui.dart';

import '../../common/desk_kit.dart';

DeskTourDef _t(String role, String title, List<DeskTourStep> steps) =>
    DeskTourDef(id: 'home.$role', title: title, steps: steps);

final Map<String, DeskTourDef> deskRoleTours = {
  'ADMIN': _t('admin', 'Welcome, Admin', const [
    DeskTourStep(
      icon: Icons.admin_panel_settings_outlined,
      title: 'You keep Desk safe',
      body:
          'Admins give and remove staff roles, change flags and settings, and read the audit log. Every action here is recorded with your name.',
    ),
    DeskTourStep(
      icon: Icons.group_outlined,
      title: 'Start with Staff and roles',
      body:
          'Give each person only the role their work needs. Support sees tickets, moderators see reports, finance sees payments. Nobody sees more personal data than the job requires.',
    ),
    DeskTourStep(
      icon: Icons.receipt_long_outlined,
      title: 'Then check the Audit log',
      body:
          'Skim it weekly. If something changed that you did not expect, the log says who did it and what the value was before.',
    ),
  ]),
  'OPS': _t('ops', 'Welcome to Operations', const [
    DeskTourStep(
      icon: Icons.dashboard_customize_outlined,
      title: 'You keep the exam facts true',
      body:
          'Ops approves exam changes found on official pages, sends Exam Alerts, publishes papers and watches the switches. Learners trust dates only because a person checked them.',
    ),
    DeskTourStep(
      icon: Icons.event_note_outlined,
      title: 'Start with Exam changes',
      body:
          'Open each change, compare it with the official notice, then approve or reject. Nothing reaches learners before you approve it.',
    ),
    DeskTourStep(
      icon: Icons.description_outlined,
      title: 'Then Question papers',
      body:
          'New papers arrive hidden. Filter by track and year, check the files, and publish them in bulk. Papers without an official source or a year are skipped.',
    ),
  ]),
  'SUPPORT_AGENT': _t('support', 'Welcome to Support', const [
    DeskTourStep(
      icon: Icons.support_agent_rounded,
      title: 'You are the voice learners hear',
      body:
          'Support answers help tickets. Most people write when something is stuck, so a clear, kind reply matters more than a fast one.',
    ),
    DeskTourStep(
      icon: Icons.inbox_outlined,
      title: 'Start with tickets waiting on us',
      body:
          'Open the oldest first. Email addresses stay masked until you reveal one, and each reveal is recorded. Reveal only when you need it.',
    ),
  ]),
  'REVIEWER': _t('reviewer', 'Welcome, Reviewer', const [
    DeskTourStep(
      icon: Icons.fact_check_outlined,
      title: 'Nothing goes live without you',
      body:
          'Every question and lesson is checked against its source before a learner sees it. Honesty is the product, and you are how it stays true.',
    ),
    DeskTourStep(
      icon: Icons.table_rows_outlined,
      title: 'Start with Review, then Questions',
      body:
          'Review walks one item at a time. Questions lets you filter the whole bank and verify, reject or move many at once. Items with no source or no marked answer are never verified.',
    ),
    DeskTourStep(
      icon: Icons.report_gmailerrorred_outlined,
      title: 'Learners report mistakes',
      body:
          'The Correction log lists them. Fix the item, then mark the report fixed so the learner can see it was heard.',
    ),
  ]),
  'FINANCE': _t('finance', 'Welcome to Finance', const [
    DeskTourStep(
      icon: Icons.payments_outlined,
      title: 'You watch the money',
      body:
          'Finance sees payments, plans and invoices. The payment provider is the source of truth; Desk shows what it reported.',
    ),
    DeskTourStep(
      icon: Icons.lock_outline_rounded,
      title: 'Prices and live payments are not yours to flip',
      body:
          'Money flags and prices need the founder. Start by checking recent payments match their invoices.',
    ),
  ]),
  'MODERATOR': _t('moderator', 'Welcome, Moderator', const [
    DeskTourStep(
      icon: Icons.shield_outlined,
      title: 'You keep the community kind',
      body:
          'Moderators decide reports on posts, chat and profiles. Every decision uses a Community Guideline, and the author sees which one.',
    ),
    DeskTourStep(
      icon: Icons.dynamic_feed_outlined,
      title: 'Start with Moderation, then Feed',
      body:
          'Reports and auto-flags come first. In Feed you can filter posts and hide or restore several at once. Hiding never deletes; a restore puts the post back.',
    ),
  ]),
  'CREATOR': _t('creator', 'Welcome, Content editor', const [
    DeskTourStep(
      icon: Icons.edit_note_rounded,
      title: 'You write what learners study',
      body:
          'Write original questions and lessons from allowed sources: official exam sites and government textbooks. Never copy from coaching material.',
    ),
    DeskTourStep(
      icon: Icons.add_rounded,
      title: 'Start with one question',
      body:
          'Pick the track and topic, add the source, mark the answer, and send it for review. A reviewer checks it before it goes live.',
    ),
  ]),
};

const _priority = [
  'ADMIN',
  'OPS',
  'SUPPORT_AGENT',
  'REVIEWER',
  'FINANCE',
  'MODERATOR',
  'CREATOR',
];

/// The tour for the first role this person holds, in order of how much they can do; null if none has a tour.
DeskTourDef? deskRoleTour(List<String> held) {
  for (final r in _priority) {
    if (held.contains(r)) return deskRoleTours[r];
  }
  return null;
}
