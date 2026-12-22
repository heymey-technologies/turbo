import 'package:hm_design/hm_design.dart';

/// The optional picture question in onboarding. It only chooses the default avatar: the answer is never stored,
/// sent to the server or used for analytics or targeting (DPDP data minimisation).
enum AvatarChoice {
  male('male', 'Male'),
  female('female', 'Female'),
  unsaid(null, 'Prefer not to say');

  const AvatarChoice(this.group, this.label);

  /// The avatar catalogue group, or null for the letter avatar.
  final String? group;
  final String label;

  /// A default avatar key from this group, stable for [seed]; null for [unsaid].
  String? defaultAvatarKey(String seed) =>
      group == null ? null : HmAvatars.defaultKey(seed, group: group);
}
